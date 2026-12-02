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

# The page: a paragraph that wraps, a non-breaking space, a list, negations, hedges, a hyphenated word,
# a dash, and a qualifier elsewhere on the page.
printf 'Rated 4.8\xc2\xa0out of 5 stars\nfrom 160 ratings.\n\nThe #1 AI detector, verified by multiple\n   independent sources.\n\nOur cream does not cure acne overnight. Not approved by the FDA.\nIt does not irritate, and it does soothe skin. Save up to 50%% on plans.\nThis may reduce redness. It is not, in our view, a cure for acne.\nThis cream is not in any way clinically proven. A non-toxic formula. Fast \xe2\x80\x94 and gentle.\n\n- Works on every skin type\n\nAccuracy figures apply when the confidence category is high.\n\n## Clinically proven results\n\n1) Works with sensitive skin\n2) Gentle on eyes\n\nOur serum is not\n\xe2\x80\x94 a cure for wrinkles.\nWe never use\n- harsh sulfates in any formula.\n\nSafe for children over 12. Free shipping on orders over 100 dollars.\nKey benefit: Reduces redness in a week.\nNot sold in the U.S. Ships fast.\nSafe for adults, when used as directed. Clinically proven? Not yet.\nMyth: Cures acne overnight. Not included: Lifetime warranty.\nMade in the U.S. from imported materials.\nClinically proven to reduce wrinkles; results vary by skin type. Cures acne\xe2\x80\xa6 in some cases.\nLasts 8 hrs. on average. Great results! in two weeks for some.\n\n**Rated 4.9 out of 5 stars** by [verified buyers](https://shop.example/reviews).\nClinically proven... Results vary.\nIt works (e.g. Removes stains fast.)\nLasts 9 hrs. On most days that is enough.\n\nNot included:\n\n- Lifetime warranty on all parts.\n\n## Myths\n\n- Cures acne overnight forever.\n\n## What it does\n\n- Calms *redness* in a _week_.\n\n## What it does not do\n\n### Skin\n\n- Heals scars in a day.\n\n**Plan limits**\n\n- Unlimited exports for teams.\n\nPricing\n=======\n\nPro plan only:\n\n- Priority support every day.\n\nClinically proven to firm skin*.\n\n*In a study of 12 people.\n\n- Safe for babies over...\n\nGentle. . . Results vary.\n\n*Soothes dry skin in minutes.*\n\n- ![tick](icons/tick(1).svg) Free returns for 30 days.\n\nSee our [guide](https://shop.example/guide_(new)) for more. Ships \\*worldwide\\* today.\n\nRead the [care notes][1] first.\n\n<del>Free forever.</del> Now 5 dollars a month.\n\nWorks for ages <12 and >65 only.\n\n## Extras\n\n- Not included:\n  - Warranty.\n- Ships free to every state.\n\n## Myths again\nCures acne in an hour.\n\nGift sets\n---------\n\n**Myths:**\n\n- Shrinks pores for good.\n\n<del>\nOld price.\n</del>\nNow 9 dollars.\n\n- Features you will not\n  get on Free:\n  - Unlimited words.\n- Ships free to every city.\n\n  - Not included:\n\t- Lifetime support.\n\nNot for\nchildren under 3\n=====\n\n- Gentle on skin.\n\nWe never use:\n- parabens in any formula.\n\n- Plans\n\n  Not included:\n\n  - Free setup.\n- Ships free to every town.\n\n**Free shipping** on every order over **50 dollars**\n\n- Organic cotton.\n\nWe never use:\n- dyes in any shirt.\n- bleach in any shirt.\n\nEvery plan includes:\n- unlimited scans every month.\n\n<ul><li>Free returns for 60 days.</li><li>Ships in one box today.</li></ul>\n\nGreat for skin\n**really soft**\nand smooth.\n\n<p>We never use:</p><ul><li>parabens in all soaps.</li></ul>\n\n<p>Not included:</p><ul><li>Lifetime warranty on all hinges.</li></ul>\n\nFree gifts\n\nGentle on lips.\n\nWe never use:\n\nwax in any balm.\n\n<table><tr><td>Not included:</td><td>Free engraving.</td></tr></table>\n\n<p>Save up to<br>\n50%% on all plans.</p>\n\n<table>\n<tr>\n<td>Not included:</td>\n<td>Free engraving kits.</td>\n</tr>\n</table>\n\nFree from:\n- parabens in every soap.\n\nExcluding:\n- engraving on gift sets.\n\n<table><tr><td>Unlimited</td><td>scans for teams.</td></tr></table>\n\n<table><tr><td>Ships in two days.</td><td>Extra</td></tr></table>\n\n- Free gift wrap\n  **for all orders**\n\nText ends.\n**Rated 4.7 stars**\nby buyers.\n\nTry it free, no card needed. Every plan includes:\n- unlimited exports.\n\nNot included:\n- Warranty card.\n\n<ul><li>Free setup help.</li></ul>\n\nWe never use:\n- tar.\n\n- sulfates in any soap.\n\nNot included:\n- Warranty card.\n\n- Lifetime warranty on all doors.\n\n<table><tr><td><h3>Myths</h3><ul><li>Cures acne by noon.</li></ul></td></tr></table>\n\nFree\xe2\x81\xa4shipping on each box. Cures rashes overnight.\n\n# HTML shapes\n\n<table><tr><td><p>We never use:</p></td><td><p>parabens in shampoo.</p></td></tr></table>\n\n<table><tr><td>Not included:<br></td><td>Free monograms.</td></tr></table>\n\n<table><tr><td><p>Storage</p></td><td><p>Unlimited storage for teams.</p></td></tr></table>\n\nOur plans.\n**Plan caps**\n- Unlimited exports for groups.\n\n- Free returns on boots.\n  **for 30 days**\n\nCures dry lips.\n\nFree-from:\n- parabens in lotion.\n\nEvery plan, except Free, includes:\n- unlimited reports.\n\nExcept on Free:\n- unlimited seats.\n\n<table>\n<tr>\n<td>\n<p>\nWe never use:\n</p>\n</td>\n<td>\n\n<p>parabens in conditioner.</p>\n\n</td>\n</tr>\n</table>\n\n<table><tr><th>We never use:</th></tr><tr><td>parabens in gel.</td></tr></table>\n\n<p>We never use:</p>\n<ul>\n<li>\n<p>parabens in wash.</p>\n</li>\n</ul>\n\n<p>We never use</p><ul><li>parabens in cream.</li></ul>\n\n<div>\n  <p>\n    Ships in\n    three days.\n  </p>\n</div>\n\n<p>Ships in</p>\n<p>four days.</p>\n\n<script>var a = \x27Cures warts.\x27;</script>\n\n<p>No matter the size, every plan includes:</p><ul><li>unlimited audits.</li></ul>\n\n<table><tr><td>Not included:</td><td>Engraving.</td></tr><tr><td>Ships free to every county.</td></tr></table>\n\n- Free returns on hats\n- free shipping on hats\n\n<table><tr><td>Storage</td><td>1 TB</td></tr><tr><td>unlimited scans of hats</td></tr></table>\n\n<table><tr><th>We never use:</th></tr><tr><td>parabens in mud.</td><td>Yes</td></tr><tr><td>sulfates in mud.</td><td>Yes</td></tr></table>\n\n<tr><td>Not included:</td><td>Free etching.</td></tr>\n\n# More shapes\n\n<p>Not included:</p><ul><li><p>Lifetime warranty on lamps.</p></li><li><p>Free engraving on lamps.</p></li></ul>\n\n<table><tr><th>Not included:</th><th>Included:</th></tr><tr><td>engraving on mugs.</td><td>gift wrap on mugs.</td></tr></table>\n\n<ul><li>Not included:</li><li>engraving on pens.</li><li>warranty on pens.</li></ul>\n\n<p><b>Myths about soap</b></p><p>Cures acne by Friday.</p>\n\n<dl><dt>Not included:</dt><dd>Free engraving on rings.</dd></dl>\n\n<p>We never use...</p><ul><li>parabens in bars.</li></ul>\n\n<p>We never use:</p><div><ul><li>parabens in tubs.</li></ul><ul><li>sulfates in tubs.</li></ul></div>\n\n| Feature | Pro |\n|---|---|\n| Unlimited scans for clubs. | Yes |\n\n| We never use: | Note |\n|---|---|\n| parabens in jars. | none |\n\n<div hidden><p>Cures warts fast.</p></div>\n\n<h3>We never use:</h3><ul><li>parabens in pots.</li></ul>\n\n# Last shapes\n\n<p>Safe for toddlers</p><p>over 3 only.</p>\n\n<h3>What is not<br>included:</h3><ul><li>lifetime care plan.</li></ul>\n\n<aside>\n\nFree gifts in May\n\nGentle on hands.\n\n</aside>\n\n<p>We never use:</p>\n<ul>\n  <li>parabens in balm.</li>\n</ul>\n<ul>\n  <li>sulfates in balm.</li>\n</ul>\n\n- \xe2\x9c\x85 Vegan and cruelty free.\n\n<p>Unsuitable for:</p><ul><li>children under 2.</li></ul>\n\n## FAQ\n\n### Waterproof to 5 m?\n\nNot fully.\n\n## \xf0\x9f\x9a\x9a Free shipping over 60 dollars\n\n1. \xe2\x9c\x85 Works offline on every phone\n\n# Signs and tags\n\n- \xe2\x9d\x8c Cures acne in a day.\n\n<ul><li>\xe2\x9c\x97 Free engraving on cups.</li></ul>\n\n- \xf0\x9f\x9a\xab Approved by dermatologists.\n\n- \xe2\x89\xa4 50%% of the price of rivals.\n\n- < 1%% sugar per serving.\n\n<p>&lt; 1%% fat per serving.</p>\n\n- ~ 8 hours of battery.\n\n- \xf0\x9f\x9a\xabApproved for kids.\n\n<p hidden>Not approved.<p>Shipping is free.</p>\n\n<p>Sizes <S>, <M> and <L>.</p>\n<p>Ships today.</p>\n\n<p><s>Old offer.</p><p>Ships tonight.</p>\n\n<div style="display:none">Gone soon.\n\n<p>Ships on Sunday.</p>\n' > "$d/product-truth-acme-run1-page-1.txt"

