# Changelog

All kit updates land here via the [daily-ship sync](sync/DAILY-SYNC.md) — one entry per sync,
newest first.

## 2026-12-29 — v1.6.13 (a guard the host times out blocks the call)

A fix release. Claude Code kills a hook at its `timeout` (10 s for the careful guard) and, unless
the hook says `"onFailure": "block"` (2.1.295 and later), lets the tool call through. The
fail-closed wrapper cannot cover that case: it never gets to run its `exit 2`.

- **Found:** on Claude Code 2.1.335, a scratch copy of the plugin whose shim sleeps 15 s and then
  denies everything. A headless session (`claude -p --plugin-dir … --setting-sources project`)
  asked to run `touch marker` created the file. Control: the same shim with no sleep denied it;
  the same slow shim with `"onFailure": "block"` blocked it, twice. The matcher's own 7 s
  self-timeout (SKILL.md, "Slowness is an escape") keeps the real guard under 10 s on Linux and
  macOS, but it uses SIGALRM, which Windows Python lacks, and a loaded machine can still miss it.
- **Fix:** `"onFailure": "block"` on both careful entries of `harness/hooks/hooks.json` (plugin)
  and `harness/settings.json.template` (adopted projects). An older host ignores the key and
  behaves as before. Adopters: `adopt.py --check` now reports the registration as stale; run
  `--register-guard` again.
- **Tests, red first:** `check-careful.test.sh` asserts every careful hook in the template blocks
  on failure (822 to 823 checks); `plugin.test.sh` adds `onFailure` to its hooks.json drift tuple
  and fails on a careful hook without it.
- **A test that could never fail:** `plugin.test.sh`'s drift check ended in
  `sys.exit(... else print(...))`, which is `sys.exit(None)`, exit 0. A `hooks.json` whose
  timeouts were changed to 99 printed `FAIL` and still reported `failed 0`. It now exits 1.
- **`engines["claude-code"]`: not added.** Probed on 2.1.335 from a clean `HOME`: a manifest
  with `">=9.0.0"` installs from a local folder with the note "needs Claude Code >=9.0.0, this is
  2.1.335, but loads anyway because it's read from a local folder"; the host has a separate
  "was not installed" error for other sources, not exercised here. The field was added in
  2.1.323, so only hosts at 2.1.323 or later read it, and everything the kit needs is older
  (`onFailure` 2.1.295; plugin-agent `disallowedTools` 2.1.78; the PowerShell tool 2.1.84;
  `${CLAUDE_PLUGIN_ROOT}` hook fixes 2.1.94, from the Claude Code CHANGELOG). Any honest floor
  would refuse no host that reads it, so it is left out until the kit needs something newer.
- README Proof row "Plugin install" re-measured on 2.1.335 (was 2.1.312): same counts, 4 agents,
  5 skills, 1 hook, ~1,040 tokens always-on; the headless force-push of `main` was refused and the
  remote did not move.

## 2026-12-23 — v1.6.12 (tested with Spec Kit 1.5.1)

