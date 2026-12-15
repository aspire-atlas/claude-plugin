#!/usr/bin/env bash
# Checks the orchestration contract (plugins/aspire/skills/aspire/references/orchestration.md):
#   - every agent in every plugin carries the contract's packet block (section 11, kept in
#     skills/aspire/agent-block.md, which no run loads) verbatim, under
#     '## Orchestration contract', and a plugin other than aspire links the contract file
#   - every agent has exactly one row in the permission level table, with a level of
#     read, write, send, or spend, and the table names no agent without a file
#   - every agent the question codes (section 3) and shortcuts (references/shortcuts.md) route to
#     has a file
#   - every section 8 row the setup reply's connections table cites exists in the page standard
#   - every shortcut in references/shortcuts.md is named in SKILL.md's Arguments table
#   - the result packet and launch block examples parse as JSON and carry every field, and both
#     carry the spend unit the Credits table (section 2) names
#   - every agent carries the checkpoint paragraph (section 11, kept in skills/aspire/agent-block.md)
#     exactly once, verbatim
#   - every agent carries the run depth block (skills/aspire/agent-block.md) verbatim, under
#     '## Run depth and limits', its first section
#   - every agent has exactly one row in references/quick-mode.md section 6 (personas), with
#     personas from influencer, paid, and organic, the agents marked quick there are exactly the
#     ones its section 1 lists, and the table names no agent without a file
# What an agent actually returns at run time is not checked here; this keeps the instructions in step.
#
#   scripts/check-orchestration.sh
set -euo pipefail
cd "$(dirname "$0")/.."
. scripts/plugins.sh

P=plugins/aspire
REF=$P/skills/aspire/references/orchestration.md
BLOCK=$P/skills/aspire/agent-block.md
SHORTCUTS=$P/skills/aspire/references/shortcuts.md
SKILL=$P/skills/aspire/SKILL.md
fail=0
err() { echo "FAIL $*"; fail=1; }

[ -f "$REF" ] || { echo "FAIL $REF is missing"; exit 1; }
[ -f "$BLOCK" ] || { echo "FAIL $BLOCK is missing"; exit 1; }

# One numbered section of the contract, by its heading number.
section() { awk -v n="$1" '$0 ~ "^## "n"\\. "{f=1;next} f&&/^## /{f=0} f' "$REF"; }

ckpt=$(awk '/<!-- checkpoint-block -->/{f=1;next} /<!-- \/checkpoint-block -->/{f=0} f' "$BLOCK" | sed '/^$/d')
[ "$(wc -l <<<"$ckpt" | tr -d ' ')" = 1 ] && [ -n "$ckpt" ] || err "$BLOCK has no one-line <!-- checkpoint-block --> section"

budget=$(awk '/<!-- budget-block -->/{f=1;next} /<!-- \/budget-block -->/{f=0} f' "$BLOCK" | sed -e :a -e '/^\n*$/{$d;N;ba' -e '}')
[ -n "$budget" ] || err "$BLOCK has no <!-- budget-block --> section"

QUICK=$P/skills/aspire/references/quick-mode.md
[ -f "$QUICK" ] || err "$QUICK is missing"
personas=$(awk '/^## 6\. /{f=1;next} f&&/^## /{f=0} f' "$QUICK" 2>/dev/null | grep -oE '^\| `atlas-[a-z-]+` \| [a-z, ]+ \| (yes|no) \|' | sed -E 's/^\| `(atlas-[a-z-]+)` \| ([a-z, ]+) \| (yes|no) \|$/\1|\2|\3/' || true)
[ -n "$personas" ] || err "$QUICK section 6 has no personas table"
quick_listed=$(awk '/^## 1\. /{f=1;next} f&&/^## /{f=0} f' "$QUICK" 2>/dev/null | grep -oE '^\| `atlas-[a-z-]+` \|' | grep -oE 'atlas-[a-z-]+' | sort -u || true)
quick_marked=$(awk -F'|' '$3=="yes"{print $1}' <<<"$personas" | sort -u)
[ "$quick_listed" = "$quick_marked" ] || err "the agents quick-mode.md section 1 lists ($(echo $quick_listed)) differ from the ones section 6 marks quick ($(echo $quick_marked))"
while IFS='|' read -r a ps q; do
  [ -n "$a" ] || continue
  for x in ${ps//,/ }; do
    case "$x" in influencer | paid | organic) ;; *) err "$a: persona '$x' is not influencer, paid, or organic" ;; esac
  done
