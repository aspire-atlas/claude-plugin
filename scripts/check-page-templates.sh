#!/usr/bin/env bash
# Checks the page templates (plugins/aspire/skills/page-standard/templates.md):
#   - the fill script in page-fill.md renders every template from its example data in
#     scripts/fixtures/page-templates/<template>.json (and any <template>-<kind>.json), each example carries the Example label, and
#     the page check (page-check.md) fails nothing on any rendered page
#   - the page rendered from each example carries every live part its data names (templates.md,
#     section 8) and the script that runs them, and the Dashboard example names all four
#   - the fill script refuses each fail-<rule>*.json fixture there, on that rule and no other
#   - page-templates.json gives every template a length budget and only typed sections the data
#     shape (page-data.schema.json) defines, and the page check's BUDGETS hold the same numbers
#   - every agent has one template or a reason it has none, the mapping table in templates.md says
#     the same, and every agent is a job an action can name. A scaffold from new-agent.sh still holding
#     TODO(new-agent) lines is reported as waiting until it is filled in
#   - every agent with a template renders through it: its file names its template ("the Readout
#     template") and templates.md, and no longer loads artifact-design or dataviz to draw the page.
#     The converted agents are listed in CONVERTED below, which only grows
#
#   scripts/check-page-templates.sh
set -euo pipefail
cd "$(dirname "$0")/.."

PS=plugins/aspire/skills/page-standard
FX=scripts/fixtures/page-templates
fail=0
err() { echo "FAIL $*"; fail=1; }

for f in "$PS/templates.md" "$PS/page-fill.md" "$PS/page-data.schema.json" "$PS/page-templates.json" "$PS/glossary.md"; do
  [ -f "$f" ] || { echo "FAIL $f is missing"; exit 1; }
done
grep -qF 'templates.md' "$PS/SKILL.md" || err "$PS/SKILL.md does not point to templates.md"
command -v python3 >/dev/null || { echo "SKIP page templates (no python3)"; exit 0; }

