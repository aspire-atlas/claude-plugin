#!/usr/bin/env bash
# Checks what the Anthropic plugin directory's scan blocks or holds a version for, before a push
# reaches it (docs/PLUGIN-LIFECYCLE.md, section 10, has the findings and which ones we keep on purpose):
#   - a mod's capability object $ is used only in the plain form the directory reads
#     (MOD_CAPABILITY_USE_NOT_PLAIN, blocking): every helper that takes $ is a function declaration,
#     never a const or let arrow, and $ is never wrapped in parentheses, a cast, "!", "?." or brackets.
#     A helper that takes $ has a name no other binding in the file uses: the directory resolves it by
#     name, and blocked 4.1.0 and 4.1.1 on every call to `count($, ...)` while `count` was also a number
#     parameter elsewhere in register.tsx. As a precaution, not a proven cause, a callback passed with $
#     (update($, atom, s => ...)) uses no bracketed member or key either
#   - no .tsx or .jsx file uses h or Fragment as a name of its own (a property, member, variable, parameter,
#     function, import or assignment): JSX compiles to h(...) and Fragment, so the directory blocks it
#     (4.1.2 was blocked on a panel row's `h` height field)
#   - every text file in a plugin is small enough for the validator to read (BINARIES_NOT_INSPECTED).
#     The directory publishes no limit. The largest file it has read is 216,907 bytes (SKILL.md in
#     4.0.0) and the smallest it skipped 820,928 (cas-campaign.md), so a file over 256 KiB fails and
#     one past the known-good size gets a note to split it before it grows further
#   - a plugin with a mod says in its README what its hooks do (MOD_ANSWERS_FOR_TOOL,
#     MOD_HOOKS_OPERATION, MOD_HOOKS_POLICY_EVENT): each tool it registers, each prompt, message
#     and agent event it hooks, and the tools it answers itself
#   - every skill's description is at most 1,024 characters, the skill spec's limit. The directory
#     has not flagged this, but a reviewer or a later scan can, so it is held here too
#   - a submitted plugin ships only the file types the directory accepts from an organization that is
#     not Verified (Markdown, text, JSON, YAML, PNG, JPEG, GIF, WebP, ICO, and its LICENSE), none starting
#     with #!: the directory refused 5.3.0 for its .svg marks, which now sit in .svg.md files. Plugins
#     named in NOT_SUBMITTED below (beta only, held back from main) are not held to this
# plugin.json carrying no version is check-channel.sh's rule, kept on purpose; it is not checked here.
#
#   scripts/check-directory.sh
set -euo pipefail
cd "$(dirname "$0")/.."
. scripts/plugins.sh

MAX_BYTES=262144
MAX_DESC=1024
KNOWN_READ=216907
NOT_SUBMITTED="aspire-mod"
fail=0
err() { echo "FAIL $*"; fail=1; }

