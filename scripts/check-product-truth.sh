#!/usr/bin/env bash
# Runs the quote check snippet in plugins/aspire/skills/aspire/references/product-truth.md the way
# the reference tells Claude to (the save command between the product-truth-check-run markers, then
# one run per page) on a page built here, and compares each claim's verdict with the expected one.
#
#   scripts/check-product-truth.sh
set -euo pipefail
cd "$(dirname "$0")/.."

SN=plugins/aspire/skills/aspire/references/product-truth.md
command -v python3 >/dev/null || { echo "FAIL python3 is needed"; exit 1; }

cmd=$(awk '/^<!-- product-truth-check-run -->$/{f=1;next} /^<!-- \/product-truth-check-run -->$/{f=0} f' "$SN" | sed '1d;$d')
[ -n "$cmd" ] || { echo "FAIL $SN has no <!-- product-truth-check-run --> command"; exit 1; }

d=$(mktemp -d)
trap 'rm -rf "$d"' EXIT
cmd=${cmd//\{scratch\}/$d}
cmd=${cmd//\{brand-slug\}/acme}
cmd=${cmd//\{runId\}/run1}
CLAUDE_PLUGIN_ROOT="$PWD/plugins/aspire" bash -c "$cmd"
check="$d/product-truth-acme-run1-check.py"
[ -s "$check" ] || { echo "FAIL the save command wrote no snippet"; exit 1; }

# The page: a line that wraps, a non-breaking space, negations, a qualifier elsewhere on the page.
printf 'Rated 4.8\xc2\xa0out of 5 stars\nfrom 160 ratings.\n\nThe #1 AI detector, verified by multiple\n   independent sources.\n\nOur cream does not cure acne overnight. Not approved by the FDA.\nIt does not irritate, and it does soothe skin. Save up to 50%% on plans.\n\nAccuracy figures apply when the confidence category is high.\n' > "$d/product-truth-acme-run1-page-1.txt"

# Each case: file name, expected keep, expected why, then the claim JSON.
fail=0 n=0 files=() expect=()
add() { printf '%s' "$4" > "$d/product-truth-acme-run1-claim-$1.json"; files+=("$d/product-truth-acme-run1-claim-$1.json"); expect+=("{\"file\": \"product-truth-acme-run1-claim-$1.json\", \"keep\": $2, \"why\": \"$3\"}"); }
add 1 true kept '{"claim": "Rated 4.8 out of 5 stars from 160 ratings", "quote": "Rated 4.8 out of 5 stars from 160 ratings.", "disclaimer": null}'
add 2 true kept '{"claim": "The #1 AI detector", "quote": "The #1 AI detector, verified by multiple independent sources.", "disclaimer": "when the confidence category is high"}'
add 3 false "blank quote" '{"claim": "Rated 4.8", "quote": "  \t ", "disclaimer": null}'
add 4 false "quote not on the page" '{"claim": "Never wrong", "quote": "Never wrong, ever.", "disclaimer": null}'
add 5 false "claim not cut from the quote" '{"claim": "The most accurate AI detector", "quote": "The #1 AI detector, verified by multiple independent sources.", "disclaimer": null}'
add 6 false "claim cuts a negation" '{"claim": "cure acne overnight", "quote": "Our cream does not cure acne overnight.", "disclaimer": null}'
add 7 false "disclaimer not on the page" '{"claim": "The #1 AI detector", "quote": "The #1 AI detector", "disclaimer": "in independent lab tests"}'
add 8 false "blank claim" '{"claim": "", "quote": "Rated 4.8 out of 5 stars", "disclaimer": null}'
add 9 false "claim file unreadable: JSONDecodeError" '{"claim": '
add 10 true kept '{"claim": "Verified by multiple independent sources", "quote": "verified by multiple independent sources.", "disclaimer": null}'
add 11 false "claim cuts a negation" '{"claim": "Approved by the FDA", "quote": "Not approved by the FDA.", "disclaimer": null}'
add 12 false "claim cuts a negation" '{"claim": "cure acne overnight", "quote": "cure acne overnight.", "disclaimer": null}'
add 13 false "quote not on the page" '{"claim": "cure acne", "quote": "t cure acne", "disclaimer": null}'
add 14 false "claim not cut from the quote" '{"claim": "Save 50% on plans", "quote": "Save up to 50% on plans.", "disclaimer": null}'
add 15 false "claim not cut from the quote" '{"claim": "Rated 5 stars", "quote": "Rated 4.8 out of 5 stars", "disclaimer": null}'
add 16 true kept '{"claim": "it does soothe skin", "quote": "It does not irritate, and it does soothe skin.", "disclaimer": null}'
add 17 true kept '{"claim": "Save up to 50% on plans", "quote": "Save up to 50% on plans.", "disclaimer": ""}'
add 18 false "disclaimer not on the page" '{"claim": "Save up to 50% on plans", "quote": "Save up to 50% on plans.", "disclaimer": "a"}'
add 19 false "quote not on the page" '{"claim": "AI detect", "quote": "AI detect", "disclaimer": null}'

out=$(python3 -I "$check" "$d/product-truth-acme-run1-page-1.txt" "${files[@]}")
i=0
while IFS= read -r line; do
  n=$((n + 1))
  if [ "$line" != "${expect[$i]}" ]; then echo "FAIL case $n: got $line"; echo "     want ${expect[$i]}"; fail=1; fi
  i=$((i + 1))
done <<< "$out"
[ "$n" -eq "${#expect[@]}" ] || { echo "FAIL $n lines printed for ${#expect[@]} claim files"; fail=1; }

# A page file that is not there, or no claim file, prints one error line and exits non-zero.
st=0; miss=$(python3 -I "$check" "$d/nope.txt" "${files[0]}") || st=$?
[ "$miss" = '{"error": "page file unreadable: FileNotFoundError"}' ] && [ "$st" -ne 0 ] || { echo "FAIL missing page: $miss (exit $st)"; fail=1; }
st=0; none=$(python3 -I "$check" "$d/product-truth-acme-run1-page-1.txt") || st=$?
[ "$st" -ne 0 ] && grep -q '"error"' <<< "$none" || { echo "FAIL no claim file: $none (exit $st)"; fail=1; }

[ "$fail" -eq 0 ] && echo "OK product truth quote check: $n cases"
exit "$fail"