# The templates, the data shape, the agents, and the mapping table agree.
out=$(python3 -I - "$PS" plugins/aspire/agents <<'PY'
import ast, json, re, sys
from pathlib import Path
ps, agents_dir = Path(sys.argv[1]), Path(sys.argv[2])
tpl = json.loads((ps / "page-templates.json").read_text())
# The page check measures the budgets in screens (R10); its BUDGETS and TEMPLATES match this file.
check = (ps / "page-check.md").read_text()
found = re.search(r"^BUDGETS = (\{.*?\})$", check, re.M)
want = {("%s %s" % (name, key) if key != "default" else name): b["screens"]
        for name, t in tpl["templates"].items() for key, b in t["length"].items() if isinstance(b.get("screens"), int)}
if not found or ast.literal_eval(found.group(1)) != want:
    print("page-check.md's BUDGETS (%s) differ from page-templates.json's budgets in screens (%s)" % (found and found.group(1), want))
found = re.search(r"^TEMPLATES = (\(.*?\))$", check, re.M)
if not found or set(ast.literal_eval(found.group(1))) != set(tpl["templates"]):
    print("page-check.md's TEMPLATES differ from page-templates.json's templates")
schema = json.loads((ps / "page-data.schema.json").read_text())
problems = []
sections = set(schema["$defs"]["sections"]["properties"])
names = set(schema["properties"]["template"]["enum"])
if set(tpl["templates"]) != names:
    problems.append("page-templates.json's templates differ from the schema's template names")
mapped = {}
for name, t in tpl["templates"].items():
    for key in t.get("needs", []) + t.get("needsOne", []) + t.get("exactlyOne", []) + t["allows"]:
        if key not in sections:
            problems.append("%s names a section the data shape does not define: %s" % (name, key))
    for key in t.get("live", []):
        if key == "capabilities" or key not in schema["$defs"]["live"]["properties"]:
            problems.append("%s allows a live part the data shape does not define: %s" % (name, key))
    for key in t.get("needs", []) + t.get("exactlyOne", []):
        if key not in t["allows"]:
            problems.append("%s needs %s but does not allow it" % (name, key))
    budgets = t.get("length") or {}
    if not budgets:
        problems.append("%s has no length budget" % name)
    for key, b in budgets.items():
        if not (isinstance(b.get("screens"), int) or (b.get("screens") is None and b.get("growsWith"))):
            problems.append("%s's %s budget is neither a number of screens nor grows with its items" % (name, key))
    for a in t["agents"]:
        mapped.setdefault(a, []).append(name)
for a in tpl.get("notTemplated", {}):
    mapped.setdefault(a, []).append("none")
agents = {p.stem[len("atlas-"):] for p in agents_dir.glob("atlas-*.md")}
# A scaffold still holding TODO(new-agent) lines picks its template when it is filled in.
waiting = {a for a in agents if "TODO(new-agent)" in (agents_dir / ("atlas-%s.md" % a)).read_text()}
for a in sorted(waiting - set(mapped)):
    print("wait agent %s is a scaffold not yet filled in; give it a template in page-templates.json and templates.md" % a)
agents -= waiting - set(mapped)
for a in sorted(agents - set(mapped)):
    problems.append("agent %s has no template in page-templates.json (or a reason in notTemplated)" % a)
for a in sorted(set(mapped) - agents):
    problems.append("page-templates.json names %s, which is not an agent" % a)
for a, where in sorted(mapped.items()):
    if len(where) > 1:
        problems.append("agent %s is under more than one template: %s" % (a, ", ".join(where)))
jobs = set(schema["$defs"]["action"]["properties"]["job"]["enum"])
for a in sorted(agents - jobs - waiting):
    problems.append("agent %s is not a job in page-data.schema.json" % a)
# Agents converted to render through their template. The list only grows: a converted agent that
# stops rendering through its template fails, and an agent not listed yet that already does fails
# until it is added, so the list stays true.
CONVERTED = {"daily-insights-report", "weekly-insights-report", "market-signal", "quarterly-signal",
             "profile-analyst", "content-review", "post-analysis", "quality-review", "creator-profile",
             "ad-reuse", "program-dashboard", "program-ledger", "roster-manager", "deliverable-tracker",
             "product-fulfillment", "campaign-orchestrator"}
for a, where in sorted(mapped.items()):
    if where == ["none"] or a not in agents or a in waiting:
        continue
    body = (agents_dir / ("atlas-%s.md" % a)).read_text()
    name = tpl["templates"][where[0]]["name"]
    renders = ("the %s template" % name) in body and "page-standard/templates.md" in body
    if a not in CONVERTED:
        if renders:
            problems.append("agent %s renders through the %s template: add it to CONVERTED" % (a, name))
        continue
    if not renders:
        problems.append("agent %s does not render through its template: name \"the %s template\" and templates.md" % (a, name))
    for skill in ("artifact-design", "dataviz"):
        if ("`%s`" % skill) in body:
            problems.append("agent %s renders through its template but still loads %s to draw the page" % (a, skill))
for a in sorted(CONVERTED - set(mapped)):
    problems.append("CONVERTED names %s, which has no template" % a)
doc = (ps / "templates.md").read_text()
table = re.search(r"^## 6\. .*?\n\| Template \| Agents \|\n\|[- |]+\|\n(.*?)\n\n", doc, re.S | re.M)
if not table:
    problems.append("templates.md has no mapping table in section 6")
else:
    rows = {}
    for line in table.group(1).splitlines():
        cells = [c.strip() for c in line.strip("|").split("|")]
        rows[cells[0].lower()] = {a.strip() for a in cells[1].split(",")}
    for name, t in tpl["templates"].items():
        if rows.get(name) != set(t["agents"]):
            problems.append("templates.md's mapping row for %s differs from page-templates.json" % t["name"])
print("\n".join(problems))
PY
) || err "could not read the templates: $out"
while IFS= read -r line; do
  case $line in "") ;; wait\ *) echo "$line" ;; *) err "$line" ;; esac
done <<< "$out"

# Render each example, then run the page check on it; and refuse each bad example.
tmp=$(mktemp -d)
trap 'rm -rf "$tmp"' EXIT
awk '/^<!-- page-fill -->$/{f=1;next} /^<!-- \/page-fill -->$/{f=0} f' "$PS/page-fill.md" | sed '1d;$d' > "$tmp/page_fill.py"
awk '/^<!-- page-check -->$/{f=1;next} /^<!-- \/page-check -->$/{f=0} f' "$PS/page-check.md" | sed '1d;$d' > "$tmp/page_check.py"
[ -s "$tmp/page_fill.py" ] || err "$PS/page-fill.md has no <!-- page-fill --> script"
cp "$PS/page-data.schema.json" "$PS/page-templates.json" "$PS/blocks.md" "$PS/page-check.md" "$PS/glossary.md" \
  plugins/aspire/skills/aspire/references/artifact-standard.md plugins/aspire/assets/aspire-animated.svg.md "$tmp/"
