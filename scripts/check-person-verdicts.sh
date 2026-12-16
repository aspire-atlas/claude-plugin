#!/usr/bin/env bash
# Checks that no agent, reference, page template, or page fixture gives a named person (a creator,
# applicant, roster member, affiliate, or candidate) a score, a rank, a tier, or a call, or flags
# them for a decision about them. The plugin directory refuses that (ASP-7639). What a page may show
# is the evidence against the brand's own saved criteria (met, not met, or no data, with the source),
# the brand's red lines a creator's own posts hit (each a fact with its link), and the decision a
# person recorded. A list is ordered only by a neutral key the person chose (name, follower count,
# date added), never by a computed fit or match score. Content (a post, a draft, an ad cut) may
# still be judged against its brief: that judges the content, not the person.
#
# The rules are glossary.md's list (plugins/aspire/skills/page-standard/glossary.md, section 3),
# the same list the fill script (page-fill.md) refuses in a page's data, so the two never drift.
# Each rule runs first on scripts/fixtures/person-verdicts/: every line of pass.md must pass, and
# every line of each fail-<rule>.md must fail on that rule. Then it runs on the plugins, the agent
# specs (docs/agent-specs) and the page fixtures. A line that must keep a phrase a rule catches (a
# field Atlas returns that the plugin says it never shows, a person's own recorded decision, a line
# that forbids the thing) is listed in ALLOW with the rules it is exempt from and the reason. An
# entry exempts only those rules on that line, and an entry that no longer matches a line fails, so
# the list never outlives what it excuses.
#
#   scripts/check-person-verdicts.sh [path ...]   (paths: scan these files or folders instead of the tree,
#                                                 read from where it runs; a path that does not exist fails)
set -euo pipefail
caller=$PWD
cd "$(dirname "$0")/.."
command -v python3 >/dev/null || { echo "FAIL python3 is needed"; exit 1; }

python3 -I - "$caller" "$@" <<'PY'
import glob, os, re, sys

# The rules live in one list, glossary.md section 3, which the fill script (page-fill.md) reads
# too, so the check and the fill refuse the same words. {who} in a pattern stands for the person
# nouns in "who". Case is ignored.
GLOSSARY = "plugins/aspire/skills/page-standard/glossary.md"
OPEN, CLOSE = "<!-- person-verdict-words -->", "<!-- /person-verdict-words -->"
def load_rules():
    import json
    text = open(GLOSSARY, encoding="utf-8").read()
    m = re.search(r"^%s\n```json\n(.*?)\n```\n%s$" % (re.escape(OPEN), re.escape(CLOSE)), text, re.S | re.M)
    if not m:
        print("FAIL %s has no person-verdict-words block" % GLOSSARY)
        sys.exit(1)
    spec = json.loads(m.group(1))
    who = "(?:%s)" % spec["who"]
    return [(r["rule"], r["what"], re.compile("|".join("(?:%s)" % p.replace("{who}", who) for p in r["patterns"]), re.I))
            for r in spec["rules"]]
RULES = load_rules()
NAMES = {name for name, _, _ in RULES}

