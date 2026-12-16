#!/usr/bin/env bash
# Test that every version a doc tells an adopter to install is the one this release ships.
# From v1.6.4 to v1.6.8 the README, README.vi, AI-ONBOARDING and PHASE-0 quickstarts still said
# `git -C factory checkout v1.6.3` (PHASE-0: v1.4.2) next to a newer `specify-cli==` line, so a
# copied quickstart installed an older kit whose adopt.py names a different Spec Kit. Five
# releases shipped it with every gate green: plugin.test.sh compared plugin.json with VERSION,
# and nothing compared the docs. v1.6.9 fixed the four it knew of and missed two more in
# sync/DAILY-SYNC.md (v1.4.2), which is why this scans every tracked *.md instead of a list.
#
#   A  `checkout vX.Y.Z`, `--branch vX.Y.Z`          must be VERSION
#   B  `specify-cli==X.Y.Z`                           must be TESTED_SPECKIT in bin/adopt.py
#   C  sentences that state the current pair          each half against its source
#
# Not checked: CHANGELOG.md (history); everything in a `## Verified on` section (each records the
# version it measured); the literals in EXCLUDE below, each with its reason. An example that is
# not a pin uses a placeholder (`v<new tag>`, `<version>`), which no pattern matches.
# Every pattern must match at least MIN times, so a reworded sentence or a broken regex fails
# here instead of leaving the check silently empty.
#
# Run: bash bin/pins.test.sh      Exit 0 = all green.

ROOT="$(cd "$(dirname "$0")/.." && pwd)"
python3 - "$ROOT" <<'PY'
import os, re, subprocess, sys

root = sys.argv[1]
version = open(os.path.join(root, "VERSION")).read().strip()
m = re.search(r'^TESTED_SPECKIT = "([^"]+)"', open(os.path.join(root, "bin/adopt.py")).read(), re.M)
speckit = m.group(1) if m else None

V = r"(\d+\.\d+\.\d+)"
S = r"\s+"  # sentences wrap, so a space in a pattern matches a line break too
# (name, regex, which group is which source, minimum matches across the tree)
PATTERNS = [
    ("A checkout",   r"checkout" + S + "v" + V + r"\b",                       {1: "VERSION"}, 5),
    ("A --branch",   r"--branch" + S + "v" + V + r"\b",                       {1: "VERSION"}, 1),
    ("B install",    r"specify-cli==" + V + r"\b",                            {1: "SPECKIT"}, 6),
    ("C version",    r"Version " + V + r" \(\[VERSION\]",                      {1: "VERSION"}, 1),
    ("C phien ban",  r"Phiên bản " + V + r" \(\[VERSION\]",                    {1: "VERSION"}, 1),
    ("C tested",     r"tested" + S + "with" + S + r"Spec" + S + r"Kit" + S + r"\(specify-cli\)" + S + V,
                                                                               {1: "SPECKIT"}, 1),
    ("C kiem thu",   r"kiểm" + S + "thử" + S + "với" + S + r"Spec" + S + r"Kit" + S + r"\(specify-cli\)" + S + V,
                                                                               {1: "SPECKIT"}, 1),
    ("C kit was",    r"kit" + S + V + S + r"was" + S + r"tested" + S + r"with" + r"(?:" + S + V + r")?",
                                                                               {1: "VERSION", 2: "SPECKIT"}, 2),
    ("C the version", V + r"," + S + r"the" + S + r"version" + S + r"kit",     {1: "SPECKIT"}, 1),
    ("C for kit",    r"specify-cli" + S + V + S + r"for" + S + r"kit" + S + V, {1: "SPECKIT", 2: "VERSION"}, 1),
    ("C tested **",  r"Tested" + S + r"with" + S + r"specify-cli" + S + V + r"\*\*", {1: "SPECKIT"}, 1),
    ("C spec-kit tag", r"github/spec-kit" + S + r"tag" + S + "`v" + V + "`",   {1: "SPECKIT"}, 1),
    ("C notices tag", r"\| tag `v" + V + r"` \(`",                             {1: "SPECKIT"}, 1),
    ("C other than", r"a" + S + r"version" + S + r"other" + S + r"than" + S + V, {1: "SPECKIT"}, 1),
    # Borderline, pinned on purpose: a new Spec Kit may raise its Python floor, so a bump has to
    # re-read this claim rather than carry the old number forward.
    ("C requires",   r"specify-cli" + S + V + S + r"declares" + S + r"`Requires-Python", {1: "SPECKIT"}, 2),
]
# (file, literal text, reason): skipped matches. Keyed on content, not line numbers.
EXCLUDE = [
    ("sync/DAILY-SYNC.md", "specify-cli==1.0.11",
     "what one measured upgrade did, with the CLI it ran on"),
]

src = {"VERSION": version, "SPECKIT": speckit}
fails, used = [], set()
if not version or not speckit:
    fails.append("could not read VERSION (%r) or TESTED_SPECKIT (%r)" % (version, speckit))

ls = subprocess.run(["git", "-C", root, "ls-files", "-z", "*.md"], capture_output=True)
if ls.returncode != 0:
    sys.exit("  FAIL  git ls-files exit %d: %s" % (ls.returncode, ls.stderr.decode().strip()))
files = [f for f in ls.stdout.decode().split("\0") if f and f != "CHANGELOG.md"]

counts = {name: 0 for name, *_ in PATTERNS}
for f in files:
    text = open(os.path.join(root, f), encoding="utf-8").read()
    # Cut every `## Verified on` section: from its heading to the next `## ` heading.
    text = re.sub(r"(?ms)^## Verified on.*?(?=^## (?!Verified on)|\Z)",
                  lambda mm: "\n" * mm.group(0).count("\n"), text)
    for name, rx, groups, _ in PATTERNS:
        for mm in re.finditer(rx, text):
            hit = re.sub(r"\s+", " ", mm.group(0))
            ex = [e for e in EXCLUDE if e[0] == f and e[1] in hit]
            if ex:
                used.add(ex[0][:2])
                continue
            counts[name] += 1
            line = text.count("\n", 0, mm.start()) + 1
            for g, which in groups.items():
                got = mm.group(g)
                if got is not None and got != src[which]:
                    fails.append("%s:%d [%s] %r says %s, %s is %s" % (f, line, name, hit, got, which, src[which]))

for name, _, _, need in PATTERNS:
    if counts[name] < need:
        fails.append("pattern [%s] matched %d time(s), want >= %d: reworded or broken?" % (name, counts[name], need))
for e in EXCLUDE:
    if e[:2] not in used:
        fails.append("exclusion %s %r matches nothing: drop it" % e[:2])

for x in fails:
    print("  FAIL  " + x)
print("\nchecked %d pins in %d files (kit %s, Spec Kit %s); failed %d"
      % (sum(counts.values()), len(files), version, speckit, len(fails)))
sys.exit(1 if fails else 0)
PY
