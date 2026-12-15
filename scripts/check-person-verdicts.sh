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
# Each rule runs first on scripts/fixtures/person-verdicts/: every line of pass.md must pass, and
# every fail-*.md file must fail. Then it runs on the tree. A line that must keep a phrase the rules
# catch (a field Atlas returns that the plugin says it never shows, a person's own recorded decision)
# is listed in ALLOW with the reason, and an ALLOW entry that no longer matches any line fails, so
# the list never outlives what it excuses.
#
#   scripts/check-person-verdicts.sh [path ...]   (paths: scan these files or folders instead of the tree)
set -euo pipefail
cd "$(dirname "$0")/.."
command -v python3 >/dev/null || { echo "FAIL python3 is needed"; exit 1; }

python3 -I - "$@" <<'PY'
import glob, os, re, sys

# Each rule: a name, what it catches, and the pattern. Case is ignored.
RULES = [
    ("fit-or-match-score", "a fit or match score on a person",
     r"\b(fit|match|matching)[ _-]?scor(e|es|ed|ing)\b|\b(fit|match)Score\b|\bscore ring\b|\bfit ring\b"),
    ("person-call", "an Approve, Maybe, Reject (or Yes, Maybe, No) call on a person",
     # A CAS client's own four-value control (Priority Yes, Yes, Maybe, No) is a person's decision.
     r"\bapprove\W{1,4}maybe\b|\bmaybe\W{1,5}(or\W+)?reject\b|(?<!priority yes, )(?<!priority-yes, )\byes\W{1,4}maybe\W{1,5}(or\W+)?no\b"
     r"|\bcan'?t vet\b|\bcannot vet\b|\bslate call\b|\bsettles? (the|a|each) maybe|\bto contact, maybes\b"
     r"|\brecommended (approve|reject)\b|\brecommend(s|ed)? (to )?(approve|reject)(ing)? (the |a |this |each )?(creator|applicant|member|affiliate|candidate)"),
    ("person-verdict", "a verdict, score, rating, or tier given to a person",
     r"\b(creator|applicant|member|affiliate|candidate)s?'?s? (verdict|score|rating|grade|tier)s?\b"
     r"|\b(verdict|score|rating|grade|tier)s? (on|for|of) (each|every|a|the|this|one) (creator|applicant|member|affiliate|candidate)s?\b"
     r"|\b(fit|quality|creator) tiers?\b|\b(strong|good|weak|poor|best|great) fits?\b|\bnot a fit\b"),
    ("person-rank", "a ranking of people",
     r"\brank(s|ed|ing)? (the |each |every |them |these |those |all )?(creators|applicants|members|affiliates|candidates|people)\b"
     r"|\b(creators|applicants|members|affiliates|candidates) (ranked|in rank order)\b|\bleaderboard\b"
     r"|\b(best|strongest|weakest) (\d+ |three |five |ten )?(creators|applicants|members|affiliates|candidates)\b"),
    ("person-flag", "flagging a person rather than reporting a post",
     r"\b(flag|flags|flagged|flagging) (the |each |a |this |that )?(creator|applicant|member|affiliate|candidate|person)s?\b"
     r"|\b(unsafe|risky|brand[- ]safe) (creator|applicant|member|affiliate|candidate)s?\b|\bred flags?\b"),
    ("person-verdict-data", "a page's per-person verdict field",
     r"\"verdict\": \"(yes|maybe|no)\"|data-verdict=\"(yes|maybe|no)\""),
]
RULES = [(n, what, re.compile(p, re.I)) for n, what, p in RULES]