for p in $(plugin_names); do
  src=$(plugin_src "$p")

  # Text files the validator must read whole.
  while IFS= read -r f; do
    size=$(wc -c < "$f" | tr -d ' ')
    if [ "$size" -gt "$MAX_BYTES" ]; then
      err "$f is $size bytes, over $MAX_BYTES: the directory cannot inspect it; split it by section"
    elif [ "$size" -gt "$KNOWN_READ" ]; then
      echo "note $f is $size bytes, past the largest file the directory is known to read ($KNOWN_READ); split it before it grows"
    fi
  done < <(find "$src" -type f ! -name '*.png' ! -name '*.jpg' ! -name '*.jpeg' ! -name '*.gif' ! -name '*.webp' \
    ! -name '*.ico' ! -name '*.woff' ! -name '*.woff2' ! -name '*.ttf' ! -name '*.otf' | sort)

  # h and Fragment are JSX's own names in every .tsx or .jsx file, tests included.
  jsxname='(^|[^A-Za-z0-9_$.'"'"'"`-])(h|Fragment)[[:space:]]*[?]?:|\.(h|Fragment)\b|\b(const|let|var|function|class)[[:space:]]+(h|Fragment)\b|\bimport\b[^;]*\b(h|Fragment)\b|(^|[^A-Za-z0-9_$.])(h|Fragment)[[:space:]]*=[^=>]|[(,][[:space:]]*(h|Fragment)[[:space:]]*[,)=]'
  while IFS= read -r f; do
    while IFS= read -r hit; do
      [ -n "$hit" ] && err "$f:${hit%%:*}: h and Fragment are what JSX compiles to; give this a name of its own"
    done <<<"$(grep -nE "$jsxname" "$f" | grep -vE '^[0-9]+:[[:space:]]*(//|/\*|\*)' || true)"
  done < <(find "$src" -type f \( -name '*.tsx' -o -name '*.jsx' \) | sort)

  # Skill descriptions within the skill spec's limit, read as YAML folds them: continuation lines
  # (of a > or | block, or of a wrapped plain or quoted value) joined by single spaces, a blank
  # line kept as one newline. Outside a block, the quotes around a quoted value and its escapes
  # (\" and '') count as the text they stand for, and a plain value ends at " #", where YAML's
  # comment starts. wc -m counts characters, not bytes, so curly quotes and accents count once.
  while IFS= read -r f; do
    desc=$(awk '
      { sub(/\r$/, "") }
      NR == 1 && /^---[[:space:]]*$/ { fm = 1; next }
      fm && /^---[[:space:]]*$/ { exit }
      fm && /^description:/ {
        found = 1; cont = 1
        v = $0; sub(/^description:[[:space:]]*/, "", v)
        if (v ~ /^[>|]/) blk = 1; else d = v
        next
      }
      fm && cont && /^[[:space:]]*$/ { d = d "\n"; next }
      fm && cont && /^[[:space:]]+/ {
        v = $0; sub(/^[[:space:]]+/, "", v)
        d = (d == "" || d ~ /\n$/ ? d v : d " " v); next
      }
      fm && cont { cont = 0 }
      END {
        if (!found) exit 1
        sub(/\n+$/, "", d)
        if (!blk && d ~ /^"/) { sub(/^"/, "", d); sub(/"[[:space:]]*$/, "", d); gsub(/\\"/, "\"", d) }
        else if (!blk && d ~ /^'\''/) { sub(/^'\''/, "", d); sub(/'\''[[:space:]]*$/, "", d); gsub(/'\'\''/, "'\''", d) }
        else if (!blk) sub(/[[:space:]]+#.*$/, "", d)
        printf "%s", d
      }' "$f") || { err "$f: no description in its frontmatter"; continue; }
    len=$(printf '%s' "$desc" | LC_ALL=C.UTF-8 wc -m | tr -d ' ')
    [ "$len" -le "$MAX_DESC" ] || err "$f: description is $len characters, over the $MAX_DESC the skill spec allows"
  done < <(find "$src/skills" -name SKILL.md 2>/dev/null | sort)

  H=$src/hooks
  compgen -G "$H/*.ts*" >/dev/null || continue

  # $ in the plain form, in every mod source that is not a test.
  srcs=$(ls "$H"/*.ts "$H"/*.tsx 2>/dev/null | grep -vE '\.test\.tsx?$')
  arrow='^[[:space:]]*(export[[:space:]]+)?(const|let|var)[[:space:]]+[A-Za-z_][A-Za-z0-9_]*[[:space:]]*=[[:space:]]*(async[[:space:]]*)?\(\$[,:)]'
  wrapped='(^|[^A-Za-z0-9_$])\(\$\)\.|\(\$[[:space:]]+as[[:space:]]|\$!|\$\?\.|\$\[|\$\.[A-Za-z_]+(\?\.|!|\[)'
  comment=':[0-9]+:[[:space:]]*(//|/\*|\*)'
  bracketed='(update|read)\(\$,[^;]*\[[^]]+\]'
  for f in $srcs; do
    while IFS= read -r hit; do
      [ -n "$hit" ] && err "$f:${hit%%:*}: a helper that takes \$ must be a function declaration, not a const arrow"
    done <<<"$(grep -nE "$arrow" "$f" || true)"
    while IFS= read -r hit; do
      [ -n "$hit" ] && err "$f:${hit%%:*}: write \$ as a plain \$.noun.method(...) call, with nothing wrapped around its parts"
    done <<<"$(grep -HnE "$wrapped" "$f" | grep -vE "$comment" | cut -d: -f2- || true)"
    while IFS= read -r hit; do
      [ -n "$hit" ] && err "$f:${hit%%:*}: a callback passed with \$ uses no brackets; move the work into a function that does not take \$"
    done <<<"$(grep -HnE "$bracketed" "$f" | grep -vE "$comment" | cut -d: -f2- || true)"
    for h in $(grep -oE '^(export[[:space:]]+)?(async[[:space:]]+)?function[[:space:]]+[A-Za-z_][A-Za-z0-9_]*[[:space:]]*\(\$' "$f" |
      sed -E 's/.*function[[:space:]]+//; s/[[:space:]]*\(\$$//' | sort -u); do
      while IFS= read -r hit; do
        [ -n "$hit" ] && err "$f:${hit%%:*}: '$h' takes \$ and is also bound here; give the helper a name nothing else in the file uses"
      done <<<"$(grep -nE "(\b(const|let|var)[[:space:]]+$h\b|[(,{][[:space:]]*$h[[:space:]]*[:=,)}?])" "$f" | grep -vE '^[0-9]+:[[:space:]]*(//|/\*|\*)' || true)"
    done
  done

  # The README says what the hooks do.
  R=$src/README.md
  [ -f "$R" ] || { err "$src has a mod but no README.md"; continue; }
  grep -q '^### What each hook does' "$R" || { err "$R has no '### What each hook does' section for the mod"; continue; }
  doc=$(awk '/^### What each hook does/{on=1; next} on && /^#/{exit} on' "$R")
  for ev in prompt.submit session.receive agent.spawn; do
    grep -qE "on\\(['\"]${ev//./\\.}['\"]" $srcs || continue
    grep -qF "\`$ev\`" <<<"$doc" || err "$R, What each hook does: the mod hooks $ev but the section does not name \`$ev\`"
  done
  for tool in $(grep -hA1 -E '\$\.tool\.register\(' $srcs | grep -oE "name: *['\"][A-Za-z0-9_]+['\"]" | sed -E "s/name: *['\"]//; s/['\"]$//" | sort -u); do
    grep -qF "\`$tool\`" <<<"$doc" || err "$R, What each hook does: the mod registers $tool but the section does not name it"
  done
  if grep -qE "on\\(['\"]tool\\.call['\"][^)]*async[[:space:]]*\\(\\\$, *e\\)" $srcs; then
    grep -q 'Tools the mod answers itself' <<<"$doc" || err "$R, What each hook does: a tool.call hook answers without next; say which tools under 'Tools the mod answers itself'"
  fi
done

# File types the directory accepts from an organization that is not Verified. Like the checks above,
# this reads the working tree (tracked and untracked files), so run it on what you are about to commit;
# CI runs it on the pushed commit. A symbolic link ships as its target's contents under its own name.
root=$(pwd -P)
checked=0
shopt -s nocasematch
for p in $(plugin_names); do
  [[ " $NOT_SUBMITTED " == *" $p "* ]] && continue
  src=$(plugin_src "$p")
  files=$(git -c core.quotePath=false ls-files --cached --others --exclude-standard -- "$src")
  [ -n "$files" ] || err "$p: git lists no files under $src"
  while IFS= read -r f; do
    [ -n "$f" ] || continue
    checked=$((checked + 1))
    if [ -L "$f" ]; then
      # Portable: macOS realpath has no -e, so test the link resolves, then resolve it with readlink -f.
      [ -e "$f" ] || { err "$f is a symbolic link to nothing"; continue; }
      target=$(readlink -f "$f")
      [[ "$target" == "$root/"* ]] || { err "$f links outside the repository ($target)"; continue; }
    fi
    case "$f" in
      */LICENSE|*.md|*.txt|*.json|*.yaml|*.yml)
        # A byte order mark before #! still counts as #!.
        if [ "$(head -c5 "$f" | LC_ALL=C sed '1s/^\xEF\xBB\xBF//' | head -c2)" = '#!' ]; then
          err "$f starts with #!, which the directory refuses from an organization that is not Verified"
        fi ;;
      *.png|*.jpg|*.jpeg|*.gif|*.webp|*.ico) ;;
      *) err "$f: the directory refuses this file type from an organization that is not Verified; wrap it in Markdown or move it out of $src" ;;
    esac
  done <<<"$files"
  if [ -n "$(git status --porcelain -- "$src" "$PLUGINS_MARKETPLACE")" ]; then
    echo "note $src or $PLUGINS_MARKETPLACE differs from the last commit: this checked the working tree, and CI checks the commit you push"
  fi
done
shopt -u nocasematch
[ "$checked" -gt 0 ] || err "the file-type check found no files to check"

[ "$fail" -eq 0 ] && echo "OK   plugins pass the directory's mod form, file type, file size, skill description, and hook documentation checks"
exit "$fail"