# A line that must keep a caught phrase: (file, text on the line, the rules it is exempt from, reason).
# The entry exempts only those rules on that line, and each entry must match a line.
ALLOW = [
    ("scripts/fixtures/page-standard/fail-r11-label-picks.html", "Our Picks: the 5 creators to contact first.",
     ["person-verdict"], "the page check's R11 fixture must refuse this label"),
    ("scripts/fixtures/page-templates/fail-order-neutral.json", "\"order\": \"Fit score",
     ["fit-or-match-score"], "the fill script's order-neutral rule must refuse this order"),
    ("scripts/fixtures/page-templates/fail-person-verdict.json", "\"group\": \"Strong fit\"",
     ["person-verdict"], "the fill script's person-verdict rule must refuse this group"),
    ("scripts/fixtures/page-templates/fail-person-verdict.json", "\"summary\": \"Approve: the best creator in this pool.\"",
     ["person-rank"], "the fill script's person-verdict rule must refuse this summary"),
    ("scripts/fixtures/page-templates/fail-person-verdict.json", "\"label\": \"Match score\"",
     ["fit-or-match-score"], "the fill script's person-verdict rule must refuse this stat"),
    ("scripts/fixtures/page-templates/fail-person-verdict-stat-fit-band.json", "\"label\": \"Fit band\"",
     ["fit-or-match-score"], "the fill script's person-verdict rule must refuse this stat, while a follower band passes"),
    ("scripts/fixtures/page-templates/fail-person-verdict-criterion-score.json", "\"label\": \"Match score of 80 or more\"",
     ["fit-or-match-score"], "the fill script's person-verdict rule must refuse a criterion named for a score"),
    ("scripts/fixtures/page-templates/fail-person-verdict-group-book.json", "\"group\": \"Book now\"",
     ["person-rank"], "the fill script's person-verdict rule must refuse this group"),
    ("scripts/fixtures/page-templates/fail-person-verdict-insight-handle.json", "\"text\": \"@dadbuildsit is the best of the pool\"",
     ["person-rank"], "the fill script's person-verdict rule must refuse this insight"),
    ("scripts/fixtures/page-templates/fail-person-verdict-summary-pick.json", "\"summary\": \"Our pick for the launch; book him first.\"",
     ["person-verdict", "person-rank"], "the fill script's person-verdict rule must refuse this summary"),
    ("scripts/fixtures/page-templates/fail-person-verdict-takeaway.json", "\"takeaway\": \"Two creators clearly outperform the rest; contact them first.\"",
     ["person-rank"], "the fill script's person-verdict rule must refuse this takeaway"),
    ("scripts/fixtures/page-standard/fail-r11-label-the-run.html", "The run found 5 creators who fit.",
     ["person-verdict"], "the page check's R11 fixture keeps its run label; the line also frames a fit"),
    ("plugins/aspire/skills/page-standard/page-fill.md", "Nothing here scores or ranks a creator: each card shows the evidence",
     ["person-verdict", "person-rank"], "the page's own line saying it scores no one"),
    ("plugins/aspire/skills/aspire/references/affiliate.md", "Bad: \"0 affiliates newly qualified for Tier 3. Raise commission 5 points for top performers.\"",
     ["person-rank"], "the Bad example the reference shows so it is never written"),
    ("plugins/aspire/skills/aspire/references/applicant-review.md", "Aspire's vetting field takes (`Approve`, `Maybe`, `Reject`), left blank until the team decides",
     ["person-call"], "the team's own decision: the values Aspire's vetting field takes"),
    ("plugins/aspire/skills/aspire/references/applicant-review.md", "an older record's `cant_vet` status reads as `not_enough_data`",
     ["person-call"], "reads an older record's status as Not enough data"),
    ("plugins/aspire/skills/aspire/references/applicant-review.md", "(older records may also hold `recommendation` and `fitScore`, which are never shown)",
     ["fit-or-match-score"], "older records' fields, named so they are never shown"),
    ("plugins/aspire/skills/aspire/references/applicant-screening.md", "(an older record's `cant_vet` status reads as `not_enough_data`)",
     ["person-call"], "reads an older record's status as Not enough data"),
    ("plugins/aspire/skills/aspire/references/applicant-screening.md", "**Starts with Approve, Maybe, or Reject**",
     ["person-call"], "reads the team's own call from the review Sheet"),
    ("plugins/aspire/skills/aspire/references/applicant-screening.md", "lowercased (`approve`, `maybe`, or `reject`), is the row's **Sheet call**",
     ["person-call"], "reads the team's own call from the review Sheet"),
    ("plugins/aspire/skills/aspire/references/atlas-tools.md", "Nothing in them scores a creator",
     ["person-verdict"], "says nothing scores a creator"),
    ("plugins/aspire/skills/aspire/references/cas-campaign.md", "creators: no flow reads, copies, or writes them, since nothing scores a creator",
     ["person-verdict"], "says the old fields are never read, since nothing scores a creator"),
    ("plugins/aspire/skills/aspire/references/cas-campaign.md", "Yes, Yes, Maybe, No) is named in the question",
     ["person-call"], "the client's own four-value decision control"),
    ("plugins/aspire/skills/aspire/references/cas-campaign-page-brief.md", "(`get_cas_results`, `get_cas_selection`) may return a match score for a",
     ["fit-or-match-score"], "says the score Atlas returns is never shown"),
    ("plugins/aspire/skills/aspire/references/cas-pitch.md", "Atlas may return a match score for a candidate; the pitch never shows it",
     ["fit-or-match-score", "person-verdict"], "says the score Atlas returns is never shown"),
    ("plugins/aspire/skills/aspire/references/creator-csv.md", "The team's Decision (step 3): `Approve`, `Maybe`, `Reject`, or empty",
     ["person-call"], "the team's own decision in Aspire's vetting field"),
    ("plugins/aspire/skills/aspire/references/creator-csv.md", "add `Approve`, `Maybe` and `Reject` as options",
     ["person-call"], "the options of Aspire's vetting field, for the team's decisions"),
    ("plugins/aspire/skills/aspire/references/creator-discovery.md", "An older record's `fitScore`, `fitBreakdown`,",
     ["fit-or-match-score"], "older records' fields, named so they are never shown"),
    ("plugins/aspire/skills/aspire/references/creator-discovery.md", "Atlas's casting tools may return a match score for a creator; discovery",
     ["fit-or-match-score", "person-verdict"], "says the score Atlas returns is never shown"),
    ("plugins/aspire/skills/aspire/references/creator-vetting.md", "is read as evidence only: its `recommendation`, `rule`, `fitScore`",
     ["fit-or-match-score"], "older records' fields, named so they are never shown"),
    ("plugins/aspire/skills/aspire/references/creator-vetting.md", "**The match score is not shown.**",
     ["fit-or-match-score"], "says the score Atlas returns is never shown"),
    ("plugins/aspire/skills/aspire/references/creator-vetting.md", "may return a match score for a creator. Vetting never shows it",
     ["fit-or-match-score", "person-verdict"], "says the score Atlas returns is never shown"),
    ("plugins/aspire/skills/aspire/references/review-export.md", "`Decision` is the team's own decision, `Approve`, `Maybe`, `Reject`",
     ["person-call"], "the team's own decision in Aspire's vetting field"),
    ("plugins/aspire/skills/aspire/references/review-export.md", "`plan` prints `{\"rows\", \"parts\": [{\"part\", \"rows\", \"bytes\"}], \"decisions\": {\"Approve\", \"Maybe\",",
     ["person-call"], "counts the team's decisions per value"),
    ("plugins/aspire/skills/aspire/references/review-export.md", "DECISIONS = {\"Approve\", \"Maybe\", \"Reject\", \"\"}",
     ["person-call"], "the snippet's check of the team's decision values"),
    ("plugins/aspire/skills/aspire/references/review-export.md", "Decision {v!r} is not Approve, Maybe, Reject, or empty",
     ["person-call"], "the snippet's error for a bad team decision value"),
    ("plugins/aspire/skills/aspire/references/roster-manager.md", "Nothing in it labels or ranks the creator",
     ["person-verdict", "person-rank"], "says the review ranks no creator"),
    ("plugins/aspire/skills/aspire/references/roster-manager.md", "- Label, score, or rank a creator, recommend a decision about one",
     ["person-verdict", "person-rank"], "a never-do line: the agent never scores or ranks a creator"),
    ("plugins/aspire/agents/atlas-creator-discovery.md", "Atlas may return a match score for a",
     ["fit-or-match-score"], "says the score Atlas returns is never shown"),
    ("plugins/aspire/agents/atlas-creator-vetting.md", "Atlas may return a match score for a creator; never show it",
     ["fit-or-match-score", "person-verdict"], "says the score Atlas returns is never shown"),
    ("plugins/aspire/agents/atlas-roster-manager.md", "Never label, score, or rank a creator",
     ["person-verdict", "person-rank"], "a never-do line: the agent never scores or ranks a creator"),
]