done <<<"$personas"

canon=$(awk '/<!-- packet-block -->/{f=1;next} /<!-- \/packet-block -->/{f=0} f' "$BLOCK" | sed -e :a -e '/^\n*$/{$d;N;ba' -e '}')
[ -n "$canon" ] || err "$BLOCK has no <!-- packet-block --> section"

levels=$(section 7 | grep -oE '^\| `atlas-[a-z-]+` \| [a-z]+ \|' | sed -E 's/^\| `(atlas-[a-z-]+)` \| ([a-z]+) \|$/\1 \2/' || true)
[ -n "$levels" ] || err "the contract's section 7 has no agent level table"

all_agents=""
for p in $(plugin_names); do
  src=$(plugin_src "$p")
  if plugin_is_edition "$p"; then
    echo "     $p: the directory edition launches no agents; scripts/check-directory-edition.sh keeps it agent-free"
    continue
  fi
  compgen -G "$src/agents/*.md" >/dev/null || continue
  if [ "$src" != "$P" ]; then
    # The block names the contract under the plugin's own root, so another plugin links aspire's.
    f=skills/aspire/references/orchestration.md
    if [ ! -e "$src/$f" ]; then err "$p: $src/$f is missing; link it to $P/$f"
    elif ! { [ -L "$src/$f" ] && [ "$src/$f" -ef "$P/$f" ]; }; then err "$p: $src/$f must be a symbolic link to $P/$f, not a copy"; fi
  fi
  for f in "$src"/agents/*.md; do
    name=$(basename "$f" .md)
    all_agents+="$name"$'\n'
    mine=$(awk '/^## Orchestration contract$/{f=1;next} f&&/^## /{f=0} f' "$f" | sed -e '/./,$!d' -e :a -e '/^\n*$/{$d;N;ba' -e '}')
    [ -n "$mine" ] || { err "$p: $name has no '## Orchestration contract' section (copy the block from skills/aspire/agent-block.md)"; continue; }
    [ "$mine" = "$canon" ] || err "$p: $name's Orchestration contract block differs from the one in skills/aspire/agent-block.md"
    mineb=$(awk '/^## Run depth and limits$/{f=1;next} f&&/^## /{f=0} f' "$f" | sed -e '/./,$!d' -e :a -e '/^\n*$/{$d;N;ba' -e '}')
    [ "$mineb" = "$budget" ] || err "$p: $name's '## Run depth and limits' block is missing or differs from the one in skills/aspire/agent-block.md"
    first=$(awk 'NR>1&&/^---$/{f=1;next} f&&NF{print;exit}' "$f")
    [ "$first" = "## Run depth and limits" ] || err "$p: $name's first section after the frontmatter is '$first'; want '## Run depth and limits'"
    n=$(awk -F'|' -v a="$name" '$1==a' <<<"$personas" | wc -l | tr -d ' ')
    [ "$n" = 1 ] || err "$p: $name has $n rows in the personas table (quick-mode.md, section 6); want 1"
    n=$(grep -cxF -- "$ckpt" "$f" || true)
    [ "$n" = 1 ] || err "$p: $name carries the checkpoint paragraph $n times; want it once, verbatim from skills/aspire/agent-block.md"
    grep -q '`report_checkpoint`' "$f" || err "$p: $name does not load report_checkpoint"
    n=$(awk -v a="$name" '$1==a' <<<"$levels" | wc -l | tr -d ' ')
    [ "$n" = 1 ] || err "$p: $name has $n rows in the permission level table (orchestration.md, section 7); want 1"
  done
done

while IFS='|' read -r a ps q; do
  [ -n "$a" ] || continue
  grep -qxF "$a" <<<"$all_agents" || err "quick-mode.md section 6 names $a, which has no agent file"
done <<<"$personas"

while read -r a lvl; do
  [ -n "$a" ] || continue
  case "$lvl" in read | write | send | spend) ;; *) err "$a: level '$lvl' is not read, write, send, or spend" ;; esac
  grep -qxF "$a" <<<"$all_agents" || err "the level table names $a, which has no agent file"
done <<<"$levels"

# Every row of the page standard's section 8 that the setup reply's connections table (section 2)
# cites exists there under that name.
PAGE=$P/skills/page-standard/SKILL.md
cited=$(section 2 | awk -F'|' '/\| Connection \| What it adds \|/{f=1;next} f&&/^ *\| -/{next} f&&!/^ *\|/{f=0} f{print $4}' | tr ';' '\n' | sed -E 's/^ +//; s/ +$//' | sort -u)
[ -n "$cited" ] || err "the contract's section 2 has no connections table (Before the questions)"
sec8=$(awk '/^## 8\. /{f=1;next} f&&/^## /{f=0} f' "$PAGE")
while IFS= read -r row; do
  [ -n "$row" ] || continue
  grep -qF "| $row | " <<<"$sec8" || err "orchestration.md section 2 cites the section 8 row '$row', which section 8 of $PAGE does not have"
done <<<"$cited"

# Agents the question codes (3) and shortcuts (4, kept in references/shortcuts.md) route to.
[ -f "$SHORTCUTS" ] || err "$SHORTCUTS is missing"
for a in $(section 3 | grep -oE '`atlas-[a-z-]+`' | tr -d '`' | sort -u); do
  grep -qxF "$a" <<<"$all_agents" || err "orchestration.md section 3 routes to $a, which has no agent file"
done
for a in $(grep -oE '`atlas-[a-z-]+`' "$SHORTCUTS" | tr -d '`' | sort -u); do
  grep -qxF "$a" <<<"$all_agents" || err "$SHORTCUTS routes to $a, which has no agent file"
done

# Every shortcut is named in SKILL.md's Arguments table row for shortcuts.
args_row=$(grep -E '^\| A shortcut:' "$SKILL" || true)
[ -n "$args_row" ] || err "SKILL.md's Arguments table has no 'A shortcut:' row"
for s in $(grep -oE '^\| `[a-z ]+` \|' "$SHORTCUTS" | sed -E 's/^\| `([a-z ]+)` \|$/\1/' | tr ' ' '_'); do
  s=${s//_/ }
  grep -qF "\`$s\`" <<<"$args_row" || err "shortcut '$s' is in $SHORTCUTS but not in SKILL.md's Arguments row"
done

# The examples parse and carry every field the contract names.
command -v python3 >/dev/null || { echo "FAIL python3 is needed to check the examples"; exit 1; }
python3 -I - "$REF" <<'PY' || fail=1
import json, re, sys
text = open(sys.argv[1]).read()
want = {
    "result-packet": ["runId", "agent", "question", "reader", "page", "findings", "proposals",
                      "questions", "next", "cost", "budget", "coverage", "selfCheck", "storyline",
                      "openItems"],
    "launch": ["from", "runId", "agent", "mode", "run", "depth", "budget", "question", "persona",
               "reader", "shortcut", "scope", "approved", "examples", "storyline", "since"],
}
bad = 0
# The spend units are the Unit column of the Credits table in section 2.
credits = re.search(r"^   \| Unit \| Agents \|.*?\n(?:   \|.*\n)+", text, re.M)
units = set(re.findall(r"^   \| `([a-z]+)` \| ", credits.group(0) if credits else "", re.M))
if units != {"fetches", "candidates"}:
    print(f"FAIL the Credits table names the units {sorted(units)}; want candidates and fetches"); bad = 1
for tag, keys in want.items():
    m = re.search(r"```" + tag + r"\n(.*?)\n```", text, re.S)
    if not m:
        print(f"FAIL orchestration.md has no ```{tag} example"); bad = 1; continue
    try:
        obj = json.loads(m.group(1))
    except ValueError as e:
        print(f"FAIL the {tag} example is not valid JSON: {e}"); bad = 1; continue
    for k in keys:
        if k not in obj:
            print(f"FAIL the {tag} example has no '{k}' field"); bad = 1
    # The spend cap carries its unit in both examples (section 2, Credits).
    if tag == "launch":
        spend = obj.get("approved", {}).get("spend", {})
        where = "launch example's approved.spend"
    else:
        spend = obj.get("cost", {})
        where = "result-packet example's cost"
    for k in (["cap", "unit"] if tag == "launch" else ["unit", "used"]):
        if k not in spend:
            print(f"FAIL the {where} has no '{k}' field"); bad = 1
    if spend.get("unit") not in units:
        print(f"FAIL the {where} unit {spend.get('unit')!r} is not one of {sorted(units)}"); bad = 1
sys.exit(bad)
PY

[ "$fail" -eq 0 ] && echo "OK   every agent carries the orchestration contract and the run depth block, has a permission level and personas; routes and shortcuts resolve"
exit "$fail"