# Each case: file name, expected keep, expected why, then the claim JSON.
fail=0 n=0 files=() expect=()
# A fifth field is the expected `under` (the heading path and list label), empty when left out.
add() { printf '%s' "$4" > "$d/product-truth-acme-run1-claim-$1.json"; files+=("$d/product-truth-acme-run1-claim-$1.json"); expect+=("{\"file\": \"product-truth-acme-run1-claim-$1.json\", \"keep\": $2, \"why\": \"$3\", \"under\": \"${5:-}\"}"); }
add 1 true kept '{"claim": "Rated 4.8 out of 5 stars from 160 ratings", "quote": "Rated 4.8 out of 5 stars from 160 ratings.", "disclaimer": null}'
add 2 true kept '{"claim": "The #1 AI detector, verified by multiple independent sources", "quote": "The #1 AI detector, verified by multiple independent sources.", "disclaimer": "when the confidence category is high"}'
add 3 false "blank quote" '{"claim": "Rated 4.8", "quote": "  \t ", "disclaimer": null}'
add 4 false "quote not on the page" '{"claim": "Never wrong", "quote": "Never wrong, ever.", "disclaimer": null}'
add 5 false "claim not cut from the quote" '{"claim": "The most accurate AI detector", "quote": "The #1 AI detector, verified by multiple independent sources.", "disclaimer": null}'
add 6 false "claim does not start a sentence" '{"claim": "cure acne overnight", "quote": "Our cream does not cure acne overnight.", "disclaimer": null}'
add 7 false "disclaimer not on the page" '{"claim": "The #1 AI detector, verified by multiple independent sources", "quote": "The #1 AI detector, verified by multiple independent sources.", "disclaimer": "in independent lab tests"}'
add 8 false "blank claim" '{"claim": "", "quote": "Rated 4.8 out of 5 stars", "disclaimer": null}'
add 9 false "claim file unreadable: JSONDecodeError" '{"claim": '
add 10 false "claim does not start a sentence" '{"claim": "Verified by multiple independent sources", "quote": "verified by multiple independent sources.", "disclaimer": null}'
add 11 false "claim does not start a sentence" '{"claim": "Approved by the FDA", "quote": "Not approved by the FDA.", "disclaimer": null}'
add 12 false "claim does not start a sentence" '{"claim": "cure acne overnight", "quote": "cure acne overnight.", "disclaimer": null}'
add 13 false "quote not on the page" '{"claim": "cure acne", "quote": "t cure acne", "disclaimer": null}'
add 14 false "claim not cut from the quote" '{"claim": "Save 50% on plans", "quote": "Save up to 50% on plans.", "disclaimer": null}'
add 15 false "claim not cut from the quote" '{"claim": "Rated 5 stars", "quote": "Rated 4.8 out of 5 stars", "disclaimer": null}'
add 16 false "claim does not start a sentence" '{"claim": "it does soothe skin", "quote": "It does not irritate, and it does soothe skin.", "disclaimer": null}'
add 17 true kept '{"claim": "Save up to 50% on plans", "quote": "Save up to 50% on plans.", "disclaimer": ""}'
add 18 false "disclaimer not on the page" '{"claim": "Save up to 50% on plans", "quote": "Save up to 50% on plans.", "disclaimer": "a"}'
add 19 false "quote not on the page" '{"claim": "AI detect", "quote": "AI detect", "disclaimer": null}'
add 20 false "claim does not start a sentence" '{"claim": "50% on plans", "quote": "50% on plans.", "disclaimer": null}'
add 21 false "claim does not start a sentence" '{"claim": "5 stars", "quote": "5 stars", "disclaimer": null}'
add 22 false "claim does not start a sentence" '{"claim": "reduce redness", "quote": "reduce redness.", "disclaimer": null}'
add 23 false "claim does not start a sentence" '{"claim": "clinically proven", "quote": "clinically proven.", "disclaimer": null}'
add 24 false "quote not on the page" '{"claim": "toxic formula", "quote": "toxic formula.", "disclaimer": null}'
add 25 false "claim does not start a sentence" '{"claim": "a cure for acne", "quote": "a cure for acne.", "disclaimer": null}'
add 26 true kept '{"claim": "Fast and gentle", "quote": "Fast — and gentle.", "disclaimer": null}'
add 27 true kept '{"claim": "Works on every skin type", "quote": "Works on every skin type", "disclaimer": null}'
add 28 true kept '{"claim": "This may reduce redness", "quote": "This may reduce redness.", "disclaimer": null}'
add 29 false "claim does not end a clause" '{"claim": "Our cream does not cure acne", "quote": "Our cream does not cure acne overnight.", "disclaimer": null}'
add 30 true kept '{"claim": "Clinically proven results", "quote": "Clinically proven results", "disclaimer": null}' 'Clinically proven results'
add 31 true kept '{"claim": "Works with sensitive skin", "quote": "Works with sensitive skin", "disclaimer": null}' 'Clinically proven results'
add 32 true kept '{"claim": "Gentle on eyes", "quote": "Gentle on eyes", "disclaimer": null}' 'Clinically proven results'
add 33 false "claim does not start a sentence" '{"claim": "a cure for wrinkles", "quote": "a cure for wrinkles.", "disclaimer": null}'
add 34 false "claim does not start a sentence" '{"claim": "harsh sulfates in any formula", "quote": "harsh sulfates in any formula.", "disclaimer": null}'
add 35 false "claim does not end a clause" '{"claim": "Safe for children", "quote": "Safe for children over 12.", "disclaimer": null}'
add 36 false "claim does not end a clause" '{"claim": "Free shipping", "quote": "Free shipping on orders over 100 dollars.", "disclaimer": null}'
add 37 false "claim does not start a sentence" '{"claim": "Reduces redness in a week", "quote": "Reduces redness in a week.", "disclaimer": null}'
add 38 false "claim does not start a sentence" '{"claim": "Ships fast", "quote": "Ships fast.", "disclaimer": null}'
add 39 true kept '{"claim": "Safe for children over 12", "quote": "Safe for children over 12.", "disclaimer": null}' 'Clinically proven results'
add 40 false "claim does not end a clause" '{"claim": "Safe for adults", "quote": "Safe for adults, when used as directed.", "disclaimer": null}'
add 41 false "claim does not end a clause" '{"claim": "Clinically proven", "quote": "Clinically proven?", "disclaimer": null}'
add 42 false "claim does not start a sentence" '{"claim": "Cures acne overnight", "quote": "Cures acne overnight.", "disclaimer": null}'
add 43 false "claim does not start a sentence" '{"claim": "Lifetime warranty", "quote": "Lifetime warranty.", "disclaimer": null}'
add 44 true kept '{"claim": "Safe for adults, when used as directed", "quote": "Safe for adults, when used as directed.", "disclaimer": null}' 'Clinically proven results'
add 45 false "claim does not end a clause" '{"claim": "Made in the U.S.", "quote": "Made in the U.S.", "disclaimer": null}'
add 46 false "claim does not end a clause" '{"claim": "Clinically proven to reduce wrinkles", "quote": "Clinically proven to reduce wrinkles;", "disclaimer": null}'
add 47 false "claim does not end a clause" '{"claim": "Cures acne", "quote": "Cures acne\u2026", "disclaimer": null}'
add 48 true kept '{"claim": "Made in the U.S. from imported materials", "quote": "Made in the U.S. from imported materials.", "disclaimer": null}' 'Clinically proven results'
add 49 false "claim does not end a clause" '{"claim": "Lasts 8 hrs.", "quote": "Lasts 8 hrs.", "disclaimer": null}'
add 50 false "claim does not end a clause" '{"claim": "Great results!", "quote": "Great results!", "disclaimer": null}'
add 51 false "claim does not start a sentence" '{"claim": "on average", "quote": "on average.", "disclaimer": null}'
add 52 true kept '{"claim": "Lasts 8 hrs. on average", "quote": "Lasts 8 hrs. on average.", "disclaimer": null}' 'Clinically proven results'
add 53 true kept '{"claim": "Rated 4.9 out of 5 stars by verified buyers", "quote": "**Rated 4.9 out of 5 stars** by [verified buyers](https://shop.example/reviews).", "disclaimer": null}' 'Clinically proven results'
add 54 true kept '{"claim": "Rated 4.9 out of 5 stars by verified buyers", "quote": "Rated 4.9 out of 5 stars by verified buyers.", "disclaimer": null}' 'Clinically proven results'
add 55 false "claim does not end a clause" '{"claim": "Clinically proven", "quote": "Clinically proven...", "disclaimer": null}'
add 56 false "claim does not start a sentence" '{"claim": "Removes stains fast", "quote": "Removes stains fast.", "disclaimer": null}'
add 57 false "claim does not end a clause" '{"claim": "Lasts 9 hrs.", "quote": "Lasts 9 hrs.", "disclaimer": null}'
add 58 true kept '{"claim": "Lifetime warranty on all parts", "quote": "Lifetime warranty on all parts.", "disclaimer": null}' 'Clinically proven results | Not included:'
add 59 true kept '{"claim": "Cures acne overnight forever", "quote": "Cures acne overnight forever.", "disclaimer": null}' 'Myths'
add 60 true kept '{"claim": "Calms redness in a week", "quote": "Calms *redness* in a _week_.", "disclaimer": null}' 'What it does'
add 61 true kept '{"claim": "Heals scars in a day", "quote": "Heals scars in a day.", "disclaimer": null}' 'What it does not do > Skin'
add 62 true kept '{"claim": "Unlimited exports for teams", "quote": "Unlimited exports for teams.", "disclaimer": null}' 'What it does not do > Skin > Plan limits'
add 63 true kept '{"claim": "Priority support every day", "quote": "Priority support every day.", "disclaimer": null}' 'Pricing | Pro plan only:'
add 64 false "claim not cut from the quote" '{"claim": "Clinically proven to firm skin", "quote": "Clinically proven to firm skin*.", "disclaimer": null}'
add 65 false "claim does not end a clause" '{"claim": "Safe for babies over", "quote": "Safe for babies over...", "disclaimer": null}'
add 66 false "claim does not end a clause" '{"claim": "Gentle", "quote": "Gentle.", "disclaimer": null}'
add 67 true kept '{"claim": "Soothes dry skin in minutes", "quote": "*Soothes dry skin in minutes.*", "disclaimer": null}' 'Pricing'
add 68 true kept '{"claim": "Free returns for 30 days", "quote": "Free returns for 30 days.", "disclaimer": null}' 'Pricing'
add 69 true kept '{"claim": "Ships \\*worldwide\\* today", "quote": "Ships \\*worldwide\\* today.", "disclaimer": null}' 'Pricing'
add 70 true kept '{"claim": "See our guide for more", "quote": "See our [guide](https://shop.example/guide_(new)) for more.", "disclaimer": null}' 'Pricing'
add 71 true kept '{"claim": "Read the care notes first", "quote": "Read the [care notes][1] first.", "disclaimer": null}' 'Pricing'
add 72 false "quote not on the page" '{"claim": "Free forever", "quote": "Free forever.", "disclaimer": null}'
add 73 true kept '{"claim": "Now 5 dollars a month", "quote": "Now 5 dollars a month.", "disclaimer": null}' 'Pricing'
add 74 true kept '{"claim": "Works for ages <12 and >65 only", "quote": "Works for ages <12 and >65 only.", "disclaimer": null}' 'Pricing'
add 75 true kept '{"claim": "Warranty", "quote": "Warranty.", "disclaimer": null}' 'Pricing > Extras | Not included:'
add 76 true kept '{"claim": "Ships free to every state", "quote": "Ships free to every state.", "disclaimer": null}' 'Pricing > Extras'
add 77 true kept '{"claim": "Cures acne in an hour", "quote": "Cures acne in an hour.", "disclaimer": null}' 'Pricing > Myths again'
add 78 true kept '{"claim": "Gift sets", "quote": "Gift sets", "disclaimer": null}' 'Pricing'
add 79 true kept '{"claim": "Shrinks pores for good", "quote": "Shrinks pores for good.", "disclaimer": null}' 'Pricing > Gift sets | Myths:'
add 80 false "quote not on the page" '{"claim": "Old price", "quote": "Old price.", "disclaimer": null}'
add 81 true kept '{"claim": "Now 9 dollars", "quote": "Now 9 dollars.", "disclaimer": null}' 'Pricing > Gift sets'
add 82 true kept '{"claim": "Ships free to every city", "quote": "Ships free to every city.", "disclaimer": null}' 'Pricing > Gift sets'
add 83 true kept '{"claim": "Unlimited words", "quote": "Unlimited words.", "disclaimer": null}' 'Pricing > Gift sets | Features you will not get on Free:'
add 84 true kept '{"claim": "Lifetime support", "quote": "Lifetime support.", "disclaimer": null}' 'Pricing > Gift sets | Not included:'
add 85 true kept '{"claim": "Gentle on skin", "quote": "Gentle on skin.", "disclaimer": null}' 'Not for children under 3'
add 86 false "claim does not start a sentence" '{"claim": "parabens in any formula", "quote": "parabens in any formula.", "disclaimer": null}'
add 87 true kept '{"claim": "Not for children under 3", "quote": "Not for children under 3", "disclaimer": null}'
add 88 true kept '{"claim": "Ships free to every town", "quote": "Ships free to every town.", "disclaimer": null}' 'Not for children under 3'
add 89 true kept '{"claim": "Free setup", "quote": "Free setup.", "disclaimer": null}' 'Not for children under 3 | Not included:'
add 90 true kept '{"claim": "Free shipping on every order over 50 dollars", "quote": "**Free shipping** on every order over **50 dollars**", "disclaimer": null}' 'Not for children under 3'
add 91 true kept '{"claim": "Organic cotton", "quote": "Organic cotton.", "disclaimer": null}' 'Not for children under 3'
add 92 false "claim does not start a sentence" '{"claim": "dyes in any shirt", "quote": "dyes in any shirt.", "disclaimer": null}'
add 93 false "claim does not start a sentence" '{"claim": "bleach in any shirt", "quote": "bleach in any shirt.", "disclaimer": null}'
add 94 true kept '{"claim": "unlimited scans every month", "quote": "unlimited scans every month.", "disclaimer": null}' 'Not for children under 3 | Every plan includes:'
add 95 true kept '{"claim": "Free returns for 60 days", "quote": "Free returns for 60 days.", "disclaimer": null}' 'Not for children under 3'
add 96 true kept '{"claim": "Ships in one box today", "quote": "Ships in one box today.", "disclaimer": null}' 'Not for children under 3'
add 97 true kept '{"claim": "Great for skin really soft and smooth", "quote": "Great for skin really soft and smooth.", "disclaimer": null}' 'Not for children under 3'
add 98 false "claim does not start a sentence" '{"claim": "parabens in all soaps", "quote": "parabens in all soaps.", "disclaimer": null}'
add 99 true kept '{"claim": "Lifetime warranty on all hinges", "quote": "Lifetime warranty on all hinges.", "disclaimer": null}' 'Not for children under 3 | Not included:'
add 100 false "claim runs across two paragraphs or items" '{"claim": "Free gifts Gentle on lips", "quote": "Free gifts Gentle on lips.", "disclaimer": null}'
add 101 false "claim does not start a sentence" '{"claim": "wax in any balm", "quote": "wax in any balm.", "disclaimer": null}'
add 102 false "claim does not start a sentence" '{"claim": "Free engraving", "quote": "Free engraving.", "disclaimer": null}'
add 103 false "claim does not start a sentence" '{"claim": "50% on all plans", "quote": "50% on all plans.", "disclaimer": null}'
add 104 false "claim does not start a sentence" '{"claim": "Free engraving kits", "quote": "Free engraving kits.", "disclaimer": null}'
add 105 false "claim does not start a sentence" '{"claim": "parabens in every soap", "quote": "parabens in every soap.", "disclaimer": null}'
add 106 false "claim does not start a sentence" '{"claim": "engraving on gift sets", "quote": "engraving on gift sets.", "disclaimer": null}'
add 107 false "quote not on the page" '{"claim": "Unlimited scans for teams", "quote": "Unlimited scans for teams.", "disclaimer": null}'
add 108 true kept '{"claim": "Ships in two days", "quote": "Ships in two days.", "disclaimer": null}' 'Not for children under 3'
add 109 true kept '{"claim": "Free gift wrap for all orders", "quote": "Free gift wrap **for all orders**", "disclaimer": null}' 'Not for children under 3'
add 110 true kept '{"claim": "Rated 4.7 stars by buyers", "quote": "**Rated 4.7 stars** by buyers.", "disclaimer": null}' 'Not for children under 3'
add 111 true kept '{"claim": "unlimited exports", "quote": "unlimited exports.", "disclaimer": null}' 'Not for children under 3 | Try it free, no card needed. Every plan includes:'
add 112 true kept '{"claim": "Free setup help", "quote": "Free setup help.", "disclaimer": null}' 'Not for children under 3'
add 113 false "claim does not start a sentence" '{"claim": "sulfates in any soap", "quote": "sulfates in any soap.", "disclaimer": null}'
add 114 true kept '{"claim": "Lifetime warranty on all doors", "quote": "Lifetime warranty on all doors.", "disclaimer": null}' 'Not for children under 3 | Not included:'
add 115 true kept '{"claim": "Cures acne by noon", "quote": "Cures acne by noon.", "disclaimer": null}' 'Not for children under 3 > Myths'
add 116 true kept '{"claim": "Cures rashes overnight", "quote": "Cures rashes overnight.", "disclaimer": null}' 'Not for children under 3 > Myths'
add 117 false "claim does not start a sentence" '{"claim": "parabens in shampoo", "quote": "parabens in shampoo.", "disclaimer": null}'
add 118 false "claim does not start a sentence" '{"claim": "Free monograms", "quote": "Free monograms.", "disclaimer": null}'
add 119 false "claim does not start a sentence" '{"claim": "Unlimited storage for teams", "quote": "Unlimited storage for teams.", "disclaimer": null}'
add 120 true kept '{"claim": "Unlimited exports for groups", "quote": "Unlimited exports for groups.", "disclaimer": null}' 'HTML shapes > Plan caps'
add 121 true kept '{"claim": "Cures dry lips", "quote": "Cures dry lips.", "disclaimer": null}' 'HTML shapes > Plan caps'
add 122 false "claim does not start a sentence" '{"claim": "parabens in lotion", "quote": "parabens in lotion.", "disclaimer": null}'
add 123 true kept '{"claim": "unlimited reports", "quote": "unlimited reports.", "disclaimer": null}' 'HTML shapes > Plan caps | Every plan, except Free, includes:'
add 124 false "claim does not start a sentence" '{"claim": "unlimited seats", "quote": "unlimited seats.", "disclaimer": null}'
add 125 false "claim does not start a sentence" '{"claim": "parabens in conditioner", "quote": "parabens in conditioner.", "disclaimer": null}'
add 126 false "claim does not start a sentence" '{"claim": "parabens in gel", "quote": "parabens in gel.", "disclaimer": null}'
add 127 false "claim does not start a sentence" '{"claim": "parabens in wash", "quote": "parabens in wash.", "disclaimer": null}'
add 128 false "claim does not start a sentence" '{"claim": "parabens in cream", "quote": "parabens in cream.", "disclaimer": null}'
add 129 true kept '{"claim": "Ships in three days", "quote": "Ships in three days.", "disclaimer": null}' 'HTML shapes > Plan caps'
add 130 true kept '{"claim": "Ships in four days", "quote": "Ships in four days.", "disclaimer": null}' 'HTML shapes > Plan caps'
add 131 false "quote not on the page" '{"claim": "Cures warts", "quote": "Cures warts.", "disclaimer": null}'
add 132 true kept '{"claim": "unlimited audits", "quote": "unlimited audits.", "disclaimer": null}' 'HTML shapes > Plan caps | No matter the size, every plan includes:'
add 133 true kept '{"claim": "Ships free to every county", "quote": "Ships free to every county.", "disclaimer": null}' 'HTML shapes > Plan caps | Not included:'
add 134 true kept '{"claim": "free shipping on hats", "quote": "free shipping on hats", "disclaimer": null}' 'HTML shapes > Plan caps'
add 135 true kept '{"claim": "unlimited scans of hats", "quote": "unlimited scans of hats", "disclaimer": null}' 'HTML shapes > Plan caps'
add 136 false "claim does not start a sentence" '{"claim": "sulfates in mud", "quote": "sulfates in mud.", "disclaimer": null}'
add 137 false "claim does not start a sentence" '{"claim": "Free etching", "quote": "Free etching.", "disclaimer": null}'
add 138 true kept '{"claim": "Free engraving on lamps", "quote": "Free engraving on lamps.", "disclaimer": null}' 'More shapes | Not included:'
add 139 false "claim does not start a sentence" '{"claim": "engraving on mugs", "quote": "engraving on mugs.", "disclaimer": null}'
add 140 false "claim does not start a sentence" '{"claim": "warranty on pens", "quote": "warranty on pens.", "disclaimer": null}'
add 141 true kept '{"claim": "Cures acne by Friday", "quote": "Cures acne by Friday.", "disclaimer": null}' 'More shapes > Myths about soap'
add 142 false "claim does not start a sentence" '{"claim": "Free engraving on rings", "quote": "Free engraving on rings.", "disclaimer": null}'
add 143 false "claim does not start a sentence" '{"claim": "parabens in bars", "quote": "parabens in bars.", "disclaimer": null}'
add 144 false "claim does not start a sentence" '{"claim": "sulfates in tubs", "quote": "sulfates in tubs.", "disclaimer": null}'
add 145 true kept '{"claim": "Unlimited scans for clubs", "quote": "Unlimited scans for clubs.", "disclaimer": null}' 'More shapes > Myths about soap'
add 146 false "claim does not start a sentence" '{"claim": "parabens in jars", "quote": "parabens in jars.", "disclaimer": null}'
add 147 false "quote not on the page" '{"claim": "Cures warts fast", "quote": "Cures warts fast.", "disclaimer": null}'
add 148 false "claim does not start a sentence" '{"claim": "parabens in pots", "quote": "parabens in pots.", "disclaimer": null}'
add 149 false "claim does not end a clause" '{"claim": "Safe for toddlers", "quote": "Safe for toddlers", "disclaimer": null}'
add 150 false "claim does not start a sentence" '{"claim": "lifetime care plan", "quote": "lifetime care plan.", "disclaimer": null}'
add 151 false "claim runs across two paragraphs or items" '{"claim": "Free gifts in May Gentle on hands", "quote": "Free gifts in May Gentle on hands.", "disclaimer": null}'
add 152 false "claim does not start a sentence" '{"claim": "sulfates in balm", "quote": "sulfates in balm.", "disclaimer": null}'
add 153 true kept '{"claim": "Vegan and cruelty free", "quote": "Vegan and cruelty free.", "disclaimer": null}' 'Last shapes > What is not included:'
add 154 false "claim does not start a sentence" '{"claim": "children under 2", "quote": "children under 2.", "disclaimer": null}'
add 155 false "claim does not end a clause" '{"claim": "Waterproof to 5 m", "quote": "Waterproof to 5 m?", "disclaimer": null}'
add 156 true kept '{"claim": "Free shipping over 60 dollars", "quote": "Free shipping over 60 dollars", "disclaimer": null}' 'Last shapes > 🚚 Free shipping over 60 dollars'
add 157 true kept '{"claim": "Works offline on every phone", "quote": "Works offline on every phone", "disclaimer": null}' 'Last shapes > 🚚 Free shipping over 60 dollars'
add 158 false "claim does not start a sentence" '{"claim": "Cures acne in a day", "quote": "Cures acne in a day.", "disclaimer": null}'
add 159 false "claim does not start a sentence" '{"claim": "Free engraving on cups", "quote": "Free engraving on cups.", "disclaimer": null}'
add 160 false "claim does not start a sentence" '{"claim": "Approved by dermatologists", "quote": "Approved by dermatologists.", "disclaimer": null}'
add 161 false "claim does not start a sentence" '{"claim": "50% of the price of rivals", "quote": "50% of the price of rivals.", "disclaimer": null}'
add 162 false "claim does not start a sentence" '{"claim": "1% sugar per serving", "quote": "1% sugar per serving.", "disclaimer": null}'
add 163 false "claim does not start a sentence" '{"claim": "1% fat per serving", "quote": "1% fat per serving.", "disclaimer": null}'
add 164 false "claim does not start a sentence" '{"claim": "8 hours of battery", "quote": "8 hours of battery.", "disclaimer": null}'
add 165 false "quote not on the page" '{"claim": "Approved for kids", "quote": "Approved for kids.", "disclaimer": null}'
add 166 true kept '{"claim": "Shipping is free", "quote": "Shipping is free.", "disclaimer": null}' 'Signs and tags'
add 167 true kept '{"claim": "Ships today", "quote": "Ships today.", "disclaimer": null}' 'Signs and tags'
add 168 true kept '{"claim": "Ships tonight", "quote": "Ships tonight.", "disclaimer": null}' 'Signs and tags'
add 169 true kept '{"claim": "Ships on Sunday", "quote": "Ships on Sunday.", "disclaimer": null}' 'Signs and tags'
add 170 false "quote not on the page" '{"claim": "Gone soon", "quote": "Gone soon.", "disclaimer": null}'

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
