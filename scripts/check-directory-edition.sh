#!/usr/bin/env bash
# Checks the directory edition (DIRECTORY_EDITION in scripts/plugins.sh, plugins/aspire-atlas), the plugin
# submitted to the Anthropic plugin directory. The directory refused the full aspire plugin (6.0.0) because
# an organization that is not Verified may submit at most 500 KiB of text: every file but images counts,
# SVG included, and a symbolic link counts as the file it points to. The edition keeps BUDGET_KIB, 50 KiB
# under that. docs/PLUGIN-LIFECYCLE.md, section 14, records why the edition skips aspire's page pipeline
# and agents; this script holds the lighter rules that replace them, so no other check skips it silently:
#   - budget:   its text files (images left out, links followed) add up to at most BUDGET_KIB
#   - shape:    no agents, hooks, commands or page-standard skill, and one skill, skills/aspire-atlas
#   - page:     its one page template, with the small mark it links, is at most PAGE_KIB, and carries
#               no page-fill or page-check script (check-artifact-standard.sh holds its source line to
#               the wording in artifact-standard.md)
#   - mark:     assets/aspire-animated-small.svg.md is a link to aspire's, never a copy
#   - icon:     .claude-plugin/icon.png exists and plugin.json's icon names it
#   - connectors: each server in its .mcp.json is aspire's entry of the same name, unchanged
#
#   scripts/check-directory-edition.sh                 # the edition's rules, budget included
#   scripts/check-directory-edition.sh --budget DIR... # the budget alone, on any plugin folder
set -euo pipefail
cd "$(dirname "$0")/.."
. scripts/plugins.sh

BUDGET_KIB=450
PAGE_KIB=40
fail=0
err() { echo "FAIL $*"; fail=1; }

# The text bytes a plugin folder ships: every file git would commit under it (tracked or new, ignored
# ones left out), images left out, each link counted as its target. Prints "<bytes> <file>" per file.
text_bytes() {
  local f
  git -c core.quotePath=false ls-files --cached --others --exclude-standard -- "$1" | while IFS= read -r f; do
    [ -n "$f" ] || continue
    case "$(tr '[:upper:]' '[:lower:]' <<<"$f")" in *.png|*.jpg|*.jpeg|*.gif|*.webp|*.ico) continue ;; esac
    [ -e "$f" ] || { echo "MISSING $f"; continue; }
    echo "$(wc -c < "$f" | tr -d ' ') $f"
  done
}

# Fails when a plugin folder's text is over BUDGET_KIB; prints its total either way.
budget() {
  local dir=${1%/} rows total
  [ -d "$dir" ] || { err "$dir is not a folder"; return; }
  rows=$(text_bytes "$dir")
  if grep -q '^MISSING ' <<<"$rows"; then
    err "$dir: $(grep '^MISSING ' <<<"$rows" | sed 's/^MISSING //' | tr '\n' ' ')is a link to nothing"
    rows=$(grep -v '^MISSING ' <<<"$rows" || true)
  fi
  [ -n "$rows" ] || { err "$dir: git lists no files under it"; return; }
  total=$(awk '{ s += $1 } END { print s + 0 }' <<<"$rows")
  if [ "$total" -gt $((BUDGET_KIB * 1024)) ]; then
    err "$dir holds $((total / 1024)) KiB of text, over the $BUDGET_KIB KiB budget (the directory refuses over 500 KiB from an organization that is not Verified). Largest files:"
    sort -rn <<<"$rows" | head -5 | awk '{ printf "       %5d KiB  %s\n", $1 / 1024, $2 }'
  else
    echo "     $dir: $((total / 1024)) KiB of text of the $BUDGET_KIB KiB budget"
  fi
}

if [ "${1:-}" = --budget ]; then
  shift
  [ "$#" -gt 0 ] || { echo "usage: $0 --budget DIR..." >&2; exit 2; }
  for d in "$@"; do budget "$d"; done
  [ "$fail" -eq 0 ] && echo "OK   every folder named is within the $BUDGET_KIB KiB text budget"
  exit "$fail"
fi
[ "$#" -eq 0 ] || { echo "usage: $0 [--budget DIR...]" >&2; exit 2; }

p=$DIRECTORY_EDITION
src=$DIRECTORY_EDITION_SRC
A=$(plugin_src aspire) || exit 1
[ -d "$src" ] || { echo "FAIL $src is missing"; exit 1; }

budget "$src"

# Shape: what the edition leaves out, so a later change cannot bring the pipeline back unnoticed.
for d in agents hooks commands server-agents skills/page-standard; do
  [ ! -e "$src/$d" ] || err "$src/$d: the directory edition ships no $d (docs/PLUGIN-LIFECYCLE.md, section 14)"
done
skills=$(find "$src/skills" -mindepth 1 -maxdepth 1 -type d -printf '%f\n' 2>/dev/null | sort | tr '\n' ' ')
[ "$skills" = "$p " ] || err "$src/skills holds '${skills% }'; the edition ships one skill, $p"

# The page template, with the mark it pastes, stays small, and no script fills or checks it.
PAGE=$src/skills/$p/references/page.md
MARK=$src/assets/aspire-animated-small.svg.md
if [ ! -f "$PAGE" ]; then
  err "$PAGE is missing (the edition's one page template)"
else
  size=$(( $(wc -c < "$PAGE") + $(wc -c < "$MARK" 2>/dev/null || echo 0) ))
  [ "$size" -le $((PAGE_KIB * 1024)) ] || err "$PAGE and the mark it pastes are $((size / 1024)) KiB, over $PAGE_KIB KiB"
  ! grep -qE '<!-- (page-check|page-fill) -->' "$PAGE" || err "$PAGE carries a page script; the edition fills and checks no page by script"
  grep -qF 'assets/aspire-animated-small.svg.md' "$PAGE" || err "$PAGE does not name the mark it pastes (assets/aspire-animated-small.svg.md)"
fi
if [ ! -L "$MARK" ] || [ ! "$MARK" -ef "$A/assets/aspire-animated-small.svg.md" ]; then
  err "$MARK must be a symbolic link to $A/assets/aspire-animated-small.svg.md, not a copy"
fi

# The listing icon sits where the directory looks for it.
PJ=$src/.claude-plugin/plugin.json
[ -f "$src/.claude-plugin/icon.png" ] || err "$src/.claude-plugin/icon.png is missing"
[ "$(jq -r '.icon // empty' "$PJ")" = "./.claude-plugin/icon.png" ] || err "$PJ: icon must be \"./.claude-plugin/icon.png\""

# Connectors: only aspire's own entries, unchanged.
for s in $(jq -r '.mcpServers | keys[] | @base64' "$src/.mcp.json"); do
  name=$(base64 -d <<<"$s")
  mine=$(jq -cS --arg n "$name" '.mcpServers[$n]' "$src/.mcp.json")
  theirs=$(jq -cS --arg n "$name" '.mcpServers[$n] // empty' "$A/.mcp.json")
  [ -n "$theirs" ] || { err "$src/.mcp.json bundles '$name', which aspire does not (adding a connector is a deliberate decision)"; continue; }
  [ "$mine" = "$theirs" ] || err "$src/.mcp.json: '$name' differs from aspire's entry"
done

[ "$fail" -eq 0 ] && echo "OK   the directory edition ($p) is within its text budget and keeps its own rules: no agents, hooks or page pipeline, a page template under $PAGE_KIB KiB, the linked mark, the icon, and aspire's connectors"
exit "$fail"