A patch release: the tested Spec Kit moves from specify-cli 1.5.0 to 1.5.1 (2026-12-15). No kit
file other than the version pins changes. Measured in scratch repositories, 1.5.0 and 1.5.1 side
by side ([Verified on 2026-12-23](speckit/README.md#verified-on-2026-12-23-specify-cli-151)):
from an idea without a terminal and under one, and a brownfield adoption with an existing
`.claude/`, `CLAUDE.md` and permission; all exit 0, `--force` init changed none of the files
`adopt.py` wrote, and both overrides still resolve byte for byte.

- **What an adopter will see:** a new `plan.md` links its spec as `[spec.md](./spec.md)` and has
  no `**Input**` line (upstream #5806). The kit does not override the plan template and its gates
  do not read either line. The worked examples' plans keep their `**Input**` line.
- `common.sh` writes LF bytes from three `print` calls (#5812, for Python on Windows); nothing in
  the kit depends on the old bytes.
- `TESTED_SPECKIT` in `bin/adopt.py` is `1.5.1`; `bin/pins.test.sh` went red on 17 pins until the
  docs moved. The dated "checked with" lists now include 1.5.1 only where today's run re-checked
  the claim (`--force` keeps the kit's files, the override and LICENSE blobs, the scripted parts
  of SPEC-FLOW); the 2026-12-13 Verified section is history and unchanged. The live `claude -p`
  runs were not repeated.

Adopters: optional. The Spec Kit upgrade in [DAILY-SYNC](sync/DAILY-SYNC.md#upgrade-spec-kit) was
run from 1.5.0 to 1.5.1 on an adopted project: it changed 15 of Spec Kit's own files and none of
the kit's, and `adopt.py --check` stayed OK.

## 2026-12-21 — v1.6.11 (a `careful.json` value that can never match is an error)

A patch release: the guard refuses a `db_clients` or `protected_branches` value that no command
or branch can match. Until v1.6.10 `--check-config` answered `careful.json OK` to all of them and
the rule the adopter thought they had added was not there. No incident is known; it was found by
probing the matcher.

- With `db_clients: ["/opt/bin/mydbcli"]`, `["mydbcli.exe"]`, `["mydbcli --host x"]`, `["mydb*"]`
  or `[" mydbcli"]`, `mydbcli -q "DROP TABLE users"` ran **without a prompt**. With
  `protected_branches: ["origin/release/*"]`, `["refs/heads/release/*"]` or `["^release/.*$"]`, a
  force-push or a delete of `release/1.0` was `ask`, not `deny`.
- **Forms with one meaning are now read the way the command is:** a path, `.exe` and capitals in a
  client name; a leading `refs/heads/` or `heads/` in a branch pattern.
- **The rest is an error that names the value.** For a client: whitespace, or a glob (globs were
  never supported there). For a branch: characters git forbids in a name, an empty component or one
  that starts with a dot (which is where a regex lands), and a leading `origin/`. git does allow a
  local branch called `origin/x`, so that last one is a choice: it is far more often the remote's
  name, and the error says to write `release/*`.
- Unchanged: `safe_dirs` (a value that matches nothing still asks, so it fails safe) and
  `extra_ask` / `extra_deny` (whether a free regex can match is not checkable, so a dead one there
  still passes `--check-config`). A plain misspelling (`mydbcly`) cannot be caught either.
- Files: `check-careful.py`, `check-careful.test.sh`, `careful.json` (comment), `SKILL.md`, and the
  version pins.

Adopters — action required if your `careful.json` sets either key: after `adopt.py --upgrade`, run
`python3 .claude/hooks/check-careful.py --check-config` (`adopt.py` does not run it). A value that
used to pass may now be refused, and until it is fixed every command that would have passed asks.

## 2026-12-16 — v1.6.10 (a test for the version pins in the docs)

A patch release: `bin/pins.test.sh` fails when a doc tells an adopter to install a kit or a Spec
Kit other than the one this release ships. From v1.6.4 to v1.6.8 the quickstarts pinned an older
kit next to a newer `specify-cli==` line, and every gate stayed green because only
`plugin.json` was compared with `VERSION`.

- The test scans every tracked `*.md` except this file, not a list of files: `checkout vX.Y.Z`
  and `--branch vX.Y.Z` must equal `VERSION`; `specify-cli==X.Y.Z` must equal `TESTED_SPECKIT`
  in `bin/adopt.py`; and the sentences that state the current pair (README, README.vi, the
  constitution template, SPEC-FLOW, DAILY-SYNC, speckit/README, THIRD_PARTY_NOTICES,
  AI-ONBOARDING, PHASE-0) are checked half by half. `## Verified on` sections are history and
  skipped; one literal in DAILY-SYNC is excluded with its reason. Each pattern must match a
  minimum number of times, so a reworded sentence or a broken regex fails instead of checking
  nothing. CI already runs every tracked `*.test.sh`.
- **Fixed: two more stale pins v1.6.9 missed.** Run on v1.6.9, the test failed on three lines:
  `sync/DAILY-SYNC.md` "Pin a release tag" and "Upgrade the kit" still checked out `v1.4.2`,
  and AI-ONBOARDING §2.5 `v1.6.1`. The pin example now checks out `v1.6.10`; the two upgrade
  examples say `v<new tag>`. This reverses v1.6.9's note that §2.5 "keeps its illustrative tag":
  a literal there points backwards from the tag the same file pins.
- `specify-cli 1.5.0 declares Requires-Python >=3.11` (AI-ONBOARDING, PHASE-0) is pinned too: a
  new Spec Kit may raise its Python floor, so a bump has to re-read that claim.
- Files: `bin/pins.test.sh` (new), `AI-ONBOARDING.md`, `sync/DAILY-SYNC.md`, and every current
  pin moved to 1.6.10: `VERSION`, `harness/.claude-plugin/plugin.json`, `README.md`,
  `README.vi.md`, `model/PHASE-0.md`, `model/SPEC-FLOW.md`, `constitution/constitution-template.md`.

Adopters — action required: none. A constitution copied from the template still names the kit
it was adopted with; that line is yours and the kit does not check it.

## 2026-12-13 — v1.6.9 (Spec Kit 1.5.0)

A patch release: the tested Spec Kit moves from 1.4.8 to **1.5.0** (1.4.9 on 2026-12-08, 1.5.0
on 2026-12-09, both on PyPI), and the install line becomes `uv tool install specify-cli==1.5.0`.
The templates the kit overrides did not change upstream.

- Every scripted check in `speckit/README.md` re-run on 1.5.0 beside 1.4.8 in scratch
  repositories: all green. The three overrides resolve byte-identical; `adopt.py --check` "39
  file(s) match the manifest" before and after `specify init --force`; the `github` extension
  still installs `/speckit-github-taskstoissues` with `--check` green. Results in
  [Verified on 2026-12-13](speckit/README.md#verified-on-2026-12-13-specify-cli-150).
- **What an adopter will see:** `/speckit-checklist` now refuses to run without `spec.md` (#5785);
  it already refused without `plan.md`, measured on both versions. `model/SPEC-FLOW.md` says so,
  and `model/PHASE-0.md` §10 no longer reads as if the checklist ran at the spec stage.
- **Fixed: the quickstart pinned an old kit.** `README.md`, `README.vi.md` and `AI-ONBOARDING.md`
  checked out `v1.6.3` (and `model/PHASE-0.md` `v1.4.2`) next to a `specify-cli==1.4.8` install
  line; v1.6.3's `adopt.py` prints `specify-cli==1.4.0` in its `Next:` list, and its guard has
  none of the rules added in v1.6.4 to v1.6.8. They now check out `v1.6.9`, the release that names `specify-cli==1.5.0`. The
  upgrade example in AI-ONBOARDING §2.5 keeps its illustrative tag.
- `bin/adopt.py` `TESTED_SPECKIT` is `1.5.0`, so its `Next:` list prints the new install line.
- Files: `speckit/README.md`, `bin/adopt.py`, `THIRD_PARTY_NOTICES.md` (checked at tag `v1.5.0`;
  templates and LICENSE have the same blobs as at `v1.4.8`), `model/SPEC-FLOW.md`,
  `model/PHASE-0.md`, `sync/DAILY-SYNC.md`, `AI-ONBOARDING.md`, `constitution/constitution-template.md`,
  `VERSION`, `harness/.claude-plugin/plugin.json`, and the version lines, quickstart and Proof rows in
  `README.md` and `README.vi.md`.
- Not repeated: the two live `claude -p` runs from 2026-09-29.

Adopters — action required: none. Moving to 1.5.0 is optional (1.4.8 still works with this kit);
if you move, follow "Upgrade Spec Kit" in [DAILY-SYNC](sync/DAILY-SYNC.md).

## 2026-12-09 — v1.6.8 (the masked-exit rule sees `./gradlew` and `./mvnw`)

A patch release for the `careful` guard, fixing a miss in v1.6.7's F49 rule found by a probe the
evening it shipped. `./gradlew test | tail -5 && ./deploy.sh` was allowed: the rule listed
`"./gradlew"`, but it compares the runner after `base_name()` strips the path, so the entry
never matched. The same held for `./mvnw` (not listed at all).

- **Fixed:** the runner list names the bare wrappers, `gradlew` and `mvnw`.
- Proof: 3 new rows in `check-careful.test.sh`. On v1.6.7 the two deny rows failed (`passed 767,
  failed 2`); on v1.6.8 the table reads 769/0. The control `./gradlew build | tail -5 &&
  ./deploy.sh` stays silent on both. The 9 suites: 1,514 checks, 0 failed (macOS). In a scratch
  project adopted with `--profile cli`, the installed table reads 758 before `--register-guard`
  (743 with no `factory/` next to it); the guard's Verification section now says so.
- Not repeated for this release: the live `claude -p` probes. The decision envelope is
  unchanged; only which commands reach the deny changed.
- Files: `harness/skills/careful/hooks/check-careful.py`, `check-careful.test.sh`,
  `harness/skills/careful/SKILL.md`, the version lines and Proof rows in `README.md` and
  `README.vi.md`, `VERSION`, `harness/.claude-plugin/plugin.json`,
  `constitution/constitution-template.md`, `model/SPEC-FLOW.md`, `sync/DAILY-SYNC.md`.

Adopters — action required: `python3 factory/bin/adopt.py --upgrade` (a human runs it; the guard
asks), then `bash .claude/hooks/check-careful.test.sh`. Until then `adopt.py --check` fails,
because the installed matcher differs from the kit's.

## 2026-12-08 — v1.6.7 (the guard denies a deploy gated on a masked test exit)

A patch release for the `careful` guard. `go test ./... | tail -5 && ./deploy.sh` deploys a red
suite: `&&` reads the exit status of the pipe's last stage, and `tail` succeeds. That happened on
2026-11-04 (a run with 1 failing test reported exit 0, and the same command deployed). v1.6.6
passed the command silently.

- **New deny (F49):** a deploy or a publish reached through an unbroken `&&` chain from a
  pipeline that piped a test run onward. Silent when the command mentions `pipefail` or
  `PIPESTATUS`, including `bash -o pipefail -c '…'`. Deny, not ask: an unattended session
  auto-approves ask, and the fix is one keyword. It guards a blind command rather than a
  destructive one, so the tier table gives it its own row.
- Proof: 19 new rows in `check-careful.test.sh`. On v1.6.6, 7 of the 9 deploy shapes passed and
  2 asked (`cargo publish`, `npm publish`); on v1.6.7 all 9 are denied and the 10 controls stay
  silent. Two mutations of the new rule (count `;` as a gate; treat any piped command as a test
  run) each turned a control row red. Four ordinary piped test runs joined the corpus: 399
  commands, 0 interrupted. Guard table 766 passed; the 9 suites 1,511 checks, 0 failed (macOS).
- What it still cannot see is listed in the guard's "What it is blind to": a fixed list of test
  runners, a deploy named by the word `deploy` or a publish the guard knows, nothing after `;`,
  no `if … | tail; then`, no PowerShell. Add your own deploy command through `extra_deny`.
- **Corrected:** the guard's Verification section said the table reads 711 before
  `--register-guard`. v1.6.6 read 736 (721 with no `factory/` next to it); v1.6.7 reads 755
  (740).
- Files: `harness/skills/careful/hooks/check-careful.py`, `check-careful.test.sh`,
  `careful-corpus.txt`, `harness/skills/careful/SKILL.md`, `gates/GATES.md`, the version lines
  and Proof rows in `README.md` and `README.vi.md`, `VERSION`, `harness/.claude-plugin/plugin.json`,
  `constitution/constitution-template.md`, `model/SPEC-FLOW.md`, `sync/DAILY-SYNC.md`.

Adopters — action required: `python3 factory/bin/adopt.py --upgrade` (a human runs it; the guard
asks), then `bash .claude/hooks/check-careful.test.sh`. Until then `adopt.py --check` fails,
because the installed matcher differs from the kit's.

## 2026-12-07 — v1.6.6 (Spec Kit 1.4.8)

A patch release: the tested Spec Kit moves from 1.4.5 to **1.4.8** (1.4.6 on 2026-12-01, 1.4.7 on
2026-12-02, 1.4.8 on 2026-12-04, all on PyPI), and the install line becomes
`uv tool install specify-cli==1.4.8`. The templates the kit overrides did not change upstream.

- Every scripted check in `speckit/README.md` re-run on 1.4.8 beside 1.4.5 in scratch
  repositories: all green. The three overrides resolve byte-identical; `adopt.py --check` "39
  file(s) match the manifest" before and after `specify init --force`; the `github` extension
  still installs `/speckit-github-taskstoissues` with `--check` green. Results in
  [Verified on 2026-12-07](speckit/README.md#verified-on-2026-12-07-specify-cli-148).
- **What an adopter will see:** since 1.4.6, `create-new-feature.sh` and `setup-plan.sh` replace
  `[DATE]` with today's date (#5608). A new spec made from the kit's override now has
  `**Created**: <today>` on line 28 instead of the placeholder; the rest is the override, byte for
  byte. No gate reads that line.
- Unlike the last three bumps, `scripts/bash/` changed: the two scripts above and `common.sh`
  (UTF-8 `feature.json`, #5594); `markdown_sections.py` changed too (#5683, #5609/#5660, #5586).
  The kit calls none of them beyond what the checks above exercise.
- `bin/adopt.py` `TESTED_SPECKIT` is `1.4.8`, so its `Next:` list prints the new install line.
- Files: `speckit/README.md`, `bin/adopt.py`, `THIRD_PARTY_NOTICES.md` (checked at tag `v1.4.8`;
  templates and LICENSE have the same blobs as at `v1.4.5`), `model/SPEC-FLOW.md`,
  `model/PHASE-0.md`, `sync/DAILY-SYNC.md`, `AI-ONBOARDING.md`, `constitution/constitution-template.md`,
  `VERSION`, `harness/.claude-plugin/plugin.json`, and the version lines and Proof rows in
  `README.md` and `README.vi.md`.
- Not repeated: the two live `claude -p` runs from 2026-09-29.

Adopters — action required: none. Moving to 1.4.8 is optional (1.4.5 still works with this kit);
if you move, follow "Upgrade Spec Kit" in [DAILY-SYNC](sync/DAILY-SYNC.md).

## 2026-12-01 — v1.6.5 (Spec Kit 1.4.5)

A patch release: the tested Spec Kit moves from 1.4.3 to **1.4.5** (released 2026-11-25, on
PyPI; 1.4.4 came out on 2026-11-23), and the install line becomes
`uv tool install specify-cli==1.4.5`. Nothing the kit installs or overrides changed upstream.

- Every scripted check in `speckit/README.md` re-run on 1.4.5 beside 1.4.3 in scratch
  repositories: all green. The three overrides resolve byte-identical; `adopt.py --check` "39
  file(s) match the manifest" before and after `specify init --force`; the `github` extension
  still installs `/speckit-github-taskstoissues` with `--check` green. Results in
  [Verified on 2026-12-01](speckit/README.md#verified-on-2026-12-01-specify-cli-145).
- `.claude/` between the two versions differs only in the 9 `speckit-*` skills' `version:` line.
- 1.4.5's `specify preset resolve` reports preset layers a project override hides (#5560). The
  kit installs no preset, so the output is unchanged; `speckit/README.md` says what the line
  looks like when a preset is installed.
- `examples/todo-api` T001 no longer restates its column constraints: it cites `data-model.md`
  `tasks.id`, `tasks.workspace_id`, `tasks.title`, `tasks.done`, `tasks.created_at`,
  `tasks.updated_at` and the index `tasks_workspace_created`, the shape `/speckit-tasks` has
  written since 1.4.3 (#5458) and `/speckit-analyze` checks. The 2026-11-23 Verified section
  had named this as a gap; the new section records the change. `/speckit-analyze` was not run
  on the example.
- `bin/adopt.py` `TESTED_SPECKIT` is `1.4.5`, so its `Next:` list prints the new install line.
- Files: `speckit/README.md`, `bin/adopt.py`, `THIRD_PARTY_NOTICES.md` (checked at tag `v1.4.5`;
  templates and LICENSE have the same blobs as at `v1.4.3`), `model/SPEC-FLOW.md`,
  `model/PHASE-0.md`, `sync/DAILY-SYNC.md`, `AI-ONBOARDING.md`, `constitution/constitution-template.md`,
  `examples/todo-api/specs/002-task-crud/tasks.md`, `VERSION`, `harness/.claude-plugin/plugin.json`,
  and the version lines and Proof rows in `README.md` and `README.vi.md`.
- Not repeated: the two live `claude -p` runs from 2026-09-29.

Adopters — action required: none. Moving to 1.4.5 is optional (1.4.3 still works with this kit);
if you move, follow "Upgrade Spec Kit" in [DAILY-SYNC](sync/DAILY-SYNC.md).

## 2026-11-23 — v1.6.4 (Spec Kit 1.4.3)

A patch release: the tested Spec Kit moves from 1.4.0 to **1.4.3** (released 2026-11-19, on
PyPI; 1.4.1 and 1.4.2 came out on 2026-11-16 and 11-17), and the install line becomes
`uv tool install specify-cli==1.4.3`. Nothing the kit installs or overrides changed upstream, but
unlike the last bumps, the skills Spec Kit writes did.

- Every scripted check in `speckit/README.md` re-run on 1.4.3 beside 1.4.0 in scratch
  repositories: all green. The three overrides resolve byte-identical; `adopt.py --check` "39
  file(s) match the manifest" before and after `specify init --force`; the `github` extension
  still installs `/speckit-github-taskstoissues` with `--check` green. Results in
  [Verified on 2026-11-23](speckit/README.md#verified-on-2026-11-23-specify-cli-143).
- `.claude/` is **not** identical between the two versions: all 9 `speckit-*` skills gain a
  `version:` line, and `/speckit-tasks` now cites `data-model.md` `Entity.field` instead of
  quoting constraints verbatim (#5458), with `/speckit-analyze` checking those citations. The
  kit depends on neither; `examples/todo-api` T001 still restates its constraints the old way.
- `speckit/README.md` "Why the kit overrides" mentions 1.4.3's preset `replace-section` strategy,
  which an override cannot do.
- `bin/adopt.py` `TESTED_SPECKIT` is `1.4.3`, so its `Next:` list prints the new install line.
- Files: `speckit/README.md`, `bin/adopt.py`, `THIRD_PARTY_NOTICES.md` (checked at tag `v1.4.3`;
  templates and LICENSE have the same blobs as at `v1.4.0`), `model/SPEC-FLOW.md`,
  `model/PHASE-0.md`, `sync/DAILY-SYNC.md`, `AI-ONBOARDING.md`, `constitution/constitution-template.md`,
  `VERSION`, `harness/.claude-plugin/plugin.json`, and the version lines and Proof row in
  `README.md` and `README.vi.md`.
- The README file map said `VERSION ← the kit release (1.4.0)` through seven releases; the
  number is gone, so it cannot go stale again.
- Not repeated: the two live `claude -p` runs from 2026-09-29.

Adopters — action required: none. Moving to 1.4.3 is optional (1.4.0 still works with this kit);
if you move, follow "Upgrade Spec Kit" in [DAILY-SYNC](sync/DAILY-SYNC.md), and expect
`/speckit-tasks` to write citations where it used to copy constraints.

## 2026-11-16 — v1.6.3 (Spec Kit 1.4.0)

A patch release: the tested Spec Kit moves from 1.3.2 to **1.4.0** (released 2026-11-10, on
PyPI; 1.3.3 came out on 2026-11-09), and the install line becomes
`uv tool install specify-cli==1.4.0`. Nothing the kit installs or overrides changed upstream.

- Every scripted check in `speckit/README.md` re-run on 1.4.0 beside 1.3.2 in scratch
  repositories: all green. `specify init` writes an identical `.claude/` (15 skills) on both;
  outside it, one line of `create-new-feature.sh` differs (`echo` → `printf '%s\n'`,
  #5245/#5247) plus version strings and hashes in five `.specify/*.json` files. The three
  overrides resolve byte-identical; `adopt.py --check` "39 file(s) match the manifest" before
  and after `specify init --force`; the `github` extension still installs
  `/speckit-github-taskstoissues` with `--check` green. Results in
  [Verified on 2026-11-16](speckit/README.md#verified-on-2026-11-16-specify-cli-140).
- The upstream fix for a description such as `-n` was probed too: `002-n` on both versions, so it
  changes nothing these checks can see. Recorded, not claimed as a fix.
- `bin/adopt.py` `TESTED_SPECKIT` is `1.4.0`, so its `Next:` list prints the new install line.
- Files: `speckit/README.md`, `bin/adopt.py`, `THIRD_PARTY_NOTICES.md` (checked at tag `v1.4.0`;
  templates and LICENSE have the same blobs as at `v1.3.2`), `model/SPEC-FLOW.md`,
  `model/PHASE-0.md`, `sync/DAILY-SYNC.md`, `AI-ONBOARDING.md`, `constitution/constitution-template.md`,
  `VERSION`, `harness/.claude-plugin/plugin.json`, and the version lines and Proof row in
  `README.md` and `README.vi.md`.
- Not repeated: the two live `claude -p` runs from 2026-09-29.

Adopters — action required: none. Moving to 1.4.0 is optional (1.3.2 still works with this kit);
if you move, follow "Upgrade Spec Kit" in [DAILY-SYNC](sync/DAILY-SYNC.md).

## 2026-11-10 — v1.6.2 (`npx skills add`: four skills, never `careful`)

A docs release. RADAR F1 asked for a second install path, `npx skills add doxuta/ai-factory-kit`.
It works without moving a file: skills CLI 1.7.6, from a clean `HOME`, finds all five skills
under `harness/skills/`. Two things it does that the README now warns about:

- **With `careful`** (or `--all`) it copies the matcher into `.claude/skills/careful/hooks/` and
  registers no hook: the unregistered second copy that F10 was about, next to a skill that
  describes a guard that is not on. The documented command names the other four skills; the
  guard comes from the plugin or `adopt.py --register-guard`.
- **Over a project set up with `adopt.py`** it overwrites the installed skill files with the
  repository's raw copies, whose links point at `gates/`, `model/` and the like instead of
  `factory/`: `adopt.py --check` went from OK to 19 problems (18 dead links and the second guard
  copy) in a scratch project.

Adopters — action required: none, unless you ran `npx skills add` inside an adopted project.
Then `python3 factory/bin/adopt.py --check` fails; delete `.claude/skills/careful/hooks/` if it is
there and run `python3 factory/bin/adopt.py --upgrade`.

- Files: `README.md`, `README.vi.md` (new section, Proof row), `VERSION`,
  `harness/.claude-plugin/plugin.json`, and the version lines in `AI-ONBOARDING.md`,
  `constitution/constitution-template.md`, `model/SPEC-FLOW.md`, `sync/DAILY-SYNC.md`.

## 2026-11-09 — v1.6.1 (Spec Kit 1.3.2: `/speckit-taskstoissues` is gone from core)

A patch release: the tested Spec Kit moves from 1.2.5 to **1.3.2** (released 2026-11-06, on
PyPI), and the install line becomes `uv tool install specify-cli==1.3.2`. Upstream 1.3.0
(2026-11-03) removed the core `/speckit-taskstoissues` command, which three kit files still
described as working (`model/SPEC-FLOW.md`, `harness/HARNESS.md`, `speckit/README.md`): anyone
who installed today's specify-cli and followed SPEC-FLOW got a missing command.

- Every scripted check in `speckit/README.md` re-run on 1.3.2 beside 1.2.5: all green, the
  overrides resolve byte-identical, `adopt.py --check` "39 file(s) match the manifest" before and
  after `specify init --force`. Init output differs from 1.2.5 in two places: no
  `speckit-taskstoissues` skill (1 → 0), and `speckit-specify` now writes `spec.md` from
  `resolve-template.sh spec-template --json` (1.2.6, #5187), whose content is the kit's override
  byte for byte. New check: `specify extension add github` installs
  `/speckit-github-taskstoissues` and leaves `adopt.py --check` green. Results in
  [Verified on 2026-11-09](speckit/README.md#verified-on-2026-11-09-specify-cli-132).
- SPEC-FLOW's command table now lists `/speckit-github-taskstoissues` (the `github` extension);
  HARNESS no longer offers a choice between the built-in and the extension.
- `bin/adopt.py` `TESTED_SPECKIT` is `1.3.2`, so its `Next:` list prints the new install line.
- Files: `speckit/README.md`, `bin/adopt.py`, `THIRD_PARTY_NOTICES.md` (checked at tag `v1.3.2`),
  `model/SPEC-FLOW.md`, `model/PHASE-0.md`, `harness/HARNESS.md`, `sync/DAILY-SYNC.md`,
  `VERSION`, `harness/.claude-plugin/plugin.json`, and the version lines in `README.md`,
  `README.vi.md`, `AI-ONBOARDING.md`, `constitution/constitution-template.md`.
- Not repeated: the two live `claude -p` runs from 2026-09-29.

Adopters — action required: only if you used `/speckit-taskstoissues` and move to Spec Kit 1.3.x.
Run `specify extension add github` and use `/speckit-github-taskstoissues` instead. Moving to
1.3.2 is otherwise optional (1.2.5 still works with this kit); if you move, follow "Upgrade Spec
Kit" in [DAILY-SYNC](sync/DAILY-SYNC.md). `adopt.py --upgrade` replaces the constitution
template, whose only change is its version line.

## 2026-11-04 — v1.6.0 (the harness installs as a Claude Code plugin)

`claude plugin marketplace add doxuta/ai-factory-kit`, then
`claude plugin install ai-factory-kit@ai-factory-kit`: the 4 agents, the 5 skills and the careful
guard, in every project, without adopting the kit. The README says what that leaves out (gates,
Spec Kit, your own guard rules, links out of `harness/`) and what it costs (~1,040 tokens in every
session). It also makes the method in HARNESS "Measuring the harness itself" followable; that A/B
has still not been run.

Packaging the guard opened a way round it, closed in the same release: one
`claude plugin disable ai-factory-kit` would have switched it off with no file edit, and the hook
wiring sat outside the directory the guard protects. Both are denied now, with 25 new table rows.

- New: `harness/.claude-plugin/plugin.json`, `.claude-plugin/marketplace.json`,
  `harness/hooks/hooks.json` (the template's fail-closed wrapper, pointed at
  `${CLAUDE_PLUGIN_ROOT}`), `bin/plugin.test.sh` (version equals `VERSION`, wiring equals the
  template's, the registered command run under `sh`: deny, pass, and exit 2 on a missing or empty
  shim).
- `check-careful.py`: `rule_plugin_off`; `GUARDED_RX` and `GUARDED_ANCESTOR_RX` cover the plugin
  install. `careful/SKILL.md` lists them.
- README Proof: plugin row; test count now 9 suites, 1,492 checks; **corrected**: the corpus is 395
  commands, not 408. The earlier figure counted lines, and 4 entries span several lines; the test
  prints 395.
- Files: `VERSION` and the version lines in `README.md`, `README.vi.md`, `AI-ONBOARDING.md`,
  `constitution/constitution-template.md`, `sync/DAILY-SYNC.md`, `model/SPEC-FLOW.md`.

Adopters — action required: none. `adopt.py --upgrade` brings the new guard rules; the plugin is
optional and separate.

## 2026-11-02 — v1.5.5 (empty is a failure for the least-privileged user)

A doctrine release: GATES §3 now says that acceptance on a freshly built stack, signed in as the
least-privileged persona, must see data. Sample data a setup step installs belongs to the
installer; where visibility is scoped by ownership, the least-privileged user sees none of it,
and every check run as the installer stays green. Measured in the factory this kit comes from: on
a fresh demo that role opened seven empty tables. Second rule from the same fix: a seed guard
checks the expected set by name, because "at least one row" stayed green when a renamed sample
record left the set one short.

- `gates/GATES.md` §3: new paragraph "Empty is a failure, on a fresh install, as the
  least-privileged user", after "Watch it fail first".
- `harness/agents/tester-e2e.md`: one rule, "Empty is a finding".
- Files: `gates/GATES.md`, `harness/agents/tester-e2e.md`, `VERSION`, and the version lines in
  `README.md`, `README.vi.md`, `AI-ONBOARDING.md`, `constitution/constitution-template.md`,
  `sync/DAILY-SYNC.md`, `model/SPEC-FLOW.md`.

Adopters — action required: none for the gates (no script changed). `.claude/agents/tester-e2e.md`
is adopter-filled, so `adopt.py --upgrade` offers the new rule as a `.factory-new` next to it;
merge the one bullet if you want your acceptance agent to apply it.

## 2026-11-01 — v1.5.4 (a timeout kills the process group)

A patch release: every place the kit runs a shell under a timeout now kills the shell's whole
process group when the timeout fires, not just the shell. `subprocess.run(..., timeout=)` kills
only its direct child, so a hook shim whose `$(... | python3 ...)` was still running left that
python behind; on 2026-09-10 one such orphan ran 18 days at 98% CPU before anyone saw it.

- `bin/adopt.py`: new `run_killing_group` (`Popen(start_new_session=True)`, `communicate`, on
  timeout `os.killpg(pid, SIGKILL)` then `wait`; `kill()` where there is no `killpg`). Used by the
  `--register-guard` smoke probe (30 s) and by `--check`'s `run-chain.sh --list` (60 s); both
  timeouts are now the constants `GUARD_PROBE_TIMEOUT` and `CHAIN_LIST_TIMEOUT`.
- `bin/adopt.test.sh`: "a timed-out probe leaves no orphan" runs `chain_conf_problem` with a 1 s
  timeout on a `run-chain.sh` whose `$(...)` grandchild writes its PID and sleeps 20 s, then
  asserts the PID is gone (a zombie counts as gone). With the call reverted to `subprocess.run`
  the grandchild survives and the scenario fails; 416 checks green with the fix.
- `harness/skills/careful/hooks/check-careful.test.sh`: the four shim runs use the same pattern
  (`run_group`), so a hung hook in the test cannot outlive it either.
- Files: `bin/adopt.py`, `bin/adopt.test.sh`,
  `harness/skills/careful/hooks/check-careful.test.sh`, `VERSION`, and the version lines in
  `README.md`, `README.vi.md`, `AI-ONBOARDING.md`, `constitution/constitution-template.md`,
  `sync/DAILY-SYNC.md`, `model/SPEC-FLOW.md`.

Adopters — action required: move the kit to v1.5.4 and run `adopt.py --upgrade`. That replaces
your installed `.claude/hooks/check-careful.test.sh` if you have not edited it (an edited copy
gets a `.factory-new` to merge), and the constitution template, whose only change is its
version line.

## 2026-10-30 — v1.5.3 (evals are gates)

A patch release: the kit now teaches how to trust an eval of agent work, and says plainly that
its own harness is not yet measured that way.

- [GATES §8](gates/GATES.md#evals-are-gates-grade-the-grader-before-the-score) gains "Evals are
  gates: grade the grader before the score": every case's grader is run with no model on four
  trees (do-nothing, gaming, wrong but plausible: all fail; a reference: passes) and kept as a
  selftest; graders load from the base commit, never the agent's workspace; each hidden test
  prints its own pass and the grader counts them; a harness A/B also counts agent dispatches,
  skill invocations and gate runs, because a delta near zero with zero invocations means the
  harness was never reached. Source: the public
  [doxuta/nexus#51](https://github.com/doxuta/nexus/pull/51) (6cc98e3): WITH 8/8, WITHOUT 7/8,
  no with-arm run used the harness, and four verifier rounds grew the selftest from 16 to 31
  cases.
- [HARNESS](harness/HARNESS.md) gains "Measuring the harness itself": `claude plugin eval` with
  and without the harness, graded by real commands, and what to count.
- README and README.vi: "What still fails or is unmeasured" now says the kit's own harness has
  no A/B yet; the Links row reads 470.
- Files: `gates/GATES.md`, `harness/HARNESS.md`, `README.md`, `README.vi.md`, `VERSION`, and the
  version lines in `AI-ONBOARDING.md`, `constitution/constitution-template.md`,
  `sync/DAILY-SYNC.md`, `model/SPEC-FLOW.md`.

Adopters — action required: none. `adopt.py --upgrade` replaces the constitution template, whose
only change is its version line.

## 2026-10-29 — v1.5.2 (Spec Kit 1.2.5)

A patch release: the tested Spec Kit moves from 1.2.1 to **1.2.5** (released 2026-10-28, on
PyPI), and the install line becomes `uv tool install specify-cli==1.2.5`. Upstream
`v1.2.1...v1.2.5` (266 files) changes nothing under `templates/` or `scripts/bash/`, nor the
LICENSE, so the overrides carry over unchanged.

- Every scripted check in `speckit/README.md` re-run on 1.2.5 beside 1.2.1, kit 1.5.2 adopted
  first: all green, the overrides resolve byte-identical, `adopt.py --check` "37 file(s) match
  the manifest", and init output differs from 1.2.1 only in version stamps and install times.
  New check: `specify init --here --force` over existing specs keeps the numbering (the next
  feature is `003`). Results in
  [Verified on 2026-10-29](speckit/README.md#verified-on-2026-10-29-specify-cli-125).
- `bin/adopt.py` `TESTED_SPECKIT` is `1.2.5`, so its `Next:` list prints the new install line.
- Files: `speckit/README.md`, `bin/adopt.py`, `THIRD_PARTY_NOTICES.md` (checked at tag `v1.2.5`),
  `model/SPEC-FLOW.md`, `model/PHASE-0.md`, `sync/DAILY-SYNC.md`, `VERSION`, and the version
  lines in `README.md`, `README.vi.md`, `AI-ONBOARDING.md`, `constitution/constitution-template.md`.
- Not repeated: the two live `claude -p` runs (`/speckit-specify`, `/speckit-plan`,
  `/speckit-tasks`) from 2026-09-29.

Adopters — action required: none. Moving your project to Spec Kit 1.2.5 is optional (1.2.1
still works with this kit); if you move, follow "Upgrade Spec Kit" in
[DAILY-SYNC](sync/DAILY-SYNC.md). `adopt.py --upgrade` replaces the constitution template, whose
only change is its version line.

## 2026-10-28 — v1.5.1 (testing code that calls a model: record and replay)

A doctrine patch to `gates/GATES.md` §8, from the source factory ([`doxuta/nexus`](https://github.com/doxuta/nexus)):
the defect in the README Proof table where a recorded-response replay crossed users (fixed there
2026-10-16), and two rules from 2026-10-27 on refusals and streamed responses. The kit cited the
defect but taught nothing that prevents it. No template, script or hook changes.

- **New §8 subsection "Testing code that calls a model: record and replay"**, four failure
  modes with a guard each: a silent live run (one mode setting read at boot, unset means
  `replay`, a miss fails instead of calling the provider), a stale cassette (fail and print the
  re-record command, never serve the nearest match), a fingerprint too narrow (hash model,
  system prompt, every message, offered tools and sampling settings; leave out request ids and
  timestamps; test both directions), a usage canary that alarms under replay.
- **Refusals are an outcome**: read every shape a provider uses, store `ok` / `max_steps` /
  `refused` per turn, keep a refused turn out of the next request's history.
- **Streams fold into the same response object** the recorder reads; a tool call with no
  arguments is `{}`; a cut stream is an error and a stall a timeout, never a partial success.
- `sync/DAILY-SYNC.md` no longer calls the source factory private; it is public.
- Factory commits absorbed: e247f35, b85bac4 (2026-10-16, the replay key), 59b2f94
  (2026-10-21), be98092, b7e6a36 (2026-10-27, refusals and streams).
- Files: `gates/GATES.md`, `sync/DAILY-SYNC.md`, `VERSION`, the version lines in `README.md`,
  `README.vi.md`, `AI-ONBOARDING.md`, `constitution/constitution-template.md`.

Adopters — action required: none. If your product calls a model, check your replay key against
the fingerprint rule; that check is the one that would have caught the crossed-user replay.

## 2026-10-23 — v1.5.0 (the orphan-endpoint gate stops counting comments and mid-URL matches)

A gate fix, from a false green in the source factory on 2026-10-22: its orphan gate counted a
code comment as a caller and let a route whose first segment is a parameter match any literal
segment, so two routes nobody called passed. Reproduced in the kit's own gate with the shipped
Express example config: `app.get('/:entity/members')` "called" by
`` fetch(`/admin/teams/${t}/members`) `` and `app.get('/reports/export')` "called" by a
`// TODO` comment, exit 0. Both now red.

- **Comments are removed before matching**: `//` and `/* */` in JS/TS-family files (and Go,
  Java, Kotlin, Swift, Dart, C#, Rust), `#` in Python and Ruby. String, template (with nested
  `${...}`) and regex literals are kept, so `"https://host/x"` and `/\/\/+/` are not comments.
- **The left side is anchored**: a caller is a string literal that starts with the route,
  after at most one leading `${base}` / `{base}`, a `scheme://host`, and a declared mount
  prefix. `` `/teams/${id}/members` `` and `"/admin/members"` no longer call `/members`.
- **A leading parameter matches only a placeholder** (`${...}`, `{...}`, `%s`): `/:org/members`
  is called by `` `/${org}/members` ``, not by `"/acme/members"`.
- **New optional key `prefix: /api`** (repeatable) for routers mounted under a path. Before
  this release any prefix was accepted silently.
- 8 new test cases (checks 45 → 65) in `gates/check-orphan-endpoints.test.sh` (comment, block comment, Python
  comment, leading param, mid-URL, undeclared and declared prefix, full URL, regex literal,
  nested template). Each of seven deliberate breaks of the new code (no comment removal, no
  anchor, leading param as any segment, no regex-literal or `${...}` handling, prefix or `#`
  comments ignored) turns at least one case red. The BLIND TO header lists what is still blind.
- Files: `gates/check-orphan-endpoints.sh`, `gates/check-orphan-endpoints.test.sh`,
  `gates/orphan-endpoints.conf.example`, `gates/GATES.md`, `VERSION`, the version lines in
  `README.md`, `README.vi.md`, `AI-ONBOARDING.md`, `constitution/constitution-template.md`.

Adopters — action required: re-run the gate. Routes that passed only through a comment or a
mid-URL match now show as orphans (wire the caller or allow-list it with a reason). If your
client calls routes under a mount prefix (`/api/tasks` for a router that defines `/tasks`), add
`prefix: /api` to `gates/orphan-endpoints.conf`, or those routes turn red too.

## 2026-10-20 — v1.4.3 (two eval rules and how to prove a race fix)

A doctrine patch to `gates/GATES.md` §8, from three lessons in the source factory on
2026-10-17. No template, script or hook changes.

- **Read every failing transcript before acting on a score**, and label each failure model vs
  tool/cap/environment. Two models tied at pass@1 0.85; two of the three failures were a tool
  cap, found only by reading transcripts.
- **A grader rule written after a result is disclosed** with the old-rule score beside it.
- **Prove a race fix by forcing the race** until the old code fails every run with the
  production signature (10/10 and 20/20 in the source cases), then pass under the same forcing;
  a bounded retry states its ceiling. §8 already said "never rerun until green" but not how to
  prove the fix.
- Files: `gates/GATES.md`, `VERSION`, the version lines in `README.md`, `README.vi.md`,
  `AI-ONBOARDING.md`, `constitution/constitution-template.md`.

Adopters — action required: none.

## 2026-10-17 — v1.4.2 (Spec Kit 1.2.1, now from PyPI)

A patch release: the tested Spec Kit moves from 1.1.0 to **1.2.1**, and the install line stops
going through a git tag. No factory commits absorbed.

- **Spec Kit 1.2.1 is the tested version, installed with `uv tool install specify-cli==1.2.1`.**
  The kit's claim that 1.1.0 "is not on PyPI (the newest there is 1.0.13)" was stale: PyPI skipped
  1.1.0 but carries 1.1.1 through 1.2.1. The git-tag form stays documented for a release PyPI
  lacks. Upstream `v1.1.0...v1.2.1` changes neither template the kit overrides nor the LICENSE, so
  the three overrides carry over unchanged. Installed side by side with 1.1.0, each in its own
  `UV_TOOL_DIR`, and every scripted check in `speckit/README.md` re-run (template resolution,
  the flow scripts, the Vietnamese feature name, the three spec gates red-then-green):
  [Verified on 2026-10-17](speckit/README.md#verified-on-2026-10-17-specify-cli-121). The two live
  `claude -p` runs were not repeated.
- **Two upstream behaviour changes to know.** `setup-plan.sh` now exits 1 instead of leaving an
  empty `plan.md` when no plan template resolves, and `check-prerequisites.sh` exits 1 on an empty
  `plan.md`. `/speckit-taskstoissues` is deprecated for the `github` extension; `model/SPEC-FLOW.md`
  and `harness/HARNESS.md` say so.
- **A Proof block in the README** (`README.md`, `README.vi.md`): the numbers the kit already
  measured, each linked to its method — the guard's 6,638-command replay (800 asks, 77 after the
  fix), the 2,002-command replay (8.2% → 4.4%), the 408-command false-positive corpus (0
  interrupted), 1,432 test checks across 8 suites, the 141/142 environment-graded test — and a
  "what still fails" paragraph.
- Files: `bin/adopt.py` (`TESTED_SPECKIT`, the "Next:" install line), `speckit/README.md`, both
  overrides' header comment, `constitution/constitution-template.md` (the Spec Kit version line),
  `README.md`, `README.vi.md`, `AI-ONBOARDING.md`, `model/PHASE-0.md`, `model/SPEC-FLOW.md`,
  `harness/HARNESS.md`, `sync/DAILY-SYNC.md`, `THIRD_PARTY_NOTICES.md`, `VERSION`.

**Adopters — action required:** `python3 factory/bin/adopt.py --upgrade`. Run from a 1.4.1
adoption (`--profile cli`) it replaced 4 unmodified kit-owned files and offered
`.specify/memory/constitution.md` as a `.factory-new` (the Spec Kit version line changed):
`diff -u` it, merge, delete the `.factory-new`, and `adopt.py --check` is green again
("37 file(s) match the manifest"). Moving your project to Spec Kit 1.2.1 is optional (1.1.0 still
works with this kit); the steps are "Upgrade Spec Kit" in [`sync/DAILY-SYNC.md`](sync/DAILY-SYNC.md).

## 2026-10-07 — v1.4.1 (Spec Kit 1.1.0, and three lessons about acceptance runs)

A patch release: the tested Spec Kit moves from 1.0.12 to **1.1.0**, and the factory's last
six commits (`3a7388b3`, `9af68bf8`, `2cf42948`, `88d8cbb5`, all acceptance scripts) yield three
lessons that were not in the kit.

- **Spec Kit 1.1.0 is the tested version.** Installed side by side with 1.0.12 and 1.0.13, each in
  its own `UV_TOOL_DIR`. The core templates and every `/speckit-*` skill are byte-identical, so
  the three overrides carry over unchanged; only `common.sh` and `create-new-feature.sh` differ.
  The scripted checks of `speckit/README.md` were re-run (from an idea without a terminal and under
  a pseudo-terminal, brownfield, template resolution, the three spec gates) and all pass; the two
  live `claude -p` runs were not repeated. One reason to move: 1.0.12 turned the feature name
  "Quản lý khách hàng tiềm năng" into `002-qu-n-l`; 1.1.0 writes `002-quản-lý-khách`, and the
  gates accept it. Another thing to know: **1.1.0 is not on PyPI** (the newest there is 1.0.13),
  so the install line is now `uv tool install specify-cli --from
  git+https://github.com/github/spec-kit.git@v1.1.0`; `adopt.py`'s "Next:" list prints it.
  Dated "checked with 1.0.12" claims in `harness/HARNESS.md`, `model/RETROFIT-PLAYBOOK.md`, the
  worked examples and `vision-template.md` were not re-run and still say 1.0.12.
- **Watch it fail first** (new in [GATES §3](gates/GATES.md); pointers in `model/SPEC-FLOW.md`
  step 9 and `model/RETROFIT-PLAYBOOK.md` §3). An acceptance run counts only if the same script was
  seen red against a build without the change; the record carries both runs. Factory evidence:
  a build missing one wire ended 7 points short, the finished build reached 11 of 11.
- **Acceptance scripts rot and leave residue** (two new bullets in GATES §6). A script that
  hard-codes what the screen now prints as a label turns a correct server red; derive the
  expectation from the API the screen calls. A cleanup that soft-deletes left ten plaintext
  secret keys behind; remove for real, use a disposable clone, or assert zero residue.

**Adopters — action required:** `python3 factory/bin/adopt.py --upgrade`. Run from a 1.4.0
adoption it replaced 3 unmodified kit-owned files and offered
`.specify/memory/constitution.md` as a `.factory-new` (the kit's Spec Kit version line changed):
`diff -u` it, merge what applies, delete the `.factory-new`, and `adopt.py --check` is green again.
Moving your own project to Spec Kit 1.1.0 is optional (1.0.12 still works with this kit); the
steps are "Upgrade Spec Kit" in [`sync/DAILY-SYNC.md`](sync/DAILY-SYNC.md), with the
`--from git+…@v1.1.0` install form.

## 2026-09-29 — v1.4.0 (from an idea, for more than one kind of product — and the gates ship)

A readiness assessment asked one question of v1.3.2: *can this kit take any project from an
idea to shipped?* **87 agents** — six thematic dimensions, two end-to-end simulations from an
empty directory (a clinic-booking web app and a Python CLI over bank CSVs), one completeness
critic — with every finding put to independent verifiers (two for each major or blocker, a
tie-breaker on disagreement). **48 findings, none refuted outright**; filed as 2 blockers, 25
majors, 21 minors, and after verification **0 blockers**, 22 majors, 26 minors: the CRLF
blocker (F1) did not reproduce under the MSYS2-patched bash Git for Windows runs hooks with. The
verdict: *every project* — `not-ready`; *from an idea* — `usable-with-gaps`. Both simulations
reached GATE GREEN, but the kit had packaged one archetype (multi-tenant web SaaS) as if it
were universal, shipped one of the seven gates it describes, and had no upgrade path: the CLI
run needed **228 lines of kit adaptation for 204 lines of product**. This release answers all
48, built by seven file-disjoint workstreams against one written contract, then integrated.

- **The gate chain is a program now, not a paragraph.** `gates/run-chain.sh` runs the slots of
  `gates/chain.conf` in order — format, static, test, build, orphan-endpoints, acceptance,
  doc-sync, spec-approval, spec-numbers — stops at the first red, and exits 2 on a malformed
  file. `TODO` is red and prints "not wired"; `NA: <reason>` needs its reason and prints it
  every run; an all-N/A chain is refused. New gates, each with a BLIND TO block and a test in
  both directions: `check-spec-approval.sh` (a ticked task on a draft spec; `approved` without
  `approved_by`/`approved_on`; `accepted` without an acceptance record), `check-spec-numbers.sh`
  (two specs with one number — reproduced with real Spec Kit 1.0.12 on two merged branches),
  both reading specs through the same parser as doc-sync, and a stack-neutral
  `check-orphan-endpoints.sh` configured per project.
  `check-plan-sync.sh` gains spec-corpus mode as its no-argument default; before, it was red on
  a fresh project or green without checking anything. `hooks/pre-commit` and a CI job enforce
  the chain once feature 001 has wired it. One lesson paid for on the way, now in GATES §6: a
  pre-commit hook in a linked worktree receives `GIT_DIR` and `GIT_INDEX_FILE`, and a slot whose
  tests built a scratch repository committed into the outer one and set `core.bare=true` on it.
- **Specs carry a record the gates can read.** Real YAML frontmatter at line 1 (`feature`,
  `status`, `epic`, `approved_by`, `approved_on`); the lifecycle draft → approved → accepted →
  released, plus superseded; and `specs/<id>/acceptance.md`, written by someone other than the
  builder. Spec Kit template overrides (`speckit/overrides/`) put the frontmatter and required
  test tasks into what `/speckit-specify` and `/speckit-tasks` generate — before, Spec Kit's
  defaults won and specs had no frontmatter at all. In an adopted project the resolver returns
  the override byte for byte; one live run of each command kept both.
- **`bin/adopt.py` rewritten: merge, upgrade, audit.** It merges into an existing `.claude/`
  (1.3.x refused one) and never overwrites a differing file (`<file>.factory-new` instead); a
  manifest separates kit-owned from adopter-filled files, so `--upgrade` replaces only what you
  never touched; `--check` audits drift, links, frontmatter, line endings and — added in
  integration — `chain.conf` syntax; nine archetype profiles drop the rules that do not apply;
  `--register-guard`, `--install-git-hook` and `--ci github` do the wiring. (The agents'
  INVARIANTS blocks and the installed CI job, which the adopter fills, count as adopter-filled
  since the review round below.) It refuses to
  install an agent, rule or skill whose frontmatter is not at byte 0: in v1.3.x all four agents
  loaded as documentation, not subagents, and every rule loaded in every session. Integration
  also made it emulate Claude Code 2.1.284's frontmatter parser, which ends the block at the
  first `---` anywhere — the first draft of this release's rules had one in a comment.
- **The careful guard was rebuilt, because v1.3.2's deny tier had holes.** Tested before the
  rewrite, `rm -rf /` returned `{}` (allow) inside `if … then … fi`, a subshell, a function
  body, `$(…)`, a heredoc fed to `bash`, and `echo "…" | sh`; a 129-character `base64` line took
  69 s against a 10 s hook timeout, and a timed-out hook blocks nothing. The regex matcher is
  replaced by a lexer for bash and one for PowerShell. Deny now covers every tool and shell form
  of writing, moving or deleting the guard's files, the gate scripts and Claude Code's managed
  settings, after path normalisation; raw block-device writes and eFuse burns; and recursive
  delete of `.git` or `.specify` in a repository with no remote. New asks: cloud and IaC
  teardown, warehouse SQL, ORM resets, publish, `--no-verify`, `core.hooksPath`, `adopt.py
  --upgrade`. `careful.json` adds project rules and can remove none, and a typo in it turns
  every pass into an ask instead of quietly dropping a rule. The registered command fails
  closed. Integration closed one more hole: `harness/settings.json.template` was editable while
  `adopt.py --register-guard` is allowed, so one edit plus one allowed command could rewrite the
  guarded `settings.json`; the template is now guarded (5 rows; removing the rule fails 3). The
  test table grew from 142 to **722 rows** (550 at integration, 63 added in the first review
  round and 109 in the second), hermetic (it builds its own repos, so it passes on any branch or
  detached `HEAD`), plus 1,680 generated variants that must stay deny, 480 of them with
  abbreviated long options — the generator's first run found three escapes, fixed. Its
  false-positive corpus: **395 ordinary commands, 0 interrupted**. Replaying the 2,002 unique
  shell commands from the sessions that built this release (measured before the review rounds):
  v1.3.2 interrupted 165 (8.2%), v1.4.0 interrupts 89 (4.4%), every one by a designed rule. The
  cost: about 75 ms per call, up from 48.
- **The kit stops assuming one kind of product.** The constitution template keeps Articles
  I–VII but gains an "Adapting at ratification" block (what is fixed, what is a slot, what may
  be N/A with a dated reason — never deleted), Article V becomes the product's real entry point,
  and Article VI splits into three always-clauses (gates decide done, tests first, acceptance by
  a non-builder) and a conditional one (least privilege, where there is an authorization
  boundary). New: `constitution/vision-template.md`; `model/PHASE-0.md`, from an idea to feature
  001, the walking skeleton that wires the chain; `model/ARCHETYPES.md`, 12 archetypes, each
  with its profile, slot choices, chain N/A reasons, `careful.json` additions and release gate;
  `model/NON-FEATURE-WORK.md`, lanes for bugs, hotfixes, security, refactors and chores,
  spikes, and releases. A second worked example, `examples/budget-cli/` (a single-user CLI,
  accepted from a fresh clone); `examples/todo-api/` regenerated in Spec Kit's real formats, its
  context file renamed `CLAUDE.example.md` — as `.claude/CLAUDE.md` Claude Code loaded it into
  the adopter's session as project instructions.
- **Doctrine made consistent.** One wording for code-vs-spec disagreements, verbatim in 10
  files (the kit gave opposite remedies before); SPEC-FLOW's claim that Spec Kit's pipeline
  pauses for approval corrected (only under `specify workflow run`; otherwise the spec-approval
  gate enforces it); HARNESS §7 states which hosts and platforms are tested and what each other
  host needs ported.
- **Hygiene.** `.gitattributes` pins LF (an `autocrlf=true` clone now yields a working hook
  shim; the v1.3.2 control exits 2); a kit CI runs every test, the link check and the examples'
  spec gates on Linux and macOS, as checked out and detached — its first macOS run (072be93)
  failed: BSD `seq 5 4` counts down where GNU prints nothing, so a plan-sync fixture grew two
  phantom rows, which the Linux build of bash 3.2 had not caught; fixed in db0d296, after which
  all four jobs passed; `THIRD_PARTY_NOTICES.md` carries
  the upstream copyright lines, checked against each LICENSE; `VERSION`. One deviation from the
  plan: `specify init` gets `--non-interactive`, because under a pseudo-terminal it waited at
  "Choose script type" until killed.

**Review fix round (same day).** Three adversarial reviews and three end-to-end runs of this
release (a Go library from an empty directory with real Claude Code 2.1.284 headless sessions,
a web regression, a v1.3.2 → 1.4.0 upgrade with brownfield merges and teammate clones) filed
**42 findings: 13 majors, 29 minors, no blocker. 41 fixed, each reproduced first and pinned by
a test where code changed; 1 deferred** (tagging v1.4.0 and publishing its GitHub Release, a
maintainer step after merge). The ones that change behaviour:
- *The guard.* Abbreviated long options ran as the full option while every rule returned `{}`
  — `rm --recurs --forc ~`, `git push --delet origin main`, `git commit --no-verif`,
  `adopt.py --upg`; the rules now read options the way getopt_long, git and argparse do, and
  `adopt.py` accepts no abbreviation. The CI job `--ci github` installs could be edited, `git
  rm`-ed or overwritten with `{}` while an edit to `chain.conf` asked; it now asks, as do edits
  to `.git/config` and `.git/hooks/*`. An emptied shim exited 0 with no output — no decision,
  so a silent pass; the registered command now also blocks when the shim prints no JSON (re-run
  `--register-guard`). `find`-based `__pycache__`/`*.pyc` cleanup is silent, like `rm -rf
  __pycache__`.
- *adopt.py.* `--check` fails on a guard or gate script that differs from the kit's (a kept
  v1.3.2 matcher, an emptied shim and a brownfield gate that shadowed the kit's all passed with
  a warning), on a script without its execute bit on disk or in the index (a `.factory-new`
  taken by `mv` silently disabled the pre-commit hook; `.factory-new` of a script is now
  executable), and on a `factory/` older than what the project installed — a teammate's stale
  submodule, where `--upgrade` used to reinstall the older guard with a green `--check`; now
  `adopt.py` refuses there unless `--upgrade --allow-downgrade`. It warns on a clone whose
  `core.hooksPath` is not wired and on unfilled placeholders, and on a deleted CI job or hook
  (the second round below made that a failure). The appended `.gitattributes` rule `gates/**
  text eol=lf` rewrote the CRLF bytes inside every binary under `gates/` (a PNG's signature);
  the rules are now by extension (since the second round, the hook by name), and an earlier
  block is replaced. The constitution override's links are written for `.specify/memory/`, where
  `/speckit-constitution` copies them (one run had left 18 dead links). `--check` no longer runs
  a `run-chain.sh` the kit did not write, `.claude/settings.json.template` is no longer
  installed, a profile change is no longer blamed on the kit, a pristine v1.3 duplicate of the
  guard is recognised by `factory/`'s history, a rule without frontmatter is valid, and `--ci
  github` refuses in a project below the repository root, where GitHub would never read the job.
- *The spec gates.* `check-plan-sync.sh` read a 1.3.x `| ⬜ | M1-T2 |` table as no tasks, so a
  shipped spec with an open row was green in both gates; those rows are now tasks (with a
  warning to convert), and a task-less `tasks.md` past draft is red. `check-spec-approval.sh`
  is red on an open `[NEEDS CLARIFICATION]` marker in a spec past draft.
- *Doctrine.* "No commit on red, no exceptions" in six loaded files contradicted PHASE-0's
  feature-001 bootstrap; the exception is now defined once, in GATES §1, and every other
  statement points to it. Nothing a planning session loads named the kit's hook and CI
  installer, and both of a reviewer's `/speckit-plan` runs invented `.githooks/` and a workflow;
  `CLAUDE.md`, the tasks override and `plan-and-tdd` now name
  `adopt.py --install-git-hook --ci github`, and a bare `/speckit-plan` run after the fix
  planned exactly that. Every teammate document now says each clone runs `--install-git-hook`
  once. The support envelope said "Tested" on macOS and WSL with no run behind either; it now
  says what ran: CI on Linux and macOS, headless Claude Code on Linux, nothing on WSL or
  Windows. Smaller fixes: the release-notes script printed nothing on a first release; the
  agents' INVARIANTS copy and the vision template left dead links; Prettier's ignore list
  omitted `specs/`; a Go line for the library archetype; stale counts; release-step order.
The integration numbers below are from before this round; after it, 8 suites, **1,312 checks,
0 failed** — adopt 402, careful 613, plan-sync 97, spec-approval 65, run-chain 56,
orphan-endpoints 45, spec-numbers 21, metrics 13 — on Linux under bash 5.2 with Python 3.11
and again under bash 3.2.57 with Python 3.8. Kit links: 62 files, 445 relative links, 0 dead. A
fresh smoke adoption of this tree as a submodule tagged v1.4.0 (`--profile cli`, then real
`specify init`): `--check` clean; after `--register-guard`, `rm -rf ~` and `rm --recurs --forc ~`
denied, `git commit --no-verif` and an Edit of the CI job asked, the dry-run probe passed; the
hook refused a commit on the red chain; a `--recurse-submodules` clone warned until it ran
`--install-git-hook`; an emptied shim blocked with exit 2 and failed `--check`.

**Second review round (same day).** A second adversarial pass on the guard and a second
whole-kit pass — which re-ran the evidence for all 13 first-round majors, found one of them (the
CI job) only partly closed, and took a new archetype, a Data/ML pipeline, from an idea to a green
chain and an accepted spec — filed **8 findings: 2 majors, 6 minors. All 8 reproduced and fixed,
none rejected, none deferred;** the seven that changed behaviour are pinned by tests that fail on
the first-round tree, and the eighth (rows for deny shapes that already held) by rows that keep
them.
- *Force beats a lease.* `git push --force-with-lease --force origin main` (or `-f
  --force-if-includes`) was asked, with a reason saying it "refuses if the remote moved",
  instead of denied — and git 2.43 overwrote a remote a teammate had moved, because plain force
  defeats the lease. Plain force or a `+refspec` now decides, whatever lease sits beside it;
  `--force-with-lease` alone still asks, and `--force-if-includes` alone, a no-op, passes.
- *The CI job went with its directory.* `git rm -r .github`, `mv .github …`, `git mv
  .github/workflows …` and `git restore --source=HEAD~5 .github` returned `{}`; the commit
  passed the hook, CI stopped running the chain, and `adopt.py --check` said OK with a warning.
  A directory holding the job now asks too — `git rm`/`mv`/`checkout`/`restore`, `mv`,
  `rm -r`, `cp -r`, `rsync`, `tar -C`, `find -exec`, PowerShell `Move-Item`/`Remove-Item` — on
  disk evidence, so a `.github` without the job stays silent; and `--check` fails while the job
  is gone, unless another workflow runs `gates/run-chain.sh`.
- *Minors.* Any directory named `gates` was the gate chain: editing, moving or restoring
  feature-flag code under `src/gates/hooks/` drew 12 denies and 1 ask across 16 ordinary
  commands, and `careful.json`, additive only, could not relieve it. The chain is now the
  project's `gates/`, a `gates/` holding `run-chain.sh` (the kit copy), or one the matcher cannot
  look at (a relative `gates/…`, a path built at runtime); `git -C` pathspecs are resolved
  against the `-C` directory, and pathspec magic (`:/gates`) against the path it names.
  `core.hooksPath` could be dropped through `git --config-env`, `git config
  --remove-section`/`--rename-section core`, `git config --edit` or an `include.path`
  (`--config-env`, `--remove-section` and `include.path` each landed a red commit when
  measured); all ask now. `git update-index --chmod=-x` on the pre-commit hook passed while
  `chmod -x` was denied, and every later clone ignored the hook; `--chmod` other than `+x` and
  `--cacheinfo` on a guarded file are denied, `--assume-unchanged`/`--skip-worktree` on a gate
  file asks. The appended `.gitattributes` kept one directory rule, `gates/hooks/*`, which
  rewrote a PNG there; the hook is pinned by name and the earlier block is replaced.
  ARCHETYPES' CLI tag rule asked on a branch named `v2-api-cleanup`; it now needs
  `v<digits>.<digits>`, and the guard's table loads every `careful.json` stanza in ARCHETYPES
  and checks that rule both ways. Eight deny shapes SKILL.md documents (`chown`, `chgrp`,
  `chattr`, `setfacl`, `shred`, `vi`, `nano`, `git mv` on a guarded file) had no row; each has
  one now, with an allow row beside it.
After it, 8 suites, **1,432 checks, 0 failed** — adopt 413, careful 722, plan-sync 97,
spec-approval 65, run-chain 56, orphan-endpoints 45, spec-numbers 21, metrics 13 — on Linux
under bash 5.2 with Python 3.11 and again under bash 3.2.57 with Python 3.8. Against the
first-round tree the new tests fail: 53 table rows and the corpus check (7 commands), 2
ARCHETYPES checks, 10 adopt checks. The guard reviewer's own 462-command corpus: 12 denies
before, none after (its 2 designed asks remain). Kit links: 62 files, 445 relative links, 0
dead. A fresh smoke adoption of this tree as a submodule tagged v1.4.0 (`--profile cli`, real
`specify init`): `--check` clean; after `--register-guard`, `rm -rf ~` and `git push
--force-with-lease --force origin main` denied, `git mv src/gates src/feature_gates` and an
Edit under it passed, the dry-run probe passed; after `--install-git-hook --ci github` the hook
refused a commit on the red chain; `git rm -r .github` asked, and once a human committed it,
`--check` failed until `--ci github` reinstalled the job.

**Measured in the integration pass.** 8 suites, **1,140 checks, 0 failed** — adopt 309,
careful 550, plan-sync 89 (its original 8 rows unchanged), spec-approval 57, run-chain 56,
orphan-endpoints 45, spec-numbers 21, metrics 13 — under bash 5.2 with Python 3.11 and again
under bash 3.2.57 with Python 3.8; the same on a detached clone. Kit links: 62 files, 433
relative links, 0 dead. A from-idea smoke adoption of this tree as a submodule tagged v1.4.0:
`adopt.py --profile cli` installed 38 files; `specify init --force` changed none of them;
`--check` clean; `--register-guard` twice gave a byte-identical `settings.json`; through the
registered command, `rm -rf ~` and `rm .claude/hooks/check-careful.sh` denied, `ls` passed,
`git commit --no-verify` asked, and the pre-commit hook refused a commit on the red chain.
Changed test expectations, each deliberate: careful's `/etc` rows moved to `/srv` (`/etc` holds
managed settings, so deleting it is now deny); `tee` onto an ordinary file is now silent; an
`adopt.test.sh` fixture that filled `chain.conf` by appending a second `format:` line — a file
the runner rejects — now fills the `TODO` line.

**Adopters — action required:** a human runs these (from 1.4.0 on the guard asks when an agent
runs `--upgrade`; the v1.3.x guard you have installed does not).
```bash
git -C factory fetch --tags && git -C factory checkout v1.4.0
python3 factory/bin/adopt.py --upgrade --profile <p>   # your profile: no manifest yet, so the
                                            # kit cannot know which rules you dropped. Every
                                            # differing file becomes a .factory-new, with a
                                            # review list; nothing replaced
# for each: diff -u <file> <file>.factory-new, merge, delete the .factory-new. Take
# .claude/hooks/check-careful.py and .sh WHOLE and move any local rule into careful.json:
# a kept v1.3.x matcher fails --check (and passes the live probes, which is why they are not enough)
python3 .claude/hooks/check-careful.py --check-config   # after adapting .claude/hooks/careful.json
bash .claude/hooks/check-careful.test.sh                # the whole table, in your project
python3 factory/bin/adopt.py --register-guard           # new matchers and the fail-closed command
python3 factory/bin/adopt.py --check                    # exit 0 before you commit
```
Then re-run the careful live probes (SKILL.md, "Verification") and commit everything
`git status` shows except `*.factory-new`. Add the frontmatter to existing specs and
`acceptance.md` to shipped ones, and convert `tasks.md` tables to `- [ ] T001` lines (GATES §7,
"Upgrading from 1.3.x"); wire `gates/chain.conf`. A v1.3.x constitution saved from the kit's
template has links written for `factory/constitution/`: `--check` names each and its new target,
and re-pointing them is an amendment the owner approves; a constitution kept elsewhere (a root
`constitution.md`) moves to `.specify/memory/`. A bare `check-plan-sync.sh` now reads `specs/`;
the 1.3.x blueprint "understate" check (the `epic_sentinels` map inside it) is gone — if you had
filled it, keep that code as a gate of your own. Once the hook is installed, every clone runs
`adopt.py --install-git-hook` once. **Never pin a tag older than v1.3.0**: v1.0.0–v1.2.0 ship a
guard whose decisions Claude Code ignores.

**Still not covered.** The test suites ran in CI on Linux and macOS (runs 36603702199 and
36603705592, all four jobs green at db0d296), but nothing has run on WSL or on a Windows host,
and no full from-idea adoption has run on a Mac. Native Windows without Git Bash has no guard.
Hosts other than Claude Code need the harness and guard ported by hand; the per-host table comes
from documentation and source, not runs. The guard's two live probes ran in headless Claude
Code 2.1.284 sessions on Linux during review; the rest of its verification is payloads through
its registered command. It cannot see what a script or a formatter run over the whole tree
writes, and a session started below the project root runs without it (per Claude Code's docs).
Reachability gates exist for HTTP routes only. The LLM/ML eval doctrine (GATES §8) is not yet
measured on an adoption. The spec gates prove a well-formed record exists, not that the run
happened. `git merge`, `rebase` and `cherry-pick` skip pre-commit; CI is the backstop. The game
archetype has no profile. No GitHub Release has been published for any tag.

## 2026-09-11 (evening) — v1.3.2 (the guard was interrupting one command in eight)

Replaying **6,638 real shell commands** from 48h of work through the guard: **800 asks**, one
interruption every eight commands. Three of our own rules caused 85% of it — `-i` listed as a
write-flag so **`grep -i`** counted as writing; any redirect onto an absolute or home path
flagged, i.e. `cat > ~/notes.md`; and SQL keywords matching the word "Update" in grep patterns
and in paths like `specs/029-audit-log/`. All three narrowed, plus the matcher now resolves
`VAR=` and `cd <scratch>` declared in the same command. **800 → 77 (12% → 1.2%)**, and the
variable resolution made the guard *stronger* by accident: `R=/ ; rm -rf "$R"` went from ask to
deny. GATES §6 gains the rule this paid for: **a gate's false-positive rate is a safety number**
— one that fires on ordinary work gets dismissed unread, then switched off, which ends exactly
where the inert version did. Table 127 → 142 cases.

## 2026-09-11 (later) — v1.3.1 (a screenshot refuted the doctrine written yesterday)

- **The guard stopped interrupting housekeeping.** Dropping the old `bin`/`tmp` allowlist entries
  was right — written as `*/bin`/`*/tmp`, they swallowed `rm -rf /usr/bin` and `rm -rf /tmp` — but
  it left every `rm -rf /tmp/<scratch>` asking, dozens of times a session. Recursive delete
  strictly INSIDE a temp root now passes silently; the root itself, a `..` segment, or one
  non-scratch target in the same command still stops it. **A guard that cries wolf on routine
  cleanup gets switched off, and then guards nothing** — that is now a design rule here, not an
  afterthought.
- **GATES §6's auto-answer rule was WRONG and is rewritten.** Yesterday's entry stated, from a
  desktop measurement, that a host in skip-permissions mode auto-approves every "ask", therefore
  "only a hard refusal is real". A photograph of the same hook, same host mode, raising a genuine
  *Allow once / Deny* dialog on **mobile** refuted it inside a day. Corrected: **deny is a wall
  everywhere; ask is a wall wherever a human is actually looking** — and the rule now carries the
  method lesson that produced the error, that one surface is not the system. Both consequences
  bind: do not lean on `ask` unattended, and do not scatter it either.
- Test table 116 → 127 cases: five scratch-cleanup cases that must stay silent, six temp-root and
  climb-out cases that must not.

## 2026-09-11 — v1.3.0 (the adoption path was broken; an audit of the kit itself)

An 8-dimension adversarial audit of this repo (129 agents, every finding put through two
independent refuters) returned **23 surviving findings — 3 blockers, 6 majors**. One dimension
came back `not-ready`, seven `usable-with-gaps`, none `solid`. The theme: the doctrine is
sound and the **delivery** was broken. Everything below is fixed, with a runnable check.

- **`bin/adopt.py` (new)** replaces the hand-run copy-and-sed recipe in AI-ONBOARDING §2, which
  was wrong three independent ways: it sed-ed `.claude/CLAUDE.md`, a file the copy never creates
  (hard error on step 2 of 6, every adoption); its single global substitution mangled depth-3
  skill links while never touching depth-1 files — **20 of 82 links dead, silently**; and
  `sed -i ''` is BSD-only. The rule it missed: only the prefix that ESCAPES the harness tree may
  be rewritten, and that depth differs per file. The script rewrites per depth, installs the
  hooks, copies the gate **and its test**, then resolves every link and **exits non-zero if any
  is dead** — README says broken cross-links are bugs, so now the kit proves it. Measured on a
  clean adoption: 82 links, 0 broken.
- **The guardrail is now actually installed.** Nothing in the adoption path mentioned `careful`
  at all (`grep careful AI-ONBOARDING.md` → 0 hits), and the only wiring snippet registered the
  `Bash` matcher alone, so v1.3.0's guard-file tier could never fire. New
  `harness/settings.json.template` carries **both** `PreToolUse` matchers, adopt.py copies the
  hooks, and AI-ONBOARDING gains a step that ends at the skill's two live probes.
- **`gates/check-plan-sync.test.sh` (new)** — 8 cases, both directions. The kit shipped this
  gate with no test while CHANGELOG called it "two-direction-tested"; GATES §6 calls an
  untested gate decoration. Writing it immediately paid: the first fixture put the progress bar
  mid-line, where the gate's `^(M\d+)` cannot see it, so all three RED cases were passing
  **for the wrong reason** — the drift comparison they exist to test never ran.
- **The gate no longer passes vacuously on a wiring error.** A missing or mistyped docs dir
  exited 0, indistinguishable from a clean run, and GATES §1 shows the gate last in an `&&`
  chain that reads exit status only. It now exits 1 and says so; "dir exists, no formatted
  plan" stays green. Its docstring gained the `BLIND TO` block GATES §4 requires of every gate.
- **The `~65%` figure is gone.** Upstream withdrew it as a measured aggregate; the kit repeated
  it *and* added a corroboration of its own that was never measured. GATES §2 — claims are not
  evidence — has to bind the kit's own headline number first.
- **Lineage now credits gstack** (both READMEs), the source of the `careful` matcher and its
  two-tier design, previously missing while the guard it produced is the kit's headline artifact.
- Absorbed from the upstream backlog: caveman gains negation-safety and never-add-words;
  task-orchestra gains no-nested-dispatch and every-owned-file-appears-in-the-diff. HARNESS §4
  and the skills README no longer describe the guard as confirm-only.
- **Two audit findings were themselves wrong and were NOT applied**: README.vi.md does carry the
  graph-not-a-pile rule (README.vi.md:100), and no file assigns the tasks step a number 6 —
  neither README nor HARNESS mentions step numbers at all. The real defect there was a heading
  citing a positional number the SPEC-FLOW table does not carry; it now names the command.

## 2026-09-10 — v1.3.0-dev (the shipped guard was inert; the lesson is bigger than the fix)

The daily routine's second leg — an audit of all 11 upstream repos this kit was distilled from
(1,869 commits since we adapted them, 82 findings) — turned up a defect in **this kit's own
reference guardrail**. It is fixed here, and the two rules it teaches are now in the gate
doctrine.

- **`careful` hook rewritten** (`harness/skills/careful/hooks/`). It printed its decision as a
  top-level `permissionDecision`, which Claude Code drops — so the shipped guard blocked
  nothing, on this kit and on the factory it came from, for 2.5 months, while its own "7/7
  dangerous commands asked" check stayed green the entire time. Upstream gstack shipped and
  measured the identical bug (CHANGELOG `1.64.0.0`: *"deny meant allow"*). Also fixed, each
  reproduced before the change: the detector's lowercase-only `r` class let `rm -Rf /` past;
  the unanchored allowlist let `rm -rf / && rm -rf node_modules`, a `#`-commented twin, and a
  `$(…)` substitution ride the safe list; `bin`/`tmp` entries written as `*/bin`/`*/tmp`
  swallowed `rm -rf /usr/bin` and `rm -rf /tmp`; and `git push origin +main`,
  `git worktree remove --force`, `${IFS}` and `base64 -d | sh` matched nothing at all.
- **New `deny` tier**, covering exactly two shapes (recursive delete of `/` `~` `$HOME`;
  force-push to a protected branch), simple commands only, with a never-commit escape hatch.
  This **amends** the kit's own "warn, never hard-block" rule, and the amendment is recorded
  in the skill rather than quietly applied — see the next bullet for why it had to change.
- **GATES §6 gains two rules**, both paid for by the above: *test the CONSUMER, not just the
  emitter* (both directions of a table prove the bytes, not the enforcement), and *a gate whose
  verdict is auto-answered is not a gate* — the factory host ran `defaultMode:
  bypassPermissions` for every session, so its `ask` tier had never once stopped anything.
- **Then an adversarial audit broke the fixed version too** — six confirmed escapes from the
  new `deny` tier, worst of which (`sudo rm -rf /`) returned a silent `allow`: argv[0] read
  off token 0 so any wrapper hid the command; `; true` appended to anything downgraded the
  verdict; remote-branch **deletion** needs no `--force` and was unguarded; `git -C`'s operand
  posed as the subcommand; the root-target test was `all()` so adding a target softened it;
  and the root set was bare literals, missing `~/*` and `$HOME/*`. Plus exponential backtracking
  in the allowlist (17s against a 10s timeout) and a redirect that let one allowed command
  erase the guard. All fixed; table 63 → 97 cases with every escape family pinned.
- **GATES §6 gains a third rule** from that second round: *a green table proves its rows,
  never its coverage* — and two of those rows had encoded the vulnerability as expected
  behavior, so the correct fix first read as a regression.
- **Third tier: the guard can no longer be switched off.** The hook was wired only to the
  shell tool, so the matcher file — and the settings that register it — could be rewritten by
  the file-editing tool, which no gate watched. Now denied there too, with redirects onto the
  same paths raised from ask to deny. Reading a guard stays allowed (the first draft denied
  it; the table caught that). The interpreter-writes-a-file limit is written into the skill
  rather than papered over.
- **Heredoc bodies are stripped before scanning** — a command whose heredoc merely *contains*
  redirect-shaped text is not performing that redirect. Found when the command installing the
  fix was refused by it; the rest of the heredoc's command line is kept, since that is where a
  real redirect lives.
- **`hooks/check-careful.test.sh` (new)**: 116 cases pinning decision **and** envelope **and**
  the pass-through direction, plus two zero-blast-radius live probes documented in the skill —
  one proving the wall stands, one proving the door still opens.

## 2026-09-01 (night) — v1.2.0 (first ROUTINE-PROPOSED upgrade — the loop closed)

The daily research routine ran end-to-end for the first time, proposed three upgrades, and the
maintainer approved all three ("UPGRADE KIT 1 2 3"). What got smarter:

- **HARNESS §5 (new)**: map of the upstream community-extension catalog (categories docs/code/
  process/integration/visibility, effect read-only/read-write, `specify extension info`) onto the
  3-level model, with a 4-rule selection discipline — incl. the no-two-copies-of-one-duty rule.
- **RETROFIT-PLAYBOOK §1c (new)**: re-measure every number a doc states — scale-creep debts grow
  silently between freeze and retro-fit (observed twice, ~30% growth); file grown debts in the
  same wave with both numbers + a block-new-instances gate where cheap.
- **DAILY-SYNC**: adopter pinning guidance (pin release tags) + upstream release watch
  (`gh api .../releases/latest`, deliberate CLI bumps, re-run the adoption audit after majors).

## 2026-09-01 (evening) — v1.1.0 (first daily-ship sync)

Factory commits absorbed: `a8448782` (36-finding framework audit), `4d725882` (owed dual-review
paid, HIGH found), `47da95e2` (doc-frozen-mid-delivery retro-fit). What got smarter:

- **Constitution template**: Article IV gains the named *RETRO-FIT mode* (brownfield was implicit
  — a real adoption had to amend its constitution on day one to legalize its own first 9 specs).
- **AI-ONBOARDING §4 (new)**: the post-adoption **self-audit** — four lenses that caught two HIGH
  "always-loaded file still teaches the old process" conflicts on a production adoption.
- **RETROFIT-PLAYBOOK §1b (new)**: two more ways docs lie — status tables frozen mid-delivery
  (diff against git log), and **unpaid mandates**: pay the reviews/tests the doc promised itself;
  a review paid two months late found a HIGH exactly there.
- **SPEC-FLOW**: frontmatter is enforced at specify time (the kit's own source repo shipped 9
  specs without it — the roadmap view couldn't run on the kit's own factory).

## 2026-09-01 — v1.0.0 (initial release)

Distilled from the Nexus factory as of commit `c38c2319` (730+ commits; 3 retro-fit batches
absorbing 3 legacy docs into 8 verified specs; constitution v1.0.0 ratified). Ships: the 3-level model, the spec flow,
the retro-fit playbook, a 7-principle constitution template, the executable-gates doctrine with
a two-direction-tested self-globbing doc-sync gate, the harness anatomy with two measured
config-loading traps, four Level-2 agent roles, portable skills, and a worked example project.