SCAN = ["plugins", "docs/agent-specs", "scripts/agent-triggers.json", "scripts/fixtures/page-templates",
        "scripts/fixtures/page-length", "scripts/fixtures/page-standard"]
TEXT = (".md", ".json", ".ts", ".tsx", ".html", ".txt", ".jsonl")
FIXTURES = "scripts/fixtures/person-verdicts"

def files(roots):
    for root in roots:
        if os.path.isfile(root):
            yield root
            continue
        for dirpath, _, names in os.walk(root):
            if "node_modules" in dirpath:
                continue
            for n in sorted(names):
                if n.endswith(TEXT) and n != "CHANGELOG.md":
                    yield os.path.join(dirpath, n)

def hits(path):
    inside = False
    with open(path, encoding="utf-8") as f:
        for no, line in enumerate(f, 1):
            # The word list itself, in glossary.md, is where the rules are defined.
            if path.endswith("page-standard/glossary.md") and line.strip() in (OPEN, CLOSE):
                inside = line.strip() == OPEN
                continue
            if inside:
                continue
            for name, what, rx in RULES:
                m = rx.search(line)
                if m:
                    yield no, name, what, m.group(0), line

fail = False
# The rules on their fixtures first.
for no, name, what, found, line in hits(f"{FIXTURES}/pass.md"):
    print(f"FAIL {FIXTURES}/pass.md:{no} should pass but {name} caught \"{found}\"")
    fail = True
