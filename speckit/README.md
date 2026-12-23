<!-- WHO READS ME: a kit maintainer editing the Spec Kit overrides or moving the tested Spec Kit
     version; an adopter who wonders why their specs start with frontmatter and their task lists
     always carry tests. I POINT TO: overrides/ (the files) · ../bin/adopt.py (installs them) ·
     ../model/SPEC-FLOW.md (what the frontmatter means to the flow) ·
     ../constitution/constitution-template.md (the third override) ·
     ../gates/check-plan-sync.sh and ../gates/check-spec-approval.sh (the gates that read the
     result) · ../THIRD_PARTY_NOTICES.md (upstream licence). -->

# Spec Kit template overrides

**Tested with specify-cli 1.5.1** (github/spec-kit tag `v1.5.1`, on PyPI). Every claim below was
checked against 1.0.12 on 2026-09-29, and the scripted ones again against 1.1.0 on 2026-10-07,
1.2.1 on 2026-10-17 ([Verified on 2026-10-17](#verified-on-2026-10-17-specify-cli-121)), 1.2.5
on 2026-10-29 ([Verified on 2026-10-29](#verified-on-2026-10-29-specify-cli-125)), 1.3.2 on
2026-11-09 ([Verified on 2026-11-09](#verified-on-2026-11-09-specify-cli-132)), 1.4.0 on 2026-11-16
([Verified on 2026-11-16](#verified-on-2026-11-16-specify-cli-140)), 1.4.3 on 2026-11-23
([Verified on 2026-11-23](#verified-on-2026-11-23-specify-cli-143)), 1.4.5 on 2026-12-01
([Verified on 2026-12-01](#verified-on-2026-12-01-specify-cli-145)), 1.4.8 on 2026-12-07
([Verified on 2026-12-07](#verified-on-2026-12-07-specify-cli-148)), 1.5.0 on 2026-12-13
([Verified on 2026-12-13](#verified-on-2026-12-13-specify-cli-150)) and 1.5.1 on 2026-12-23
([Verified on 2026-12-23](#verified-on-2026-12-23-specify-cli-151)); the two live
`claude -p` runs were not repeated. For another version, check them again
([Keeping them current](#keeping-them-current)).

## Why the kit overrides Spec Kit's templates

Spec Kit 1.0.12 through 1.5.1 find each template through a stack, highest first
(`.specify/scripts/bash/common.sh`, `resolve_template`):

1. `.specify/templates/overrides/<name>.md` — the project's overrides
2. `.specify/presets/<preset-id>/templates/` — installed presets, by priority
3. `.specify/extensions/<ext-id>/templates/` — extensions
4. `.specify/templates/<name>.md` — the core templates `specify init` writes

An override replaces the core template whole; nothing is merged. Until kit 1.4.0 the kit
installed no override, so Spec Kit's defaults decided three things the kit's rules depend on
(audit finding F6, 2026-09):

- **No frontmatter.** Spec Kit's spec template has none, only a body line `**Status**: Draft`
  that no command reads again. Specs generated with it carried no `feature` / `status` /
  `epic`, the roadmap view printed nothing, and an AI that added the keys by hand left the
  spec with two status fields.
- **Tests optional.** The tasks template says "Tests are OPTIONAL - only include them if
  explicitly requested in the feature specification", and the `/speckit-tasks` command says
  the same. The kit's constitution requires tests first (Article VI).
- **The wrong constitution skeleton.** `/speckit-constitution` uses the resolved template "as
  the required structure" — Spec Kit's five principles and two unnamed sections, not the
  kit's seven articles.

Spec Kit also has presets. The kit uses the overrides layer instead because installing it is
a plain file copy, which `adopt.py` already does, and it sits above every preset. A preset was
not tried. Since 1.4.3 a preset can also replace one section of a template (the
`replace-section` strategy, `.specify/scripts/bash/markdown_sections.py`, #5462), which an
override cannot: an override still replaces the whole file. Since 1.4.5, `specify preset resolve`
prints `Project override hides preset layers: <preset> (<strategy>).` on stderr when an
override sits above an installed preset (#5560); with no preset installed, as here, it prints
nothing more than before.

## What each override changes

| Installed as | Kit source | Changes from Spec Kit 1.0.12 (the same text in 1.1.0, 1.2.1, 1.2.5, 1.3.2, 1.4.0, 1.4.3, 1.4.5, 1.4.8, 1.5.0 and 1.5.1) | Why |
|---|---|---|---|
| `.specify/templates/overrides/spec-template.md` | [`overrides/spec-template.md`](overrides/spec-template.md) | Frontmatter at line 1: `feature`, `status: draft`, `epic`, `owner`, `approved_by`, `approved_on`, as placeholders. The body line `**Status**: Draft` is removed. One `**Tests**: required …` line under "User Scenarios & Testing". Everything else is upstream text. | The gates read the frontmatter ([SPEC-FLOW](../model/SPEC-FLOW.md)); one status field, not two; `/speckit-tasks` writes test tasks when "explicitly requested in the feature specification", and that line is the request. |
| `.specify/templates/overrides/tasks-template.md` | [`overrides/tasks-template.md`](overrides/tasks-template.md) | Tests REQUIRED instead of optional: the "Tests" line, the three "Tests for User Story N" headings, the unit-test task in the last phase, the ordering rule and the parallel example. `(test-exempt: <reason>)` for a task with no testable behaviour. The last phase's "Run quickstart.md validation" becomes the acceptance run by someone other than the builder, recorded in `acceptance.md`. Notes add tick-in-the-landing-commit and `(deferred → <where>)`. | Constitution Article VI (tests first, independent acceptance); the gates' task format ([`check-plan-sync.sh`](../gates/check-plan-sync.sh)). |
| `.specify/templates/overrides/constitution-template.md` | [`../constitution/constitution-template.md`](../constitution/constitution-template.md) | The kit's template replaces Spec Kit's scaffold. | `/speckit-constitution` amends against the kit's seven articles. |

Both templates in [`overrides/`](overrides/) open, after their frontmatter, with a comment that
names what changed and carries the upstream attribution; the comment asks the generator to
delete it from the generated file.
To see the kit's changes in an adopted project, diff the core template against the override:
`diff .specify/templates/spec-template.md .specify/templates/overrides/spec-template.md`.

**Not overridden.** `plan-template.md`: its Constitution Check is "[Gates determined based on
constitution file]", so with the kit's constitution installed `/speckit-plan` already checks
the kit's articles — in the live run below it checked the fixed articles and reported the
unratified slots as blocking. `checklist-template.md`: requirement-quality checklists are
outside what the kit enforces.

## What an override cannot change

- **The command prompts.** The `/speckit-*` skills that `specify init` writes to
  `.claude/skills/` are not templates. `/speckit-tasks` still says "Tests are OPTIONAL: Only
  generate test tasks if explicitly requested in the feature specification or if user
  requests TDD approach." Three things make that request on the kit's behalf: the spec's
  `**Tests**:` line, the tasks override, and Article VI in the constitution the command loads.
  If a task list comes back without tests anyway, re-run `/speckit-tasks` with "tests first
  for every behaviour change" as its argument
  ([plan-and-tdd](../harness/skills/plan-and-tdd/SKILL.md)).
- **Integrations other than Claude.** An override is read as-is. Spec Kit's packaged tasks
  template writes the command as `__SPECKIT_COMMAND_TASKS__`, which `specify init` renders for
  the chosen integration; the override spells it `/speckit-tasks`, Claude Code's form. The
  name appears only in two HTML comments of the template, and the live run below carried
  neither into `tasks.md`.
- **Other files the commands write.** `/speckit-specify` also writes
  `checklists/requirements.md` with `- [ ]` items. The gates read `tasks.md` only.

## How adopt.py installs them

`python3 factory/bin/adopt.py` copies every `speckit/overrides/*.md` to
`.specify/templates/overrides/`, and `constitution/constitution-template.md` both to
`.specify/templates/overrides/constitution-template.md` and to
`.specify/memory/constitution.md` — the latter only when it is absent or still Spec Kit's
unfilled scaffold. Both copies are the same text, with links written for `.specify/memory/`:
`/speckit-constitution` drafts the constitution "using the resolved template as the required
structure", links and all, so the override's links must resolve where they land. Written for the
override's own depth, one run left 18 dead links in the constitution (review 2026-09-29).
`bin/check-links.py` and `adopt.py --check` therefore check that one override from
`.specify/memory/`. The manifest records the overrides as kit-owned. Checked in a scratch
project: `--upgrade` replaced an override nobody had edited and wrote
`spec-template.md.factory-new` beside one that had been edited; `--check` failed (exit 1) on a
deleted override and warned on an edited one. Run adopt.py before
`specify init --here --force`: in the check below, init left all three overrides
byte-identical.

## Verified on 2026-09-29 (specify-cli 1.0.12)

In a scratch git repository: `adopt.py --profile cli` from this kit, then
`specify init --here --force --integration claude` (specify-cli 1.0.12, installed with
`uv tool install specify-cli --from git+https://github.com/github/spec-kit.git@v1.1.0`).

| Check | Result |
|---|---|
| The three files in `.specify/templates/overrides/` after init | present, byte-identical to the kit's |
| `bash .specify/scripts/bash/resolve-template.sh spec-template` (and `tasks-template`) | exit 0; output byte-identical to the override |
| `resolve-template.sh plan-template` | Spec Kit's core template, as intended |
| `specify preset resolve spec-template` | `(top layer from: project override)`; the same for `tasks-template`; `(top layer from: core)` for `plan-template` |
| `create-new-feature.sh --json --short-name monthly-report "…"` | exit 0; `specs/001-monthly-report/spec.md` starts with the override's frontmatter |
| `setup-plan.sh --json`, `check-prerequisites.sh --json` (and `--paths-only`), `setup-tasks.sh --json` | exit 0 each; `setup-tasks.sh` returns the override as `TASKS_TEMPLATE` |
| The frontmatter as copied, through PyYAML `safe_load` | parses; `approved_by` and `approved_on` are null |
| `./gates/check-plan-sync.sh` on the unfilled copy | exit 1: `feature:` and `epic:` are placeholders, `feature:` differs from the directory |
| … after filling `feature`, `epic`, `owner` | exit 0; `check-spec-approval.sh` and `check-spec-numbers.sh` exit 0 |

**Live runs** — Claude Code 2.1.284, headless (`claude -p`), one run of each command in a
fresh project with the overrides installed:

- `/speckit-specify` wrote the frontmatter at line 1 with `feature:` equal to the directory
  name and `status: draft`, no body `**Status**` line, kept the `**Tests**:` line, and deleted
  the template comment. `./gates/check-plan-sync.sh`: green.
- `/speckit-plan`, with the spec marked approved and the constitution still the unfilled
  template, ran its Constitution Check against the kit's fixed articles and reported the
  unratified slots as a blocking finding for the owner.
- `/speckit-tasks` then wrote 33 tasks in the `- [ ] T001` format. Each of the three story
  phases opened with "Tests for User Story N (REQUIRED - write them first, watch them fail)"
  ahead of its implementation tasks; setup tasks carried `(test-exempt: <reason>)`; the last
  phase held the acceptance run recorded in `acceptance.md`. It dropped the template's
  `description:` frontmatter and its comment.

One run of each is evidence that the text works, not a guarantee: a model can still drift,
which is why the gates check the frontmatter and the acceptance record on every commit.

## Verified on 2026-10-07 (specify-cli 1.1.0)

specify-cli 1.1.0 is **not on PyPI** (when this was checked the newest there was 1.0.13; 1.1.1
reached PyPI on 2026-10-06 at 18:54 UTC, 42 minutes after kit 1.4.1 was released, and PyPI never
got 1.1.0, so `==1.1.0` still fails today), so the install line is
`uv tool install specify-cli --from git+https://github.com/github/spec-kit.git@v1.1.0`, the
form its release notes give; `uv tool install specify-cli==1.1.0` fails with "no solution
found". Scratch git repositories, 1.0.12 and 1.1.0 side by side, each installed in isolation
under its own `UV_TOOL_DIR`:

| Check | Result |
|---|---|
| `specify init --here --force --integration claude`, 1.0.12 vs 1.1.0 | the core `spec-template`, `tasks-template`, `plan-template` and every `.claude/skills/speckit-*` are byte-identical; only `common.sh` and `create-new-feature.sh` under `.specify/scripts/bash/` differ (plus version stamps in the JSON manifests) |
| `adopt.py`, then `specify init --here --force --non-interactive --integration claude`, then `adopt.py --check` — from an idea, without a terminal | exit 0, 0, 0; "39 file(s) match the manifest" |
| the same under a pseudo-terminal | exit 0, 0, 0; without `--non-interactive` `specify init` still waits for an answer |
| brownfield: an existing `.claude/rules/mine.md`, `CLAUDE.md` and `settings.json` with a permission, then `adopt.py --register-guard` and init | exit 0, 0, 0; the three files and the permission survive; the guard hook is added |
| `resolve-template.sh spec-template` and `tasks-template`; `specify preset resolve spec-template` | byte-identical to the overrides; `(top layer from: project override)` |
| `create-new-feature.sh --json --short-name monthly-report "…"`, `setup-plan.sh`, `check-prerequisites.sh --paths-only`, `setup-tasks.sh` | exit 0 each; `TASKS_TEMPLATE` is the override |
| `create-new-feature.sh --json "Quản lý khách hàng tiềm năng"` under `LC_ALL=en_US.UTF-8` | 1.0.12 wrote `specs/002-qu-n-l` (every accented letter dropped); 1.1.0 wrote `specs/002-quản-lý-khách` |
| `check-plan-sync.sh`, `check-spec-approval.sh`, `check-spec-numbers.sh`, `check-specs.py` on that Unicode-named spec (frontmatter `feature:` set to the directory name) | all green, 2 specs |

One consequence to know: with 1.1.0 a feature directory, a branch and the `feature:` line can
hold non-ASCII letters. The gates handled it, but a CI image without a UTF-8 locale makes
`create-new-feature.sh` stop with "A UTF-8 locale is required to create a Unicode feature
name" rather than guess (an ASCII `--short-name` avoids it), and anything of yours that assumes `[a-z0-9-]` branch names will
need to allow it.

## Verified on 2026-10-17 (specify-cli 1.2.1)

specify-cli 1.2.1 is on PyPI (1.1.1 through 1.2.1 all are), so the install line is
`uv tool install specify-cli==1.2.1`. Upstream diff `v1.1.0...v1.2.1` touches neither
`templates/spec-template.md` nor `templates/tasks-template.md`, nor the LICENSE, so the overrides
carry over unchanged. Scratch git repositories, 1.1.0 and 1.2.1 side by side, each installed in
isolation under its own `UV_TOOL_DIR`:

| Check | Result |
|---|---|
| `specify init --here --force --non-interactive --integration claude`, 1.1.0 vs 1.2.1 | the core `spec-template`, `tasks-template`, `plan-template`, `constitution-template`, `checklist-template` and every `.claude/skills/speckit-*` but one are byte-identical; `speckit-taskstoissues` now opens with a deprecation notice; `setup-plan.sh` and `check-prerequisites.sh` differ (below); `.specify/.gitignore` adds two lines for integration packages; version stamps in the JSON manifests |
| `adopt.py --profile cli`, then init, then `adopt.py --check` | exit 0, 0, 0; init changed no file `adopt.py` had written; "37 file(s) match the manifest" |
| `resolve-template.sh spec-template`, `tasks-template`, `constitution-template`; `specify preset resolve` | byte-identical to the overrides; `(top layer from: project override)`; `plan-template` from core |
| `create-new-feature.sh --json --short-name monthly-report "…"`, `setup-plan.sh --json`, `check-prerequisites.sh --json` (and `--paths-only`), `setup-tasks.sh --json` | exit 0 each; the spec starts with the override's frontmatter; `TASKS_TEMPLATE` is the override |
| `create-new-feature.sh --json "Quản lý khách hàng tiềm năng"` under `LC_ALL=en_US.UTF-8` | `specs/002-quản-lý-khách`, as in 1.1.0 |
| The frontmatter as copied, through PyYAML `safe_load` | parses; `approved_by` and `approved_on` are null |
| `check-plan-sync.sh` on the unfilled copies | exit 1: `feature:` and `epic:` are placeholders |
| … after filling `feature`, `epic`, `owner` in both specs | `check-plan-sync.sh`, `check-spec-approval.sh`, `check-spec-numbers.sh` exit 0, 2 specs |

Two behaviour changes, neither breaking for the kit:

- **An empty plan is now an error.** 1.1.0's `setup-plan.sh` warned and left an empty `plan.md`
  when no plan template resolved; 1.2.1 exits 1 and writes nothing. `check-prerequisites.sh` now
  exits 1 on an empty `plan.md` ("plan.md is empty in …"), checked here. The kit overrides no plan
  template, so the core one always resolves.
- **`/speckit-taskstoissues` is deprecated** in favour of the bundled `github` extension
  (`specify extension add github`, then `/speckit-github-taskstoissues`); in 1.2.x the old
  command still works and prints the notice first. **1.3.0 removed it** (below).

## Verified on 2026-10-29 (specify-cli 1.2.5)

Upstream diff `v1.2.1...v1.2.5` (266 files, four releases) touches no file under `templates/`
or `scripts/bash/`, nor the LICENSE: the blobs of `templates/spec-template.md`,
`templates/tasks-template.md` and `LICENSE` are the same at both tags. The changes are in the
PowerShell and Python script variants, the CLI and the docs. Scratch git repositories, 1.2.1
and 1.2.5 side by side, each installed in isolation under its own `UV_TOOL_DIR`, kit 1.5.2
adopted with `--profile cli`:

| Check | Result |
|---|---|
| `specify init --here --force --non-interactive --integration claude`, 1.2.1 vs 1.2.5 | `.claude/` byte-identical; in `.specify/` only five JSON files differ (`init-options.json`, `integration.json`, the two integration manifests, `workflow-registry.json`), each in a version stamp or an `installed_at` time |
| `adopt.py --profile cli`, then init, then `adopt.py --check` | exit 0, 0, 0; init changed no file `adopt.py` had written; "37 file(s) match the manifest" |
| `resolve-template.sh spec-template`, `tasks-template`, `constitution-template`; `specify preset resolve` | byte-identical to the overrides; `(top layer from: project override)`; `plan-template` from core |
| `create-new-feature.sh --json --short-name monthly-report "…"`, `setup-plan.sh --json`, `check-prerequisites.sh --json` (and `--paths-only`), `setup-tasks.sh --json` | exit 0 each; the spec starts with the override's frontmatter; `TASKS_TEMPLATE` is the override |
| `create-new-feature.sh --json "Quản lý khách hàng tiềm năng"` under `LC_ALL=en_US.UTF-8` | `specs/002-quản-lý-khách`, as in 1.2.1 |
| The frontmatter as copied, through PyYAML `safe_load` | parses; `approved_by` and `approved_on` are null |
| `check-plan-sync.sh` on the unfilled copies | exit 1: `feature:` and `epic:` are placeholders |
| … after filling `feature`, `epic`, `owner` in both specs | `check-plan-sync.sh`, `check-spec-approval.sh`, `check-spec-numbers.sh` exit 0, 2 specs |
| `specify init --here --force` again over those specs, then a third feature | the next spec is `003-third`; `check-spec-numbers.sh` "3 sequential"; `adopt.py --check` still 37 files; both overrides still resolve |

No behaviour change the kit depends on. The live `claude -p` runs were not repeated.

## Verified on 2026-12-23 (specify-cli 1.5.1)

Upstream diff `v1.5.0...v1.5.1` (71 files, 21 commits, released 2026-12-15) touches one file
under `templates/`: `plan-template.md`, which the kit does not override. The blobs of
`templates/spec-template.md`, `tasks-template.md`, `constitution-template.md` and the LICENSE are
the same at both tags, and `pyproject.toml` still declares `requires-python = ">=3.11"`. What
changed on the kit's path: the plan template's header now links the spec as
`**Spec**: [spec.md](./spec.md)` instead of `[link]`, and its `**Input**` line is gone (#5806);
three `print` calls in `common.sh` now write LF bytes, for Python on Windows (#5812). Scratch git
repositories, 1.5.0 and 1.5.1 side by side, each installed under its own `UV_TOOL_DIR`, this kit
(1.6.11 content) copied in as `factory/`:

| Check | Result |
|---|---|
| `specify init --here --force --non-interactive --integration claude --ignore-agent-tools` in an empty repository, 1.5.0 vs 1.5.1 | 30 files each. `diff -rq`: the 9 `speckit-*` skills differ only in their `version:` line; outside `.claude/`, the same five JSON files plus `common.sh` and `plan-template.md` |
| `adopt.py --profile cli`, then init, then `adopt.py --check`, without a terminal | exit 0, 0, 0 on both; "39 file(s) match the manifest" |
| the same three commands under a pseudo-terminal (`script -q /dev/null`) | exit 0 on both |
| init with `--force` after `adopt.py`, every file `adopt.py` wrote hashed before and after | none changed, on both |
| brownfield: an existing `.claude/rules/mine.md`, `CLAUDE.md` and `settings.json` with a permission, then `adopt.py --register-guard`, init and `--check` | exit 0, 0, 0 on both; "41 file(s) match the manifest"; the three files and the permission survive; the guard hook is added |
| `resolve-template.sh --json spec-template` and `tasks-template` (`TEMPLATE_CONTENT`) compared in Python with the installed overrides; `specify preset resolve spec-template` | equal on both versions; `top layer from: project override` |
| `create-new-feature.sh --json --short-name monthly-report "Monthly report"` | `001-monthly-report`; `diff` against the override shows one line: `**Created**: [DATE]` → today's date |
| `setup-plan.sh --json` on that feature | 1.5.0 writes `**Spec**: [link]` and an `**Input**` line into `plan.md`; 1.5.1 writes `**Spec**: [spec.md](./spec.md)` and no `**Input**` line |
| `create-new-feature.sh --json "Quản lý khách hàng tiềm năng"` under `LC_ALL=en_US.UTF-8` | `002-quản-lý-khách` on both |
| The upgrade in [DAILY-SYNC](../sync/DAILY-SYNC.md#upgrade-spec-kit), on the 1.5.0 project above (committed first): 1.5.1's `specify integration upgrade claude --force`, then `adopt.py --check` | exit 0, 0; `init-options.json` says `1.5.1`; `git status` shows 15 changed files, all Spec Kit's own (the 9 skills, four JSON files, `common.sh`, `plan-template.md`), none of the kit's |

**One change an adopter will see.** A new `plan.md` links its spec and has no `**Input**` line.
The kit's gates do not read either line. The worked examples' plans were written under older
versions and still carry an `**Input**` line; it is extra, not wrong, so they are unchanged.
PowerShell 5.1 stays deprecated upstream; the kit runs only the `sh` scripts. The live
`claude -p` runs were not repeated.

## Verified on 2026-12-13 (specify-cli 1.5.0)

Upstream diff `v1.4.8...v1.5.0` (41 files, 41 commits, releases 1.4.9 on 2026-12-08 and 1.5.0 on
2026-12-09) touches nothing under `templates/` that the kit overrides: the blobs of
`templates/spec-template.md`, `tasks-template.md`, `constitution-template.md` and the LICENSE are
the same at both tags. What changed on the kit's path: `common.sh` `json_escape` skips its
byte loop when a value has no control byte (#5430; a template always has newlines, so the
`TEMPLATE_CONTENT` the kit compares still goes through the loop), `setup-plan.sh` aborts when the
staged plan template cannot be read (#5710; the kit does not override the plan template),
`markdown_sections.py` reads front matter after a UTF-8 BOM and with trailing whitespace after
`---` (#5779; nothing in the kit calls it), and `templates/commands/checklist.md` now passes
`--require-spec` (#5785). PowerShell 5.1 is deprecated (#5788); the kit installs the `sh` scripts
and does not run Spec Kit's PowerShell variants. Scratch git repositories, 1.4.8 and 1.5.0 side
by side, each installed under its own `UV_TOOL_DIR`, this kit (1.6.8 content) copied in as
`factory/` and adopted with `--profile cli`:

| Check | Result |
|---|---|
| `specify init --here --force --non-interactive --integration claude --ignore-agent-tools` in an empty repository, 1.4.8 vs 1.5.0 | 30 files each. `diff -rq`: 8 `speckit-*` skills differ only in `version: "1.4.8"` → `"1.5.0"`; `speckit-checklist` also in two lines (below); outside `.claude/`, the same five JSON files plus `common.sh`, `setup-plan.sh` and `markdown_sections.py` |
| `adopt.py --profile cli`, then init, then `adopt.py --check` | exit 0, 0, 0 on both; "39 file(s) match the manifest" |
| `resolve-template.sh spec-template`, `tasks-template`, `constitution-template` (`--json`, `TEMPLATE_CONTENT`) compared in Python with the installed overrides; `specify preset resolve spec-template` | equal, byte for byte, on both versions; `(top layer from: project override)` |
| `create-new-feature.sh --json --short-name monthly-report "Monthly report"` | `001-monthly-report`; `grep -c '\[DATE\]'` gives 0 on both, and `diff` against the override shows one line, 28: `**Created**: [DATE]` → `**Created**: 2026-12-13` |
| `create-new-feature.sh --json "Quản lý khách hàng tiềm năng"` under `LC_ALL=en_US.UTF-8` | `002-quản-lý-khách` on both |
| The frontmatter, through PyYAML `safe_load` | parses; `approved_by` and `approved_on` are null |
| `check-plan-sync.sh` on the unfilled copies | exit 1: placeholders reported |
| … after filling `feature`, `epic`, `owner` in every spec | `check-plan-sync.sh`, `check-spec-approval.sh`, `check-spec-numbers.sh` exit 0 |
| `specify init --here --force` again over those specs, then another feature | the next number follows on (`003-third`); `check-spec-numbers.sh` "3 sequential"; `adopt.py --check` still 39 files |
| `specify extension add github` on 1.5.0 | exit 0; installs `.claude/skills/speckit-github-taskstoissues`; `adopt.py --check` exit 0 |
| The `check-prerequisites.sh` call that each version's `speckit-checklist` skill makes, with `.specify/feature.json` pointing at a spec directory | spec and plan: exit 0 on both. Spec, no plan: exit 1 on both, `plan.md not found`. Plan, no spec: exit 0 on 1.4.8, **exit 1 on 1.5.0**, `spec.md not found` |

**One change an adopter will see.** `/speckit-checklist` stops with an error, as before, when
`plan.md` is missing, and since 1.5.0 also when `spec.md` is; its prompt now reads `plan.md`
unconditionally. In the kit's flow a checklist runs after the plan, which needs an approved spec
first, so nothing in the kit changes; [SPEC-FLOW](../model/SPEC-FLOW.md) now says so, and the
"Regulated" column of [PHASE-0](../model/PHASE-0.md) §10, which listed it under Spec, says it runs
once `plan.md` exists. The live `claude -p` runs were not repeated.

## Verified on 2026-12-07 (specify-cli 1.4.8)

Upstream diff `v1.4.5...v1.4.8` (151 files, 62 commits, releases 1.4.6 to 1.4.8) touches nothing
under `templates/`: the blobs of `templates/spec-template.md`, `tasks-template.md`,
`constitution-template.md` and the LICENSE are the same at both tags. Unlike the last three
bumps it changes three files under `scripts/bash/`: `create-new-feature.sh` and `setup-plan.sh`
now replace a literal `[DATE]` in the new file with today's date (#5608, 1.4.6), and `common.sh`
writes `feature.json` as UTF-8 bytes (#5594). The bundled `markdown_sections.py` now skips HTML
comment blocks, tolerates trailing whitespace after `---` and keeps the next heading on its own
line after `replace-section` (#5683, #5609/#5660, #5586); the kit installs no preset and nothing
in it calls that script. Scratch git repositories, 1.4.5 and 1.4.8 side by side, each installed
under its own `UV_TOOL_DIR`, this kit (1.6.5 content) copied in as `factory/` and adopted with
`--profile cli`:

| Check | Result |
|---|---|
| `specify init --here --force --non-interactive --integration claude --ignore-agent-tools` in an empty repository, 1.4.5 vs 1.4.8 | 30 files each. `diff -rq`: the 9 `speckit-*` skills differ only in `version: "1.4.5"` → `"1.4.8"`; outside `.claude/`, the same five JSON files as before plus `common.sh`, `create-new-feature.sh`, `setup-plan.sh` and `markdown_sections.py` |
| `adopt.py --profile cli`, then init, then `adopt.py --check` | exit 0, 0, 0 on both; "39 file(s) match the manifest" |
| `resolve-template.sh spec-template`, `tasks-template`, `constitution-template` (`--json`, `TEMPLATE_CONTENT`) compared in Python with the installed overrides; `specify preset resolve spec-template` | equal, byte for byte, on both versions; `(top layer from: project override)` |
| `create-new-feature.sh --json --short-name monthly-report "Monthly report"` | `001-monthly-report`; its `spec.md` starts with the override's frontmatter at line 1. **New in 1.4.8:** `grep -c '\[DATE\]'` gives 0 (1 on 1.4.5), and `diff` against the override shows one line, 28: `**Created**: [DATE]` → `**Created**: 2026-12-07` |
| `create-new-feature.sh --json "Quản lý khách hàng tiềm năng"` under `LC_ALL=en_US.UTF-8` | `002-quản-lý-khách`, the same shape as before |
| The frontmatter, through PyYAML `safe_load` | parses; `approved_by` and `approved_on` are null |
| `check-plan-sync.sh` on the unfilled copies | exit 1: placeholders reported |
| … after filling `feature`, `epic`, `owner` in every spec | `check-plan-sync.sh`, `check-spec-approval.sh`, `check-spec-numbers.sh` exit 0 |
| `specify init --here --force` again over those specs, then another feature | the next number follows on (`003-third`); `check-spec-numbers.sh` "3 sequential"; `adopt.py --check` still 39 files |
| `specify extension add github` on 1.4.8 | exit 0; installs `.claude/skills/speckit-github-taskstoissues`; `adopt.py --check` exit 0 |

**One change an adopter will see.** A spec created on 1.4.6 or later carries its creation date on
the `**Created**:` line instead of the `[DATE]` placeholder, with the kit's override in place;
the rest of the file is still the override, byte for byte. No gate reads that line (checked by
`grep` over `gates/`), so nothing in the kit changes. The live `claude -p` runs were not repeated.

## Verified on 2026-12-01 (specify-cli 1.4.5)

Upstream diff `v1.4.3...v1.4.5` (83 files, 41 commits, releases 1.4.4 and 1.4.5) touches nothing
under `templates/` or `scripts/bash/`: the blobs of `templates/spec-template.md`,
`tasks-template.md`, `constitution-template.md` and the LICENSE are the same at both tags. It
changes the Python CLI (`src/specify_cli/`), `scripts/python/` and `extensions/git/` (UTF-8
streams #5569, #5555, #5539; BOM tolerance #5557, #5562; `integration upgrade` exits
non-zero with nothing installed #5526). Scratch git repositories, 1.4.3 and 1.4.5 side by side,
each installed under its own `UV_TOOL_DIR`, this kit (1.6.4 content) copied in as `factory/` and
adopted with `--profile cli`:

| Check | Result |
|---|---|
| `specify init --here --force --non-interactive --integration claude` in an empty repository, 1.4.3 vs 1.4.5 | 30 files each. `diff -rq`: the 9 `speckit-*` skills differ only in `version: "1.4.3"` → `"1.4.5"`; outside `.claude/`, five JSON files (`init-options.json`, `integration.json`, `integrations/claude.manifest.json`, `integrations/speckit.manifest.json`, `workflows/workflow-registry.json`) |
| `adopt.py --profile cli`, then init, then `adopt.py --check` | exit 0, 0, 0 on both; "39 file(s) match the manifest" |
| `resolve-template.sh spec-template`, `tasks-template`, `constitution-template` (`--json`, `TEMPLATE_CONTENT`) compared in Python with the installed overrides; `specify preset resolve spec-template` | equal, byte for byte, on both versions; `(top layer from: project override)` and no further line: 1.4.5's hidden-layer report (#5560) only lists presets, and none is installed |
| `create-new-feature.sh --json --short-name monthly-report "Monthly report"` | `001-monthly-report`; its `spec.md` starts with the override's frontmatter at line 1 |
| `create-new-feature.sh --json "Quản lý khách hàng tiềm năng"` under `LC_ALL=en_US.UTF-8` | `002-quản-lý-khách`, the same shape as before |
| The frontmatter, through PyYAML `safe_load` | parses; `approved_by` and `approved_on` are null |
| `check-plan-sync.sh` on the unfilled copies | exit 1: placeholders reported |
| … after filling `feature`, `epic`, `owner` in every spec | `check-plan-sync.sh`, `check-spec-approval.sh`, `check-spec-numbers.sh` exit 0, 2 specs |
| `specify init --here --force` again over those specs, then another feature | the next number follows on (`003-third`); `check-spec-numbers.sh` "3 sequential"; `adopt.py --check` still 39 files |
| `specify extension add github` on 1.4.5 | exit 0; installs `.claude/skills/speckit-github-taskstoissues`; `adopt.py --check` exit 0 |

No behaviour change the kit depends on. The live `claude -p` runs were not repeated.

**The worked example now cites fields (#5458, from 1.4.3).** The section below says
`examples/todo-api` T001 restated its column constraints. Since kit 1.6.5 it cites
`data-model.md` `tasks.id`, `tasks.workspace_id`, `tasks.title`, `tasks.done`,
`tasks.created_at`, `tasks.updated_at` and the index `tasks_workspace_created` instead, the
names the example's `data-model.md` uses. Checked by `grep`: each cited field and the index
appear in `data-model.md`, and `CHECK (length` no longer appears in `tasks.md`.
`/speckit-analyze` was not run on it.

## Verified on 2026-11-23 (specify-cli 1.4.3)

Upstream diff `v1.4.0...v1.4.3` (196 files, 61 commits, releases 1.4.1 to 1.4.3) touches nothing
under `templates/` that the kit overrides: the blobs of `templates/spec-template.md`,
`tasks-template.md`, `constitution-template.md` and the LICENSE are the same at both tags. It
changes `templates/commands/tasks.md`, `templates/commands/analyze.md` and
`scripts/bash/common.sh`. Scratch git repositories, 1.4.0 and 1.4.3 side by side, each installed
under its own `UV_TOOL_DIR`, this kit (1.6.3 content) copied in as `factory/` and adopted with
`--profile cli`:

| Check | Result |
|---|---|
| `specify init --here --force --non-interactive --integration claude` in an empty repository, 1.4.0 vs 1.4.3 | 29 files vs 30. **`.claude/` differs this time:** each of the 9 `speckit-*` skills gains `version: "1.4.3"` in its metadata (#5456); `speckit-tasks` (11 changed lines) and `speckit-analyze` (25) also change behaviour, below. Outside `.claude/`: `common.sh`, a new `markdown_sections.py`, `workflows/speckit/workflow.yml`, `workflow-registry.json` and four `.specify/*.json` files (version strings, manifest hashes) |
| `adopt.py --profile cli`, then init, then `adopt.py --check` | exit 0, 0, 0 on both; "39 file(s) match the manifest" |
| `resolve-template.sh spec-template`, `tasks-template`, `constitution-template` (`--json`, `TEMPLATE_CONTENT`) compared in Python with the installed overrides; `specify preset resolve spec-template` | equal, byte for byte, on both versions; `(top layer from: project override)` |
| `create-new-feature.sh --json --short-name monthly-report "Monthly report"` | `001-monthly-report`; its `spec.md` starts with the override's frontmatter at line 1 |
| `create-new-feature.sh --json "Quản lý khách hàng tiềm năng"` under `LC_ALL=en_US.UTF-8` | `002-quản-lý-khách`, the same shape as before |
| The frontmatter, through PyYAML `safe_load` | parses; `approved_by` and `approved_on` are null |
| `check-plan-sync.sh` on the unfilled copies | exit 1: placeholders reported |
| … after filling `feature`, `epic`, `owner` in every spec | `check-plan-sync.sh`, `check-spec-approval.sh`, `check-spec-numbers.sh` exit 0, 3 specs |
| `specify init --here --force` again over those specs, then another feature | the next number follows on (`003-third`); `adopt.py --check` still 39 files |
| `specify extension add github` on 1.4.3 | exit 0; installs `.claude/skills/speckit-github-taskstoissues`; `adopt.py --check` exit 0 |

**One behaviour change an adopter will see (#5458).** 1.4.0's `/speckit-tasks` told the model to
"quote the constraint verbatim in the task description" for every constrained field in
`data-model.md`. 1.4.3's tells it to cite `data-model.md` and the exact `Entity.field` instead,
and not to restate unchanged constraints; `/speckit-analyze` now reports a constrained field that
no implementing task cites that way. Nothing in the kit's gates, overrides or rules depends on
constraints being restated in tasks (checked by `grep` and by reading `tasks-template.md`). The
worked example `examples/todo-api` predates this: its task T001 restates the column constraints
and cites no `Entity.field`, so `/speckit-analyze` on 1.4.3 may report it. It was left as
written; the live `claude -p` runs were not repeated, so that report is expected, not observed.

## Verified on 2026-11-16 (specify-cli 1.4.0)

Upstream diff `v1.3.2...v1.4.0` (180 files, 41 commits, releases 1.3.3 and 1.4.0) touches nothing
under `templates/` and one file under `scripts/bash/`: `create-new-feature.sh`, where `echo` becomes
`printf '%s\n'` so a feature description such as `-n` stays text (#5245/#5247). The blobs of
`templates/spec-template.md`, `tasks-template.md`, `constitution-template.md` and the LICENSE are
the same at both tags, so the overrides carry over unchanged. Scratch git repositories, 1.3.2 and
1.4.0 side by side, each installed under its own `UV_TOOL_DIR`, this kit (1.6.2 content, the
version bump only) copied in as `factory/` and adopted with `--profile cli`:

| Check | Result |
|---|---|
| `specify init --here --force --non-interactive --integration claude`, 1.3.2 vs 1.4.0 | `diff -rq .claude` → identical (15 skills each; 1.3.3's per-step reasoning effort for Claude Code changes no default skill). Outside `.claude/`: `create-new-feature.sh` (the one line above) and five JSON files under `.specify/` (version strings, manifest hashes) |
| `adopt.py --profile cli`, then init, then `adopt.py --check` | exit 0, 0, 0 on both; "39 file(s) match the manifest" |
| `resolve-template.sh spec-template`, `tasks-template`, `constitution-template` (`--json`, `TEMPLATE_CONTENT`) compared in Python with the installed overrides; `specify preset resolve spec-template` | equal, byte for byte, on both versions; `(top layer from: project override)` |
| `create-new-feature.sh --json --short-name monthly-report "Monthly report"` | `001-monthly-report`; its `spec.md` starts with the override's frontmatter at line 1 |
| `create-new-feature.sh --json "Quản lý khách hàng tiềm năng"` under `LC_ALL=en_US.UTF-8` | `004-quản-lý-khách`, the same shape as 1.2.5 and 1.3.2 |
| `create-new-feature.sh --json -- "-n"` (the input the upstream fix names) | `002-n` on **both** versions: in this call path the old `echo` did not lose the text, so the fix changes nothing these checks can see |
| The frontmatter, through PyYAML `safe_load` | parses; `approved_by` and `approved_on` are null |
| `check-plan-sync.sh` on the unfilled copies | exit 1: placeholders reported |
| … after filling `feature`, `epic`, `owner` in both specs | `check-plan-sync.sh`, `check-spec-approval.sh`, `check-spec-numbers.sh` exit 0, 2 specs |
| `specify init --here --force` again over those specs, then another feature | the next number follows on (`003-third`); `adopt.py --check` still 39 files |
| `specify extension add github` on 1.4.0 | exit 0; installs `.claude/skills/speckit-github-taskstoissues`; `adopt.py --check` exit 0 |

Nothing breaks for the kit; this release only moves the version it names. The live `claude -p`
runs were not repeated.

## Verified on 2026-11-09 (specify-cli 1.3.2)

Upstream diff `v1.2.5...v1.3.2` (253 files, 81 commits, three releases) touches two files under
`templates/` and none under `scripts/bash/`: `templates/commands/taskstoissues.md` is removed
(1.3.0, #5053, "remove taskstoissues from core") and `templates/commands/specify.md` changes.
`templates/spec-template.md`, `templates/tasks-template.md` and the LICENSE are unchanged, so the
overrides carry over. Scratch git repositories, 1.2.5 and 1.3.2 side by side, each installed in
isolation under its own `UV_TOOL_DIR`, kit 1.6.0 adopted with `--profile cli` (the 1.3.2 run repeated
with this release, 1.6.1, whose `adopt.py` now prints `uv tool install specify-cli==1.3.2`):

| Check | Result |
|---|---|
| `specify init --here --force --non-interactive --integration claude`, 1.2.5 vs 1.3.2 | `.claude/`: `skills/speckit-taskstoissues` is gone (`ls .claude/skills \| grep -c taskstoissues` → 1 on 1.2.5, 0 on 1.3.2) and `skills/speckit-specify/SKILL.md` differs (below); every other skill byte-identical. `.specify/`: the same five JSON files as before differ |
| `adopt.py --profile cli`, then init, then `adopt.py --check` | exit 0, 0, 0; init changed none of the 39 files `adopt.py` had written; "39 file(s) match the manifest" |
| `resolve-template.sh spec-template`, `tasks-template`, `constitution-template` (`--json`, `TEMPLATE_CONTENT`); `specify preset resolve` | byte-identical to the overrides; `(top layer from: project override)` |
| `create-new-feature.sh --json --short-name monthly-report "…"`, `setup-plan.sh --json`, `check-prerequisites.sh --json` (and `--paths-only`), `setup-tasks.sh --json` | exit 0 each; the spec starts with the override's frontmatter at line 1; `TASKS_TEMPLATE` is the override |
| `create-new-feature.sh --json "Quản lý khách hàng tiềm năng"` under `LC_ALL=en_US.UTF-8` | `specs/002-quản-lý-khách`, as in 1.2.5 |
| The frontmatter as copied, through PyYAML `safe_load` | parses; `approved_by` and `approved_on` are null |
| `check-plan-sync.sh` on the unfilled copies | exit 1: `feature:` and `epic:` are placeholders |
| … after filling `feature`, `epic`, `owner` in both specs | `check-plan-sync.sh`, `check-spec-approval.sh`, `check-spec-numbers.sh` exit 0, 2 specs |
| `specify init --here --force` again over those specs, then a third feature | the next spec is `003-third`; `adopt.py --check` still 39 files |
| `specify extension add github` on 1.3.2 | installs `.claude/skills/speckit-github-taskstoissues`; `adopt.py --check` still green |

Two upstream changes, neither breaking for the kit:

- **`/speckit-taskstoissues` is gone from core.** Use the bundled `github` extension:
  `specify extension add github`, then `/speckit-github-taskstoissues`. The kit's flow never
  depended on it ([SPEC-FLOW](../model/SPEC-FLOW.md) lists it as optional).
- **`/speckit-specify` now starts `spec.md` from the resolver's output** (1.2.6, #5187): the
  skill runs `resolve-template.sh spec-template --json` and writes `TEMPLATE_CONTENT`, instead of
  copying a template file, so a preset that composes `spec-template` is honoured. For the kit the
  result is the same: `TEMPLATE_CONTENT` is the override, byte for byte, frontmatter at line 1
  (checked above). The live `claude -p` runs were not repeated.

## Keeping them current

When the tested Spec Kit version moves:

1. Install the new version in isolation
   (`UV_TOOL_DIR=<dir> UV_TOOL_BIN_DIR=<dir>/bin uv tool install specify-cli==<version>`; if PyPI
   does not have it yet, `--from git+https://github.com/github/spec-kit.git@v<version>`)
   and run `specify init --here --force --integration claude` in a scratch directory, once
   with the old version and once with the new.
2. Diff the old core templates against the new ones: those are the upstream changes to carry
   into the overrides.
3. Re-apply the kit's changes listed above to the new upstream text; keep the rest upstream.
4. Run every check in "Verified" again and update the version at the top of this file, in
   `bin/adopt.py` (`TESTED_SPECKIT`) and wherever the kit names the tested version.

## Licence

The two templates here are adapted from [github/spec-kit](https://github.com/github/spec-kit),
MIT License, Copyright GitHub, Inc. The notice travels in
[`../THIRD_PARTY_NOTICES.md`](../THIRD_PARTY_NOTICES.md).