# A line that must keep a caught phrase: (file, text on the line, reason). Each entry must match.
ALLOW = [
    ("scripts/fixtures/page-templates/fail-order-neutral.json", '"order": "Fit score',
     "the fill script's order-neutral rule must refuse this order"),
    ("plugins/aspire/skills/aspire/references/applicant-review.md", "Aspire's vetting field takes (`Approve`, `Maybe`, `Reject`)",
     "the team's own decision: the values Aspire's vetting field takes"),
    ("plugins/aspire/skills/aspire/references/applicant-review.md", "which are never shown",
     "older records' fields, named so they are never shown"),
    ("plugins/aspire/skills/aspire/references/creator-vetting.md", "is read as evidence only: its `recommendation`, `rule`, `fitScore`",
     "older records' fields, named so they are never shown"),
    ("plugins/aspire/skills/aspire/references/creator-vetting.md", "may return a match score for a creator",
     "says the score Atlas returns is never shown"),
    ("plugins/aspire/skills/aspire/references/creator-vetting.md", "**The match score is not shown.**",
     "says the score Atlas returns is never shown"),
    ("plugins/aspire/agents/atlas-creator-vetting.md", "Atlas may return a match score for a creator",
     "says the score Atlas returns is never shown"),
    ("plugins/aspire/skills/aspire/references/applicant-screening.md", "**Starts with Approve, Maybe, or Reject**",
     "reads the team's own call from the review Sheet"),
    ("plugins/aspire/skills/aspire/references/applicant-screening.md", "lowercased (`approve`, `maybe`, or `reject`), is the row's **Sheet call**",
     "reads the team's own call from the review Sheet"),
    ("plugins/aspire/skills/aspire/references/creator-csv.md", "The team's Decision (step 3): `Approve`, `Maybe`, `Reject`, or empty",
     "the team's own decision in Aspire's vetting field"),
    ("plugins/aspire/skills/aspire/references/creator-csv.md", "add `Approve`, `Maybe` and `Reject` as options",
     "the options of Aspire's vetting field, for the team's decisions"),
    ("plugins/aspire/skills/aspire/references/review-export.md", "`Decision` is the team's own decision, `Approve`, `Maybe`, `Reject`",
     "the team's own decision in Aspire's vetting field"),
    ("plugins/aspire/skills/aspire/references/review-export.md", "`plan` prints `{\"rows\", \"parts\": [{\"part\", \"rows\", \"bytes\"}], \"decisions\": {\"Approve\", \"Maybe\",",
     "counts the team's decisions per value"),
    ("plugins/aspire/skills/aspire/references/review-export.md", "DECISIONS = {\"Approve\", \"Maybe\", \"Reject\", \"\"}",
     "the snippet's check of the team's decision values"),
    ("plugins/aspire/skills/aspire/references/review-export.md", "Decision {v!r} is not Approve, Maybe, Reject, or empty",
     "the snippet's error for a bad team decision value"),
    ("plugins/aspire/skills/aspire/references/creator-discovery.md", "An older record's `fitScore`, `fitBreakdown`,",
     "older records' fields, named so they are never shown"),
    ("plugins/aspire/skills/aspire/references/creator-discovery.md", "may return a match score for a creator",
     "says the score Atlas returns is never shown"),
    ("plugins/aspire/agents/atlas-creator-discovery.md", "Atlas may return a match score for a",
     "says the score Atlas returns is never shown"),
    ("plugins/aspire/skills/aspire/references/cas-campaign-page-brief.md", "may return a match score for a",
     "says the score Atlas returns is never shown"),
    ("plugins/aspire/skills/aspire/references/cas-pitch.md", "Atlas may return a match score for a candidate",
     "says the score Atlas returns is never shown"),
    ("plugins/aspire/skills/aspire/references/cas-campaign.md", "Yes, Yes, Maybe, No) is named in the question",
     "the client's own four-value decision control"),
]

SCAN = ["plugins", "scripts/agent-triggers.json", "scripts/fixtures/page-templates",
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
    with open(path, encoding="utf-8") as f:
        for no, line in enumerate(f, 1):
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

roots = sys.argv[1:] or SCAN
used = set()
count = 0
for path in files(roots):
    for no, name, what, found, line in hits(path):
        allowed = [i for i, (f, text, _) in enumerate(ALLOW) if path == f and text in line]
        if allowed:
            used.update(allowed)
            continue
        print(f"FAIL {path}:{no} {what} ({name}): \"{found}\"")
        count += 1
        fail = True
if not sys.argv[1:]:
    for i, (f, text, _) in enumerate(ALLOW):
        if i not in used:
            print(f"FAIL ALLOW entry no longer matches a line, remove it: {f}: {text}")
            fail = True
if fail:
    if count:
        print(f"FAIL {count} line(s) score, rank, tier, flag, or call a person. Show the evidence against the brand's saved criteria and the red lines a post hits, and leave the decision to a person (scripts/check-person-verdicts.sh)")
    sys.exit(1)
print("OK   no page, agent, or reference scores, ranks, tiers, flags, or calls a named person; the rules give every fixture its result")
PY