fails = sorted(glob.glob(f"{FIXTURES}/fail-*.md"))
if not fails:
    print(f"FAIL {FIXTURES} has no fail-*.md fixture")
    fail = True
for path in fails:
    want = os.path.basename(path)[len("fail-"):-len(".md")]
    for no, line in enumerate(open(path, encoding="utf-8"), 1):
        if not line.strip() or line.startswith("#"):
            continue
        got = {name for name, _, rx in RULES if rx.search(line)}
        if want not in got:
            print(f"FAIL {path}:{no} should fail on {want} but got {sorted(got) or 'nothing'}")
            fail = True

caller, args = sys.argv[1], sys.argv[2:]
# A path argument is read from where the script was run and named from the repository root, so
# the ALLOW entries match it. One that does not exist scans nothing, so it must never read as a pass.
roots = [os.path.relpath(os.path.join(caller, a)) for a in args] or SCAN
missing = [a for a, r in zip(args, roots) if not os.path.exists(r)]
if missing:
    for a in missing:
        print(f"FAIL {a} does not exist")
    sys.exit(1)
used = set()
count = 0
for path in files(roots):
    for no, name, what, found, line in hits(path):
        allowed = [i for i, (f, text, rules, _) in enumerate(ALLOW) if path == f and text in line and name in rules]
        if allowed:
            used.update(allowed)
            continue
        print(f"FAIL {path}:{no} {what} ({name}): \"{found}\"")
        count += 1
        fail = True
if not args:
    for i, (f, text, rules, _) in enumerate(ALLOW):
        if set(rules) - NAMES:
            print(f"FAIL ALLOW entry names a rule glossary.md does not define: {f}: {text}: {sorted(set(rules) - NAMES)}")
            fail = True
        if i not in used:
            print(f"FAIL ALLOW entry no longer matches a line, remove it: {f}: {text}")
            fail = True
if fail:
    if count:
        print(f"FAIL {count} line(s) score, rank, tier, flag, or call a person. Show the evidence against the brand's saved criteria and the red lines a post hits, and leave the decision to a person (scripts/check-person-verdicts.sh)")
    sys.exit(1)
print("OK   no page, agent, or reference scores, ranks, tiers, flags, or calls a named person; the rules give every fixture its result")
PY
