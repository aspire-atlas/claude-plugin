# Vetting

Gathers the evidence on a list of creators the team already has, against the brand's own saved
criteria and red lines, so the team can decide on each. Interactive only: a person supplies the list
and makes every decision. It follows `SKILL.md`, **Evidence, no verdicts**: no creator gets a score,
a rank or a call, nothing is preselected or marked recommended for a creator, and the list keeps the
order the team chose. A bold section name is another part of this skill (`SKILL.md`, **Sections**).

## Contents

- [1. Setup](#1-setup)
- [2. The list](#2-the-list)
- [3. Before the run](#3-before-the-run)
- [4. The checks](#4-the-checks)
- [5. The answer](#5-the-answer)
- [6. Decisions saved](#6-decisions-saved)
- [7. Findings](#7-findings)

## 1. Setup

Read brand memory once (`get_brand_context`, `includeSuperseded: true`). Setup is done when
`vetting:criteria` and `vetting:order` are saved and `vetting:safety-scope` and `vetting:hard-rejects` are
saved or declined. A run against a campaign's criteria needs only the order, so the basis comes
first: when setup is not done and a `campaign:*-criteria` is saved, ask "Vet them against what?"
before any V question ({brand}'s own vetting criteria / The {campaign} campaign's criteria, one per
saved campaign, up to two); a campaign the user already named is the answer. A campaign answer asks
only V2 when it is missing and is not asked again in 3. Otherwise ask the missing ones, one per
call, then confirm once: "Save this vetting setup for {brand}? Every teammate's vetting will
use it." Write each as `guideline`, `appliesTo: ["creator-vetting"]`, `provenance: "interview"`.

| # | Question | Options | key, detail body |
| - | -------- | ------- | ---------------- |
| V1 | What should vetting check each creator against for {brand}? One line per thing to check. | Three starters from `brand:summary`, `brand:business-context` and any saved campaign criteria | `vetting:criteria` (`requirement`): one line per criterion |
| V2 | What order should the list show creators in? | The order the list came in (Recommended) / Follower count, high to low / Name, A to Z | `vetting:order` (`preference`): "order: {list, followers or name}" |
| V3 | Which posts should vetting report for brand safety? | Posts Atlas rates above low risk, and posts that hit our red lines (Recommended) / Also alcohol, mild profanity and risky stunts / Our own list (type it) | `vetting:safety-scope` (`requirement`) |
| V4 | What else should vetting report for every creator? (multiSelect) | A paid partnership with a saved competitor in the last 90 days / Paid posts with no disclosure / No posts in the last 60 days | `vetting:hard-rejects` (`requirement`): one check per line |

V3: call `get_brand_instruction` with `agentType: "brand_safety"` first; a saved instruction is
quoted in the question and becomes the first option. The questions name the brand red lines and
saved competitors (**Atlas tools**, Calibration kinds), which already apply. V3 and V4 may be
declined (kind `decline`, same key). The V4 key keeps the name the full Aspire Atlas plugin uses, so
both read one setup; its checks only report and decide nothing about a creator.

## 2. The list

Ask "Where's the list of creators?" Upload a CSV (Recommended) / Paste the handles. A CSV is read
with the `Read` tool; the handle columns are found by header (`instagram`, `tiktok`, `handle`,
`username`, `profile url`, or values that are profile URLs) and the name column for display. Say
what was found ("42 rows: 38 Instagram, 11 TikTok, 3 with no handle"). Then for every source:

- Strip `@`, spaces and URL parts; lowercase. Instagram and TikTok only; other networks are listed
  as not vetted. A bare handle asks the network once for the whole list.
- One row per creator, with each network's channel. The brand's own handles are dropped and named.
  A saved `competitor` handle is shown as "Saved as a competitor" with no other checks.
- At most 100 creators a run; a longer list runs in parts of 100, said up front, one at a time.
- Name the list (the file name or "pasted list") and give it a slug.

## 3. Before the run

1. `search_creators` with a `terms` filter on `username` per network (100 a call) to see which
   creators Atlas holds.
2. One `AskUserQuestion` call with up to three questions:
   - Unless 1 already settled it: "Vet them against what?" {brand}'s vetting criteria (Recommended) /
     The {campaign} campaign's criteria (one per saved `campaign:*-criteria`, up to two).
   - Only when some are missing: "{n} of these creators aren't in Atlas yet. Fetch them?" Fetch them
     (Recommended) (description: "Atlas looks up each account and its recent posts, which may use
     Atlas credits.") / Only vet the ones Atlas holds. This answer is the approval for
     `lookup_creators` on exactly those handles, up to 100 a call, `forceRefresh` off, re-called with
     the same items while an item reads `fetching`, at most 5 reads; then go on with what Atlas
     holds, mark the rest "still being fetched", and give each one's freshness line.
   - "Save the evidence to {brand}'s Atlas insights?" Save (Recommended) / Chat only.

## 4. The checks

Per creator, criteria first, then brand safety. Each result rests on a link with a quoted caption or
transcript line, or a field and its value. Never guess from a bio what the posts show.

1. **Read.** `search_creators` for the account; `search_posts` on the author as **Discovery**, The
   evidence on each candidate, step 2 sets out, adding `analysis.brandSafety`,
   `analysis.commentSentimentBreakdown`, `analysis.transcript` and `analysis.overlayText`.
2. **Criteria.** The criteria map and the statuses exactly as **Discovery**, The evidence on each
   candidate, steps 1 and 3, so a creator shows the same evidence in both flows. Also report, as
   plain facts: followers, posts in the last 30 days, the median views over the posts read (from 5
   posts with a view count), posts that mention the brand, and the contact route Atlas holds.
3. **Brand safety.**
   - Industry categories (adult; arms; crime; death and injury; piracy; hate speech; obscenity and
     profanity; drugs, tobacco and alcohol; spam; terrorism; sensitive social issues;
     misinformation): each post `analysis.brandSafety` rates above low risk, with its category,
     rating and link. Under 3 analyzed posts: No data.
   - Brand red lines: one semantic `search_posts` per `block` or `escalate` rule, `queryText` the
     rule's body, filtered to the creator and the 90 days, limit 5. Each post that hits it is listed
     under that rule. `escalate` also names the primary contact (`user:primary-contact`).
   - V3's scope and the saved brand safety instruction, one line each.
   - V4's checks and competitors: paid partnerships with a saved competitor (its handles and
     `spellingVariants`), and paid-looking posts with no `#ad`, `#sponsored` or paid label, each
     listed with its post. A competitor mention with no paid label is a note.
   - The share of negative comments across analyzed posts, as a figure.
4. **What the team already said.** The creator's `creator:` records (**Atlas tools**, Creator
   keys), shown as the team's own words with their date; every `vetting:lesson-*` record (a status a lesson changed is
   marked "under saved lesson: …"); the newest earlier vetting (`search_insights`, `prefix`
   `creator-vetting-{profile}-`).
5. **What is missing**: an account that could not be resolved, or under 5 posts in 180 days, says so
   and what would fill it. Missing data is never held against a creator.

## 5. The answer

In chat: how many were vetted, up to three points that hold across the list (no creator singled out),
the decision asked of the team, and a numbered list in the saved order, each with handle, network,
each criterion's status and count, the brand-safety posts and rule hits as facts, and what is
missing. Over 20 creators, offer the list as a page (**Page**); cards appear only on request.

## 6. Decisions saved

Straight after the answer:

| # | Question | Options |
| - | -------- | ------- |
| F1 | What's your decision on these {n} creators? Type it by number; your answers are saved to Atlas. | Type my decisions / Decide later (nothing is saved as the team's decision) |
| F2 | Save these notes about creators for future vetting and discovery? (multiSelect, four per call) | One option per note, "@handle: {stance}", the full note in its description. `{stance}` is one of three fixed values from the team's own words: `reject` (the team does not want to work with them), `hold` (not now), `keep` (open to them) |
| F3 | Save this for every future vetting: *"{lesson}"*? (only when a reason says always or never, or repeats across creators) | Save as a vetting lesson (Recommended) / Just these creators |

- F1 is its own write confirmation, because it says so. Save one `feedback` finding per creator the
  user decided on (7) and none for the rest. No option decides for the team.
- F2: each reason the user gave becomes a note in one sentence with the stance and the date, shown
  before saving: `guideline`, key `creator:{ig|tt}-{handle}` (**Atlas tools**, Creator keys),
  statement "@{handle} ({network}): {stance}. {reason}", `detail.body` "stance: {reject, hold or keep}; handle:
  @{handle}; network: {network}; reason: {the user's words}; saved: {YYYY-MM-DD}", `concern`
  `requirement` for `reject` and `keep` (the team's own decision, as the full plugin saves approve and
  reject) and `preference` for `hold`, `appliesTo: ["creator-vetting",
  "creator-discovery"]`. A creator who already has a record gets the supersede confirmation instead.
- F3: `guideline`, key `vetting:lesson-{slug}`, `concern` `preference` when it relaxes a check and
  `requirement` when it tightens one, `appliesTo: ["creator-vetting"]`, the lesson with its `runKey`
  and one evidence line. A correction to a
  brand red line or a competitor is never a lesson: say the rule itself would have to change.
- Skip F2 and F3 when F1 gives no reasons or is "Decide later".

## 7. Findings

On Save: `append_insights`, `runKey` `creator-vetting-{profile}-{YYYY-MM-DD}-{list-slug}`, role
`account_review`, `entityKind` `account`, `entityId` the account's `externalId`. One `action_item`
(`priority` `low`, `detail.findingType` `evidence`) per creator, with `handle`, `network`, `criteria`
(`[{id, status, count, evidence[]}]`), `safety`, `redLineHits[]` and `ruleHits[]` (each `{rule,
postUrl, postedAt, what}`), and `listName`. A `feedback` finding per F1 decision: `went_well`,
`needs_improvement` or `action_item` (`medium`) by the team's word, with `detail.findingType`
`feedback`, `decision` and the user's words verbatim. `idempotencyKey`
`vet-{list-slug}-{entityId}-{findingType}-{YYYYMMDD}`. Nothing in a finding scores or calls the
creator.