rendered=0
for t in $(python3 -I -c 'import json,sys; print(" ".join(json.load(open(sys.argv[1]))["templates"]))' "$PS/page-templates.json"); do
  [ -f "$FX/$t.json" ] || { err "$FX/$t.json is missing (each template has an example)"; continue; }
  # A template may keep more examples, one per kind of page it serves, as <template>-<kind>.json.
  for f in "$FX/$t.json" "$FX/$t"-*.json; do
    [ -f "$f" ] || continue
    python3 -I -c 'import json,sys; sys.exit(0 if json.load(open(sys.argv[1])).get("example") is True else 1)' "$f" ||
      err "$f does not set \"example\": true, so its page would not carry the Example label"
    cp "$f" "$tmp/page.json"
    page=$(python3 -I "$tmp/page_fill.py" "$tmp/page.json" 2>&1) && code=0 || code=$?
    [ "$code" -eq 0 ] || { err "the fill script did not render $f (exit $code): $page"; continue; }
    h="$tmp/$(basename "$f" .json).html"
    printf '%s\n' "$page" > "$h"
    grep -q '>Example<' "$h" || err "the page rendered from $f carries no Example label"
    out=$(python3 -I "$tmp/page_check.py" "$h" 2>&1) && code=0 || code=$?
    failed=$(grep -o '"check": "R[0-9]*", "name": "[^"]*", "result": "fail"' <<< "$out" | sed -E 's/^"check": "(R[0-9]+)".*/\1/' | tr '\n' ' ' || true)
    [ "$code" -eq 0 ] && [ -z "$failed" ] || err "the page rendered from $f fails the page check (${failed:-exit $code}): $out"
    for part in $(python3 -I -c 'import json,sys; print(" ".join(k for k in json.load(open(sys.argv[1])).get("live", {}) if k != "capabilities"))' "$f"); do
      grep -q "data-live=\"$part\"" "$h" || err "the page rendered from $f has no $part part, though its data names one"
    done
    if grep -q '"live"' "$f"; then
      grep -q '<script type="application/json" id="pf-live">' "$h" || err "the page rendered from $f has live parts but no script to run them"
    fi
    rendered=$((rendered + 1))
  done
done
# The page script is kept in a Python string in the fill script, where one lost backslash breaks
# it for every page. Where node is installed, check that the printed script still parses.
if command -v node >/dev/null 2>&1 && [ -f "$tmp/dashboard.html" ]; then
  python3 -I -c 'import re,sys; print("\n;\n".join(re.findall(r"<script(?![^>]*application/json)[^>]*>(.*?)</script>", open(sys.argv[1]).read(), re.S)))' "$tmp/dashboard.html" > "$tmp/live.js"
  out=$(node --check "$tmp/live.js" 2>&1) || err "the page script printed for $FX/dashboard.json does not parse: $(head -n 5 <<< "$out")"
fi
want=$(python3 -I -c 'import json,sys; print(" ".join(sorted(json.load(open(sys.argv[1]))["templates"]["dashboard"]["live"])))' "$PS/page-templates.json")
have=$(python3 -I -c 'import json,sys; print(" ".join(sorted(k for k in json.load(open(sys.argv[1])).get("live", {}) if k != "capabilities")))' "$FX/dashboard.json")
[ "$want" = "$have" ] || err "$FX/dashboard.json names live parts '$have', not every part a Dashboard allows ('$want')"
# Figures print in fixed point with no float noise: the fill script's num() on known values.
nums=$(python3 -I - "$tmp/page_fill.py" <<'PY' 2>&1
import sys
src = open(sys.argv[1], encoding="utf-8").read().replace("sys.exit(main(sys.argv[1:]))", "")
ns = {}
exec(src, ns)
cases = {0.00004: "0.00004", 0.004: "0.004", 0.125: "0.125", 0.1 + 0.2: "0.3", 1234567.89: "1,234,567.89",
         12345678901234.5: "12,345,678,901,234.5", 1234.5: "1,234.5", 12: "12", 2.0: "2",
         2.3 - 2.2: "0.1", 10.1 - 10: "0.1", 0.07 - 0.03: "0.04", 100000.1 - 100000: "0.1",
         0.00000004: "0.00000004", 123456789012345.5: "123,456,789,012,346", float("inf"): "not available"}
bad = ["%r printed %r, not %r" % (v, ns["num"](v), want) for v, want in cases.items() if ns["num"](v) != want]
print("; ".join(bad))
PY
) || nums="num() could not be loaded: $nums"
[ -z "$nums" ] || err "the fill script prints figures wrong: $nums"
for f in "$FX"/fail-*.json; do
  [ -f "$f" ] || continue
  want=$(basename "$f" .json | sed -E 's/^fail-//')
  cp "$f" "$tmp/page.json"
  out=$(python3 -I "$tmp/page_fill.py" --check "$tmp/page.json" 2>&1) && code=0 || code=$?
  rules=$(grep -o '"rule": "[a-z-]*"' <<< "$out" | sed -E 's/"rule": "(.*)"/\1/' | sort -u | tr '\n' ' ' || true)
  [ "$code" -eq 1 ] && case "$want" in "${rules% }"*) true ;; *) false ;; esac && [ "$(wc -w <<< "$rules")" -eq 1 ] ||
    err "the fill script should refuse $f on '$want' alone (exit $code): $out"
done

[ "$fail" -eq 0 ] && echo "OK   page templates: $rendered pages rendered from their examples pass the page check, bad data is refused, and every agent has its template"
exit "$fail"
