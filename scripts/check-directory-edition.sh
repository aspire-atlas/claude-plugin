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
#   - no links: the directory refuses any symbolic link from an organization that is not Verified
#               (1.0.0 and 1.0.1 were refused for LICENSE and the mark), so the edition holds real files;
#               its LICENSE and assets/aspire-animated-small.svg.md are copies held byte for byte to aspire's
#   - icon:     .claude-plugin/icon.png exists and plugin.json's icon names it
#   - connectors: each server in its .mcp.json is aspire's entry of the same name, unchanged
#
#   scripts/check-directory-edition.sh                 # the edition's rules, budget included
#   scripts/check-directory-edition.sh --budget DIR... # the budget alone, on any folder path on disk
set -euo pipefail
cd "$(dirname "$0")/.."
. scripts/plugins.sh

BUDGET_KIB=450
PAGE_KIB=40
fail=0
err() { echo "FAIL $*"; fail=1; }

# Fails when a plugin folder's text is over BUDGET_KIB; prints its total either way. Counts every file on
# disk under it, as the directory's scan does: images left out, a link (to a file or a folder) followed.
budget() {
  local dir=${1%/} f rows="" total=0 size
  [ -d "$dir" ] || { err "$dir is not a folder"; return; }
  while IFS= read -r f; do err "$f is a link to nothing"; done < <(find -L "$dir" -type l)
  while IFS= read -r f; do
    case "$(tr '[:upper:]' '[:lower:]' <<<"$f")" in *.png|*.jpg|*.jpeg|*.gif|*.webp|*.ico) continue ;; esac
    size=$(wc -c < "$f" | tr -d ' ')
    total=$((total + size)); rows+="$size $f"$'\n'
  done < <(find -L "$dir" -type f)
  [ -n "$rows" ] || { err "$dir holds no text files"; return; }
  if [ "$total" -gt $((BUDGET_KIB * 1024)) ]; then
    err "$dir holds $((total / 1024)) KiB of text, over the $BUDGET_KIB KiB budget (the directory refuses over 500 KiB from an organization that is not Verified). Largest files:"
    sort -rn <<<"$rows" | head -5 | awk '{ n = $1; sub(/^[0-9]+ /, ""); printf "       %5d KiB  %s\n", n / 1024, $0 }'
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
skills=$(for d in "$src"/skills/*/; do if [ -d "$d" ]; then basename "$d"; fi; done | sort | tr '\n' ' ')
[ "$skills" = "$p " ] || err "$src/skills holds '${skills% }'; the edition ships one skill, $p"

# The page template, with the mark it pastes, stays small, and no script fills or checks it.
PAGE=$src/skills/$p/references/page.md
MARK=$src/assets/aspire-animated-small.svg.md
if [ ! -f "$PAGE" ]; then
  err "$PAGE is missing (the edition's one page template)"
else
  size=$(( $(wc -c < "$PAGE") + $( { wc -c < "$MARK"; } 2>/dev/null || echo 0) ))
  [ "$size" -le $((PAGE_KIB * 1024)) ] || err "$PAGE and the mark it pastes are $((size / 1024)) KiB, over $PAGE_KIB KiB"
  ! grep -qE '<!-- (page-check|page-fill) -->' "$PAGE" || err "$PAGE carries a page script; the edition fills and checks no page by script"
  grep -qF 'assets/aspire-animated-small.svg.md' "$PAGE" || err "$PAGE does not name the mark it pastes (assets/aspire-animated-small.svg.md)"
fi
# No symbolic links: the directory refuses them from an organization that is not Verified.
while IFS= read -r f; do err "$f is a symbolic link; the directory refuses links, so commit the file itself"; done < <(find "$src" -type l)
# The copies it shares with aspire stay identical to aspire's.
for f in LICENSE assets/aspire-animated-small.svg.md; do
  cmp -s "$src/$f" "$A/$f" || err "$src/$f must be a byte-for-byte copy of $A/$f (update both together)"
done

# The listing icon sits where the directory looks for it.
PJ=$src/.claude-plugin/plugin.json
[ -f "$src/.claude-plugin/icon.png" ] || err "$src/.claude-plugin/icon.png is missing"
[ "$(jq -r '.icon // empty' "$PJ")" = "./.claude-plugin/icon.png" ] || err "$PJ: icon must be \"./.claude-plugin/icon.png\""

# Connectors: only aspire's own entries, unchanged.
if ! jq -e '.mcpServers | type == "object"' "$src/.mcp.json" >/dev/null 2>&1; then
  err "$src/.mcp.json is missing, not JSON, or has no mcpServers object"
else
while IFS= read -r name; do
  [ -n "$name" ] || continue
  mine=$(jq -cS --arg n "$name" '.mcpServers[$n]' "$src/.mcp.json")
  theirs=$(jq -cS --arg n "$name" '.mcpServers[$n] // empty' "$A/.mcp.json")
  [ -n "$theirs" ] || { err "$src/.mcp.json bundles '$name', which aspire does not (adding a connector is a deliberate decision)"; continue; }
  [ "$mine" = "$theirs" ] || err "$src/.mcp.json: '$name' differs from aspire's entry"
done < <(jq -r '.mcpServers | keys[]' "$src/.mcp.json")
fi

[ "$fail" -eq 0 ] && echo "OK   the directory edition ($p) is within its text budget and keeps its own rules: no agents, hooks or page pipeline, a page template under $PAGE_KIB KiB, no links, the shared files identical to aspire's, the icon, and aspire's connectors"
exit "$fail"
