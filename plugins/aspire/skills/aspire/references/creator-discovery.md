# Creator discovery reference

Shared by the `atlas-creator-discovery` agent and the **Creator discovery** section of SKILL.md.
Holds the setup interview, the campaign calibrations, the tier model, scoring, the pool state
machine, the page structure, delivery, and the rules for scheduled (unattended) runs.

The main thread's part of this flow, moved from `SKILL.md` (only pointers changed). A bold section name
in it (**Readouts**, **Guardrails**, Phase 5) is found through `SKILL.md`'s **Sections** index.

## Contents

- [Creator discovery (standing creator shortlist per campaign)](#creator-discovery-standing-creator-shortlist-per-campaign)
- [Why the discovery agent exists](#why-the-discovery-agent-exists)
- [Setup: the interview is generated, not fixed](#setup-the-interview-is-generated-not-fixed)
- [The pool](#the-pool)
- [Tiers: where candidates come from, and in what order](#tiers-where-candidates-come-from-and-in-what-order)
- [Scoring](#scoring)
- [The findings behind the shortlist](#the-findings-behind-the-shortlist)
- [State written to Atlas](#state-written-to-atlas)
- [The living page](#the-living-page)
- [Decisions](#decisions)
- [Delivery](#delivery)
- [Jobs and task names](#jobs-and-task-names)
- [Main thread: setup, run, and schedule](#main-thread-setup-run-and-schedule)
- [Scheduled (unattended) runs](#scheduled-unattended-runs)
- [Creator-ads mode (CAS campaigns)](#creator-ads-mode-cas-campaigns)
- [Atlas quirks that apply here](#atlas-quirks-that-apply-here)

## Creator discovery (standing creator shortlist per campaign)

Trigger when the user asks to find creators for a campaign, refill or review a shortlist, ask who
to add, or schedule any of that. Requires a brand profile; linked channels help but are not
required. Keeps a pool of undecided candidates at a saved target (default 50) for one named
campaign; it is not the creator brief. Before anything, read this file
(**Setup**, **Decisions**, **Jobs and task names**, **Main thread: setup, run, and schedule**) and
follow it.

### Setup

Skip to **Run** when the five `campaign:{slug}-*` keys exist; otherwise S1, 3 to 5 generated
questions, S7 to S9, then one batch confirmation before writing. S8 and S9 are the standing
approvals to deliver and to run discovery unattended.

### Run

Ask the run question, then launch `atlas-creator-discovery` (run mode `interactive`, `job`
`discover` or `view`, campaign slug, `recipient`). Relay the summary, page link, numbered range,
the top new candidates by name, and the agent's `Folded:` list when there is one, in text (cards
only on request). Recording decisions stays in the main thread:
one confirmation naming the rejected handles, then `append_insights`. Ask every question exactly
as worded in the reference, at most four per call (**Guardrails**); the batch and decision
confirmations confirm writes, S8 sends.

### Schedule (two schedules, one pass)

Never for a CAS campaign (`type: creator-ads`); offer the CAS weekly call instead. Otherwise offer
"Set up the recurring discovery now?" and follow **Readouts**, Schedule. This is the only flow
that may start discovery work on a schedule, and only under the `campaign:{slug}-cadence` record
the user saved. Unattended runs never ask questions and never record a verdict; with setup
incomplete they publish a "setup needed" card and stop.

## Why the discovery agent exists

The creator brief plans one week and sources creators for it. Creator discovery is the layer under
that: a standing pool of candidates for a named campaign, kept full over time. Each run adds
creators nobody has seen yet, re-scores the ones already in the pool, and publishes one
living shortlist. The user works through it in chat; decisions free slots; the next run
refills them. Nothing about the pool lives in a session, so a teammate or a scheduled run
picks up exactly where the last one left off.

One discovery configuration per campaign. A profile may run several campaigns at once; every key,
`runKey`, and page is namespaced by the campaign slug.

## Setup: the interview is generated, not fixed

Only the spine below is fixed. The refinement questions are written at setup time from the
user's campaign description plus the brand's existing calibrations, so the discovery agent asks about
this campaign rather than a generic creator search.

Before asking anything, call `search_calibrations` (no filter, limit 100 per page, paged to the end,
`includeSuperseded: true`) and skip any question whose key is already occupied.

| # | Question (via `AskUserQuestion`) | Options | kind | key | detail |
| - | -------------------------------- | ------- | ---- | --- | ------ |
| S1 | What is the campaign? Describe it in your own words. | Three starters drawn from `brand:summary` and `brand:business-context` (for example "Awareness push for {product}", "Customer proof and case studies", "Launch moment for {product}"); the free text field carries the real answer | `brand_fact` | `campaign:{slug}-brief` | `{section: "business_context", body: "<the user's description, verbatim, plus the campaign window if given>"}` |
| S2-S6 | **Generated.** 3 to 5 refinement questions, written from the S1 answer and the brand's calibrations. | Each carries 2 to 4 prepared options inferred from the brief and the brand context | `guideline` | `campaign:{slug}-criteria` | `{concern: "requirement", appliesTo: ["creator-discovery", "{slug}"], body: "<one line per answered dimension>"}` |
| S7 | How many candidates should the shortlist hold? | 1) 50 (Recommended); 2) 25; 3) 100 | `guideline` | `campaign:{slug}-pool` | `{concern: "ceiling", appliesTo: ["creator-discovery", "{slug}"], body: "pool target <n> undecided candidates"}` |
| S8 | Where should each run land? (multiSelect) | 1) Published page + chat summary (always on); 2) Slack channel (type the channel); 3) Email (type the recipients) | `policy` | `campaign:{slug}-routing` | `{area: "routing", body: "page; slack:#channel; email:a@x.com,b@x.com"}` |
| S9 | How often should the discovery agent run? | 1) Discovery weekly, shortlist weekly (Recommended); 2) Discovery daily, shortlist daily; 3) Discovery daily, shortlist weekly; 4) I'll set them (type them) | `policy` | `campaign:{slug}-cadence` | `{area: "cadence", cadence: "<discovery>+<shortlist>", body: "discovery <daily\|weekly HH:MM>, shortlist <daily\|weekly DAY HH:MM>, <IANA timezone>"}` |

**Writing the generated questions (S2 to S6).** Cover these dimensions, in this order, and
skip any the S1 answer already settles. Never ask more than five.

1. **Who the creators are** — the archetype and the audience they reach, expressed in the
   campaign's own terms. Options come from the brief and `brand:summary`.
2. **Networks** — Instagram, TikTok, or both. Only those two are searchable in Atlas.
   Always ask; never infer it from which channels the brand has linked, because discovery is
   not limited to linked channels.
3. **Size band** — follower range, framed as a trade-off (reach vs. engagement rate vs.
   cost), with bands that suit the archetype rather than fixed numbers.
4. **Geography and language** — market fit, when the brief implies a market at all.
5. **Content and hard exclusions** — formats the campaign needs, and who is disqualified.
   Always fold in the brand's existing `competitor` records and brand red lines (**Atlas tools**, Calibration kinds) as a stated default ("competitors already recorded are excluded"), so the user only has to add to it.

Rules:

- One `AskUserQuestion` per question, in order, never plain text. The tool adds its own free
  text field; never add "Other" or "Skip".
- S8 doubles as the **standing approval to deliver**. Say so in the confirmation: "Scheduled
  runs will post to {channel} and email {recipients} without asking each time." The page and
  chat summary always ship and need no destination.
- S9 doubles as the **standing approval to run discovery unattended**. Say so plainly:
  "Scheduled runs will search Atlas and the creator marketplace on their own to keep the
  shortlist full." A campaign with no cadence record never runs discovery unattended.
- Confirm the batch once before writing, then write all five records.
- Derive `{slug}` from the campaign name: lowercase, hyphenated, no dates. Show it once so the
  user can recognize it later; never ask them to invent it.
- An interactive run's reader and save choice go on `lastrun:creator-discovery-{slug}`
  (**Orchestration contract**, **2**, Saved answers).
- A teammate re-running setup sees the saved answers and is offered "Keep as saved
  (Recommended)" / "Change" per item. Changes go through `supersede_calibration` with its own
  confirmation.

## The pool

The pool is the set of candidates **awaiting a decision**. Its target size is S7 (default 50).

| State | Meaning | Occupies a slot? |
| ----- | ------- | ---------------- |
| `undecided` | Surfaced, scored, on the shortlist page, nobody has ruled on it | Yes |
| `accepted` | The user kept it; it moves to the active list at the top of the page | No |
| `rejected` | The user dropped it; it never appears again | No |

Any decision frees a slot, so a run fills back to the target with candidates nobody has seen.
A rejected creator is never re-surfaced, on any later run, by any source — the dedupe set is
every entity id ever written for this campaign, not just the current pool. Only a person can
bring one back, and only straight onto the active list (**Added by the team** below).

**Added by the team.** A person can add a creator from a creator card (SKILL.md, **Creator card
actions**). These carry `tier` `manual` and `source` `creator card`.

- Accepted from the card: a `went_well` verdict, shown in the active list like any other.
- Added as a candidate (`action_item`, undecided): the shortlist shows them in their own
  group, **Added by the team**, before tier 1, because a person chose them. The next run
  scores them like any other undecided candidate and never drops them for being unscored.
  Until then they have no `fitScore`: no `score`, a "Not scored yet" line in `details`, and
  they sort after the scored ones in their group. They are numbered with everyone else.
- A candidate the campaign already rejected cannot be added as a candidate, only accepted.

## Tiers: where candidates come from, and in what order

The shortlist is sorted by tier first, then by fit score inside the tier. Tier is provenance,
not quality: a tier 4 creator can outscore a tier 1 one and still sort below it, because the
brand's own history is the stronger signal.

| Tier | Who | How to find them |
| ---- | --- | ---------------- |
| 1 | Creators the brand has worked with | The brand's partnership content: `search_posts` with the explicit `asProfileId` and `partnership: {"contentTypes": ["BRANDED_CONTENT", "COLLAB_POST", "AFFILIATE", "PRODUCT"]}` (**Partnership content**), plus the brand's own posts that tag another account. Union with every `partner` calibration. Without the Profile's Meta Business and Instagram links, tier 1 is the `partner` records and the brand's own posts that tag another account, and the summary says so. |
| 2 | Creators who have posted about the brand | `search_posts` where `match_phrase` on `text` names the brand, `instagram.hashtags` holds a brand handle, or a brand handle is tagged or mentioned (the `nested` clause on `instagram.mentions` or `tiktok.mentions` in **Atlas search**), minus everything already in tier 1. Recency-weighted: a mention in the campaign window outranks a two-year-old one. |
| 3 | Lookalikes of what's working | Creators who resemble the brand's best-performing creators, per **Lookalike seeds** below. |
| 4 | New creators already indexed in Atlas | `search_creators` filtered on the saved criteria (network, follower range, country, verification), then `search_posts` per shortlisted handle for topic evidence. |
| 5 | New creators from outside the index | `search_creator_marketplace` against the criteria (one call per keyword, `networks` = the campaign's Networks answer, each network's filters mapped from the size band and countries, TikTok topic labels from `list_creator_marketplace_labels`; see **Marketplace search** below), and `WebSearch` / `WebFetch` for creators covering the campaign's topic. Resolve every web-sourced handle with `lookup_creators` before scoring it; an unresolvable handle is dropped, never scored from web copy alone. |

In creator-ads mode only, the **Recommendation passes** (under **Creator-ads mode** below) run
after tier 3 and before tier 4's own search. They add no tier: each creator they return is
credited to tier 4 or tier 5 by the rule there. A regular campaign never runs them.

**Lookalike seeds.** Tier 3 answers the growth question "where should the next dollar go?" by
refilling the shortlist with creators like the ones already delivering.

1. **Pick up to five seeds**, in this order, and stop at five: accepted creators in this
   campaign whose posts about the brand beat their own median engagement per post; stars in
   the newest roster review of the program whose `discoveryCampaign` is this campaign
   (`program-{profile}-{slug}` prefix, `roster-health` findings, newest per creator, with
   `detail.seedEligible: true`); creators named in `went_well` findings of the weekly readout's growth lens (`readout-weekly-{profile}`
   prefix, `detail.creator` set, `detail.seedEligible: true`); `partner` creators whose collab
   posts beat the brand's median. No seed qualifies: skip the tier and say so under Gaps.
2. **Find lookalikes three ways**, each excluding the dedupe set, the brand's handles, and
   every competitor:
   - Semantic `search_posts` with `queryText` = the seed's best post caption (plus the first
     transcript lines when present), filtered to the campaign's networks and a follower band
     from half to double the seed's, limit 25. Collect the authors.
   - `search_creators` with `match_phrase` on the bio for the seed's recurring bio and caption
     vocabulary, in the same band.
   - When the seed is on Instagram: `search_creator_marketplace` with no `keyword`,
     `networks: ["instagram"]`, and `instagram: { filters: { similarToCreators: [the seed's
     handle], creatorMinFollowers, creatorMaxFollowers, excludeMessagedCreators: true } }` for
     the band. One call per seed, never several seeds in one call, so every result is credited to the seed
     that found it. TikTok has no
     lookalike filter, so a TikTok seed gets the first two ways only. Never send `keyword` with
     `similarToCreators`: the server rejects the two together (see **Creator brief**, **Atlas
     quirks**). Never add `recommendationType` to this call either, in any mode: the server
     accepts the pair but returns nothing.
3. Read marketplace results through `search_creators` once they land (1 to 3 minutes after
   each network's job completes, per **Creator brief**, **Atlas quirks**).
   Record `source` `lookalike of @{seed}` and `detail.seed` on each candidate; the card's
   the card's `details` name the seed with the source, per the card's **Badges** rule. A lookalike is scored like any other candidate: resemblance earns
   no points of its own.

**Marketplace search.** Follow **Creator brief**, **Atlas quirks**, Marketplace search, for
the call shape, polling, and skips. For tier 5:

- `networks` is the saved Networks answer. A network the brand did not choose is never sent.
- Instagram: `creatorMinFollowers` / `creatorMaxFollowers` snapped outward to the nearest
  allowed values around the size band, `creatorCountries` from the saved countries,
  `creatorInterests` only when the archetype maps cleanly onto one of the enum values, and
  `excludeMessagedCreators: true` so creators the brand has already messaged don't come back.
  A creator ad campaign adds `featuredInPaidAds: true` for the paid track record, and may add
  `recommendationType: "high_ad_performance"` to each keyword call (see **Recommendation
  passes**), and `creatorLanguage` only when the lane or campaign criteria name a language in
  the enum (**Creator brief**, **Atlas quirks**). Yes-only filters are sent as `true` or left
  out, never `false`.
- TikTok: `minFollowers` / `maxFollowers` as the exact band, and `countryCodes` from the saved
  countries TikTok supports (per the quirk). When they span regions (US; DE, ES, FR, GB, IT;
  everything else), the first call carries one region and each extra region gets its own call
  with `networks: ["tiktok"]` only, so Instagram is searched once. For topic labels, call `list_creator_marketplace_labels` once per run and
  pass only ids whose name clearly matches the campaign's topic; none match, send none.
- Record which networks ran and which were skipped (with the reason) in the run summary, and
  list a skipped network under Gaps.

Rules:

- Work the tiers in order and stop as soon as the pool is at target. A run that fills from
  tiers 1 and 2 alone is a good run, not a shallow one.
- Record the tier and the exact source on every candidate; the page shows it.
- Never surface the brand's own handles, any `competitor` handle, any handle already
  decided for this campaign, or any creator whose active `creator:*` calibration has stance `reject`
  (the team's call from creator vetting, **Creator vetting**) and applies to this brand: one whose
  body names a brand profile (a brand-safety reject from an applicant review, **Applicant
  screening**, **Brand-wide brand-safety rejects**) applies only to that profile, confirmed,
  unconfirmed, or disputed alike. Any other stance, a lifted reject included, is shown on the
  card under "Notes". A reject from an applicant review for anything but brand safety stays in
  that review and never hides a creator here.
- Web research is evidence, never a write: a web-sourced candidate still enters the pool
  through `lookup_creators`, with the source URL in its evidence.

## Scoring

A fit score out of 100, worked out exactly as **Creator vetting**, **1. Brand fit**, **How
criteria become points** says, so a creator scores the same in discovery and in vetting. Follow
that section for the criteria map, the even split of each component's weight, the credit (Met 1,
Partly met ½, Not met 0), the per-measure table, the engagement rate, what counts as a match, the
defaults when the criteria are silent (the size-band engagement bars, cadence, the dormant cap at
50), and the scaling to 100 when no criterion names a component. Never split points per creator.
The weights are the same in both flows:

| Component | Weight |
| --------- | ------ |
| Audience and archetype fit | 30 |
| Topic evidence | 25 |
| Engagement quality | 20 |
| Cadence and recency | 10 |
| Format match | 10 |
| Market fit | 5 |

How it applies to discovery:

- **The criteria record** is `campaign:{slug}-criteria`; the Topic evidence default reads the
  brand's subject from `brand:summary`, as vetting's does.
- **The posts read per candidate** are vetting's (**What to read per creator**): `search_posts`
  on the author, the last 90 days, newest first, limit 50, widened once to 180 days when fewer
  than 5 are indexed. Every count is over those posts. A post found by a sourcing query (a tier 1
  partnership post or a tier 2 mention, a lookalike hit, a marketplace result) counts only when it is among them, so a
  candidate later vetted on the same Atlas data gets the same counts. The card and the finding
  name the window and the count ("4 of 31 posts, 90 days").
- **One map per campaign, kept between runs.** Build the map before scoring the first candidate
  and score every candidate in the run against it, re-scores included. Each candidate's finding
  carries it as `detail.criteriaMap` with the criteria record's `version`. The next run, refill or
  `shortlist` re-score alike, takes the map from the newest finding that carries a `criteriaMap`
  (a verdict written under **Decisions** carries none, so skip past it) and uses it as given while
  `campaign:{slug}-criteria` is at that version. When the record has changed, it builds a new map,
  re-scores the whole undecided pool against it, and says so under **Since last run** ("criteria
  changed: map rebuilt, 50 re-scored"). When no finding carries a map yet (the first run, or a pool
  written before the map), it builds one at the current version and says "map built, 50 scored
  against it", never "criteria changed".
- **Exclusions** in the map are checked as vetting's **2. Brand safety**, **Criteria
  exclusions** says: a post that shows what one rules out is a safety Flag on the card, citing
  the post, never points. Criteria posts can't show are listed on the page under what posts
  can't tell and change no score.
- **A component with no data** for a candidate earns 0 and is listed as missing; the page shows
  it as "not available: {reason}", never as 0 (**Page standard**, section 8).
- **Creator-ads mode** keeps the campaign's match score (**Creator-ads mode** below); the map is
  not built there.

Infer a trait from what the posts show, never from a number or label the creator states in a bio.
A niche fandom or subculture the criteria name is a theme, not a keyword: count the posts that
are about it, whatever words they use.

Risk flags are reported, never scored: competitor mention, a brand red line match in recent
content, a criteria exclusion hit, no contact route, or a follower-to-engagement pattern that
looks bought. A flagged candidate still appears, with the flag on its card.

## The findings behind the shortlist

The shortlist opens with the same three findings and the same "What we look for" checks as the
vetting slate, worked out exactly as **Creator vetting**, **The findings behind the checks** says,
so the reader sees why the checks matter before the candidates. Three differences:

- **The product posts** are the posts this run read that mention the brand or the product: the
  tier 1 partnership posts and the tier 2 posts that mention the brand, and the topic evidence
  posts read per candidate that mention the brand or product (one about the campaign's broader
  subject alone does not count). No search is added for them.
- **A candidate's usual views** is the `instagram.medianViews` the `search_creators` hit already
  carries when `instagram.medianViewsWindowDays` is 90, so it matches the vetting slate's 90-day
  usual. Otherwise (another window, TikTok, which names none, or no field) the usual is worked out
  from the candidate's posts this run read, as vetting does; with fewer than 5, it is not
  available. The page's key names the window.
- **The checks** are the components of the scoring table above, worded in the campaign's terms,
  each tagged with its finding. The fit score still decides the rank. In creator-ads mode the
  checks are the match score's client factors with Budget vs target left out, marked as vetting's
  creator-ads lanes say, and the score shown beside them is the client score, so no check or score
  on the page shows price. A criterion a finding
  suggests is a proposed change to `campaign:{slug}-criteria`: it goes in the page's Decisions
  and in the result's "Proposed criteria changes", and the run never applies it. An unattended
  run only puts it on the page.

**Supply explains a short pool.** When the pool is under its target, the supply finding says why
with its numbers ("4 of 55 posts about {product} come from US accounts, so the pool holds 14 of
50"), and Next steps says where the next search should look. The pool is never padded with
candidates below the criteria.

The findings live on the page only. Discovery writes no extra finding for them, so every
record in the pool stays a candidate; the vetting run on this pool works them out again from
its own reads.

## State written to Atlas

`append_insights`, one finding per candidate, `runKey`
`creator-discovery-{profile}-{campaign}-{YYYY-MM-DD}`, role `account_review`, `schema` = network,
`entityKind` = account, `entityId` = the network's own account id from the search hit (never a
handle or uuid), `idempotencyKey` per candidate per run.

| Kind | Means | `priority` |
| ---- | ----- | ---------- |
| `action_item` | Undecided: in the pool, awaiting the user's call | Required; rank by fit score |
| `went_well` | Accepted | n/a |
| `needs_improvement` | Rejected | n/a |

`detail` carries: `campaign`, `tier`, `source`, `fitScore`, `fitBreakdown` and `criteriaMap`
(below), `evidence` (permalinks and the profile URL), `riskFlags`, `verdict`, `verdictAt` when
decided, `seed` for a lookalike, `recommendationTypes` (creator-ads mode, every Meta ranking
that returned the creator, per **Recommendation passes**), and `tierScheme: 2`. Records without `tierScheme` were written
before the lookalike tier: read their tier 3 as tier 4 and their tier 4 as tier 5.

`fitBreakdown` and `criteriaMap` have exactly the shapes **Creator vetting**, **State written to
Atlas** gives them (`fitBreakdown`: each component's weight, points, basis, reason, and each
criterion's id, credit, points, count, and evidence; `criteriaMap`: `{source, criteria, unscored,
defaults}`), with one addition: `criteriaMap.version`, the version of `campaign:{slug}-criteria`
the map was built from (**Scoring**). Every candidate written in one run carries the same map. A
creator-ads candidate carries neither. Records written before the map have no `fitBreakdown`: the
next run re-scores them against the map like any other undecided candidate. Reading state back: `search_insights` with a `prefix` filter on `detail.account_review.runKey` =
`creator-discovery-{profile}-{campaign}-`, newest first, paged, keeping only records whose
`runKey` is that prefix plus a date and nothing else (`...-{campaign}-{YYYY-MM-DD}`), since the
prefix alone also matches a longer slug (`spring` would take `spring-teachers`); the newest
record per `entityId` wins. Every reader of a campaign's pool reads it this way. `search_insights` returns findings tenant-wide, so always filter on the prefix.

## The living page

One page per campaign, republished to the same path every run so the link stays stable. It is
the working list behind question **I1** ("Which creators should we contact for this launch, and
why?"). The page that answers I1 is the vetting slate built from this pool
(**Creator vetting**, **The page**), so the result packet's `next` names the vetting agent
whenever undecided candidates are ready to vet.

The page uses the **Shortlist** template. Return its page data and fill it per
`skills/page-standard/templates.md`; write no HTML. The template sets the order, the blocks, the
mark and the footer (**Artifact standard**). What goes in each field:

- **`title`** and **`answer`**: "<Brand> Creator Discovery: <Campaign>" is the page's file name;
  the `title` is the I1 question for this campaign, and the `answer`, written last, is where the
  pool stands and what to do with it ("50 in the pool, 12 new this run. Vet the top 20 next.").
  `scope.reader` comes from `recipient` (**Recipient lens**), `scope.question` is `I1`, and
  `scope.platforms` gives the posts read on each platform.
- **`figures`**: the pool counts against the target: undecided, accepted, and rejected.
- **`insights`**: what people are doing well with {product}, where they are having challenges,
  and what this means for picking creators, per **The findings behind the shortlist**. With more
  than 12 candidates the first insight's chart is the fit score by tier.
- **`actions`**: which numbers to vet next and by when (`job` `creator-vetting`), and any tier
  that ran dry with what would refill it (`job` `creator-discovery`).
- **`decisions`**: the candidates to accept or reject, by number, and each proposed change to the
  criteria with the finding behind it. Empty when the pool holds no new candidates and there is
  no proposal.
- **`sections.creators`**, one card per creator (**Creator card**, **Data: what fills each
  section**, for what each part holds):
  - Accepted creators are `verdict` `yes`, the undecided pool `maybe`, and this cycle's rejected
    creators `no` with the recorded reason. The page's `groups` names them `{"yes": "Active list",
    "maybe": "Shortlist", "no": "Rejected this cycle"}`, so accepted creators never read as ones
    to contact. Rank the pool by fit score inside its tier, with `group` "#{number} · {tier}"
    (`Added by team` for `manual`), and number it from 1 across the whole shortlist, stable for
    the run, because those numbers are what the user replies with.
  - The page holds at most 100 cards, the pool's largest target. When the active list, pool, and
    rejects come to more, fold in this order until they fit: the rejected creators, then the
    active list, then the lowest-ranked pool candidates. Each fold is one `evidence` line under
    200 characters: its label, the count, the number range for pool candidates ("#101 to #134"),
    up to five handles (fewer when long handles would pass 200), "+N more", and, for pool
    candidates, that the full list is in the chat reply.
  - On a lanes page (**Creator-ads mode**), split the pool's cards across lanes in proportion to
    their targets: give each lane the floor of its share, then hand the slots left over to the
    lanes with the largest remainders, so the shares add up to exactly the cards available. Cap
    each lane at the candidates it holds and pass any slot it can't use to the lanes that still
    fold. Each lane folds its own lowest-ranked candidates, and all lanes' folds share one
    `evidence` line under 200 characters ("Folded: Lane A #41 to #60, Lane B #95 to #120, full
    list in the chat reply"). When naming each lane would pass 200, give counts only ("Folded:
    5 lanes, 143 candidates, full list in the chat reply"). Numbers stay the same, so a folded
    candidate keeps its number.
  - `evidence` holds at most ten lines. When the folds and **Since last run** come to more,
    merge **Since last run** into one line ("Since last run: 12 added, 3 up, 2 down, 1 dormant,
    4 decided").
  - `figures` always carry the full counts, and each lane's tile its full "{undecided} of
    {target}"; the tally under the answer counts only the cards shown. The run's output lists
    every folded pool candidate with its number (see the agent's output format), so each one can
    still be decided.
  - `score` is the fit score (`label` "Fit"). `reason` names the strongest evidence (a lift as
    "3.0× usual views"). `checks` gives each check's mark. A Maybe's `settle` is the check that
    would decide it.
  - `stats` holds followers, median views, and engagement rate.
  - `details` holds the brand safety line and every other risk flag (per the card's **Brand
    safety** rule), the points per criterion as `c1 Met 15 · c2 Partly 7.5 (2 of 31 posts)`, the
    contact route if known, and the estimated fee from the fee calculator (**Fee calculator**,
    **Applying the rates**) on the campaign's platforms as "{open} to {max}, target {target}"
    (marked "est. from engagement" when the calculator estimated the views). Leave the fee out
    when the calculator gives no price.
  - `image` and `thumbs`: the profile picture and up to three posts, evidence posts first,
    embedded per **Creator card**, **Images**, page profile, thumbnails as `thumb@80x80`. A rejected creator carries neither.
    Keep the images under 8MB and the page under 10MB; a large pool cuts thumbnails per card
    before quality.
- **`evidence`**: **Since last run**, one line each for added, re-scored up or down, went
  dormant, and decided. "No change" is a valid line.
- **`method`**: the components and weights as `weights`, and at most six `notes` of up to 600
  characters each: the saved
  criteria in plain words; the criteria map (each criterion's words, component, measure, and
  points at Met; the exclusions and the criteria posts can't show); the credit rules ("Met 1,
  Partly met ½, Not met 0; posts counted over each candidate's last 90 days, newest 50"); the
  map's date and whether this run reused or rebuilt it; and the creators found per platform. A
  creator-ads page gives the match score's factors in place of the criteria map.
- **`drafts`**: the vetting run on the top numbers, waiting on the user's pick.
- **`footer`**: the rate label once in `notes` when a fee shows, and that images are a snapshot.
- **`theme`**: the saved brand theme (`theme:brand`) per **Theme**, **Applying the theme**.

## Decisions

Decisions happen in chat, in any later session, off the numbers on the page.

- The user replies in their own words ("keep 1, 3 and 4, drop the rest", "drop 7", "all of
  tier 2 in").
- Resolve the numbers against the current run's shortlist. If the page has been republished
  since, resolve against the newest run and say which run was used.
- Confirm the batch once with `AskUserQuestion`, naming the counts and the handles being
  rejected ("Keep @a, @b, @c and reject the other 9?"). One confirmation covers the batch.
- Write the verdicts with `append_insights` under the current run's `runKey`. Never use
  `supersede_calibration` or any destructive tool for a decision; a verdict is a new finding,
  not an edit.
- An undecided candidate is never auto-rejected by age. It stays in the pool until a person
  rules on it.
- Republish the page after writing, so the counts match.

## Delivery

Read `campaign:{slug}-routing`. The page and chat summary always ship. Slack and email follow
the readout rules in **Readouts**, **Delivery**: one message with the headline, the top
bullets, and the page link; interactive runs confirm the send once; the S8 confirmation is the
standing approval for unattended runs; never send to a destination that is not in the routing
record.

## Jobs and task names

Every run does one of three jobs, passed to the agent as `job`:

- `discover` (default): fill the pool to target in tier order, re-score, publish, and deliver.
- `shortlist`: no sourcing. Re-score the undecided candidates already in the pool, republish
  the page, and deliver.
- `view`: read only. Read the newest pool state, republish the page and return the shortlist
  as it stands: no re-score, no Atlas write, no delivery. "Show the current shortlist" runs
  this job. It is never scheduled.

S9 sets a time for each. The scheduled tasks are named "Atlas creator discovery: {brand} -
{campaign}" (`job: discover`) and "Atlas creator shortlist: {brand} - {campaign}" (`job:
shortlist`). A task with the older bare name "Atlas creator discovery" runs `job: discover`,
and one named "Atlas creator discovery digest: {brand} - {campaign}" runs `job: shortlist`.

## Main thread: setup, run, and schedule

What the **Creator discovery** section of SKILL.md does around the agent. The agent never runs
setup, never asks these questions, and never records a decision.

**Setup check.** Call `search_calibrations` (no filter, limit 100 per page, paged to the end,
`includeSuperseded: true`). If the five campaign keys exist for the campaign in question
(`campaign:{slug}-brief`, `-criteria`, `-pool`, `-routing`, `-cadence`), skip to the run and
offer "Change setup" as an option on the run question. Several campaigns may be saved; ask with
`AskUserQuestion` which one when more than one is active. Otherwise run **Setup** above:

1. Ask S1: what the campaign is, in the user's own words.
2. **Then write the refinement questions.** Read the S1 answer together with `brand:summary`,
   `brand:business-context`, the brand red lines, and the `competitor` and `guideline` records (not
   `review:` keys, which are content review only, nor `applicantreview:` keys, which are
   one campaign's applicant screening only, nor `theme:` keys, which style pages, nor
   `lastrun:` keys, which hold a flow's saved setup answers), and from
   those compose 3 to 5 `AskUserQuestion` questions covering the dimensions above, in their
   order, skipping anything S1 already settled. The options are inferred from the brief and the
   brand context, never generic. Never ask more than five, never ask in plain text.
3. Ask S7 (pool target), S8 (routing) and S9 (cadence), with the two standing-approval
   statements above. Those two confirmations are the standing approvals.
4. Confirm the batch once with `AskUserQuestion` ("Save this campaign setup for {brand}?
   Everyone on the team and every scheduled run will use it."), then write all five records
   with `append_calibration`, `provenance: "interview"`. A `key-exists` follows the Phase 5
   supersede rule in SKILL.md with its own confirmation.

**The run question.** Ask once with `AskUserQuestion`, in the setup reply's call just before its
Credits question (**Orchestration contract** **2**), since its answer sets whether the run spends: "What
should the discovery agent do?" Options: "Fill the shortlist to {target}", "Show the current
shortlist", "Record decisions on the shortlist", "Change setup". Credits asks the cost in
candidates (the target minus the undecided candidates already in the pool, counted from the
newest pool records as the agent's pool rebuild does, per **State written to Atlas**) and applies only to
"Fill the shortlist", so it opens "If it fills the shortlist, …". It is asked on every interactive
run, a repeat run included, and takes Scope's slot, which discovery does not ask. The campaign is
settled before this call (its own question when more than one is active), so `{n}` and `{target}`
are read from that campaign's pool. With the pool already at its target, `{n}` is 0, Credits is
not asked, and the launch carries a cap of 0. "Show the current shortlist" launches `job: view`
with `{"cap": 0, "unit": "candidates"}`. "Record decisions on
the shortlist" launches nothing: it goes to **Recording decisions** below. "Change setup" launches
nothing until **Setup** is done, discards the same call's Credits and Save answers, then asks the
run question and Credits again, and Save only on a first run (a repeat run never asks Save).
For "Fill the shortlist" or "Show the current shortlist", launch `atlas-creator-discovery` with: tool prefix,
`profile_id`, `profile_slug`, the campaign slug, the brand handles and networks, run mode
`interactive`, `job` (`view` for "Show the current shortlist", else `discover`), and `recipient`
(SKILL.md, **Reading the ask**; `growth` when the ask is for more creators like the ones
working). Relay its summary, the page link, the numbered range the user can decide against, and the
agent's `Folded:` list when there is one, so every folded candidate's number reaches the user.
Name the top candidates added this run in text, with their shortlist numbers and fit scores.
Then offer each item on the agent's "Proposed criteria changes" line through its own Destructive
tools confirmation (`supersede_calibration` on `campaign:{slug}-criteria`, gate
`approve-record-changes`), one per call; a declined proposal stays unsaved. A scheduled run's
proposals wait on the page until someone runs discovery and is offered them.
Keep the agent's `creator-cards` block (top six by fit score); the cards appear only when the
user asks to see them (**Creator card**, **Cards in chat**).

**Recording decisions** ("Record decisions on the shortlist", or a reply against the page
numbers) stays in the main thread, never the agent, per **Decisions** above. Rejected creators
never reappear; accepted ones free their slot for the next run.

**Scheduling.** A CAS campaign's discovery runs only from **CAS campaign**:
when the campaign's `campaign:{slug}-brief` has the `type: creator-ads` line, never schedule
discovery for it; offer the CAS weekly call instead. Otherwise, after the first successful run,
or whenever the user asks, offer with `AskUserQuestion`: "Set up the recurring discovery now?"
Options: "Yes, discovery and shortlist (Recommended)", "Discovery only", "Shortlist only", "Not
now". On yes, follow the same mechanics as SKILL.md **Readouts**, Schedule
(**Scheduling (main thread)**): read the times and timezone from `campaign:{slug}-cadence`,
convert to UTC cron, create one task per job with the session's scheduled-task tools, named as in
**Jobs and task names**, show the always-allow block in SKILL.md **1.6** and confirm both in
one `AskUserQuestion` before creating them, and tell the user the tasks run in fresh sessions so
Aspire Atlas must be enabled for scheduled tasks with its tools on Always allow, except the ones
1.6 holds back. Prompts
must say "do not ask questions", name the brand by its exact Atlas profile `name` and the
campaign slug, and state no date.

## Scheduled (unattended) runs

A scheduled run starts a fresh session with nobody to answer questions.

- Never ask a question. If `campaign:{slug}-brief`, `-criteria`, `-pool`, `-routing`, or
  `-cadence` is missing, publish a one-card page titled "<Brand> Creator Discovery: setup needed" listing what
  is missing (it still carries the mark and the footnote, with the "No Atlas data on this page" variant in
  **Artifact standard**), write nothing to Atlas, and end with "Run /aspire:aspire and ask for creator
  discovery setup."
- **Discovery is allowed unattended for this agent**, and only this agent: the S9 cadence
  record is the standing approval, and it covers `search_creators`, `search_creator_marketplace`
  (including the lookalike tier, with `get_job_status` and `list_creator_marketplace_labels`),
  `lookup_creators`, and web research. Every other scheduled run in this plugin still starts no
  discovery work, except an applicant review's scheduled screening, which fetches only its own
  applicants' accounts (**Applicant screening**, **Scheduled screening**).
- Never run a destructive tool, and never record a verdict. Only a person decides, so an
  unattended run publishes and writes `action_item` findings, nothing else.
- Resolve the date from the shell clock in the cadence record's timezone (`TZ=<tz> date +%F`),
  never from the task prompt or the session header — the rule in **Readouts**,
  **Resolving "today"**, applies here too.
- If Atlas returns an unauthorized error, publish the "setup needed" card with "Aspire Atlas
  needs a fresh sign in" and stop.
- A discovery pass that finds nothing new publishes the page unchanged with "no new candidates
  this run" and says which tiers were searched. Never pad the pool to hit the target.

## Creator-ads mode (CAS campaigns)

A campaign whose `campaign:{slug}-brief` body starts with `type: creator-ads` is a creator ad
campaign, set up by the **CAS campaign** section of SKILL.md, not by S1 to
S9. The main thread passes `campaign_type` `creator-ads` and the lane to fill when there is one.
Everything above applies, with these changes:

- **Lanes replace S1.** Each `campaign:{slug}-lane-{lane}` record is one criteria set: its
  persona and casting filter, plus the shared `campaign:{slug}-criteria`. Score a candidate
  against its own lane only.
- **One pool per lane.** Every finding carries `detail.lane`. The target per lane is in
  `campaign:{slug}-pool`: three times the creators that lane needs. Fill the named lane, or the
  emptiest lane first when none is named, and stop each lane at its target. The dedupe set
  stays campaign-wide, so a creator sits in one lane only.
- **The setup check** reads `-brief`, `-criteria`, `-pool`, `-cadence` and at least one
  `-lane-*` record. Missing any: return the one line telling the main thread to run CAS
  campaign setup.
- **The cadence is the standing approval** for the marketplace and paid lookups on this
  campaign, in interactive runs too (SKILL.md, **Guardrails**). The weekly sync never launches
  discovery; it runs when the CM picks it.
- **The fit score is the campaign's match score.** Score every candidate with the one procedure
  in **CAS campaign**, **Creator Selection**, **The match score**, against their lane's
  concept, with the weights and settings in `match` in `campaign:{slug}-cas` (read it and `-terms` for this
  campaign only), so the shortlist and the campaign page show the same number for the same
  inputs. When `match` has a `basis`, the page says
  "Weights tuned {date} from {n} client decisions" in its About this data, else "Default weights". The casting keywords and target cities are `casting` in the lane record,
  which the campaign page's edits are pulled into, else derived from the lane's persona and casting filter and named as derived
  on the page. Budget vs target uses **Rates and terms**, **Expected cost** (the
  roster's offer, counter or agreed fee for a creator carried from an earlier round, else the
  calculator's target plus the uplift) and **Target rate**. Read the candidates' `roster` findings
  on the `cas-campaign-{profile}-` prefix, every campaign of the brand's, for those fees and for
  worked with the brand before.
  Past paid partners are a plain count here; the category read is vetting's (**Creator vetting**,
  **Creator-ads lanes**), and the campaign page uses it once vetting has screened the lane.
  Write the result in `detail.match` (`{score, band, factors, without, conflict, pastDeals,
  weights, scoredAt}`) with `fitScore` equal to `score`, and show the band and any competitor
  line on the card. The page shows the date of the run, and its strong and weak signals rank the
  lane's own pool. The dormant account cap (50 with no posts in the last 30 days) is part of
  that procedure. Discovery runs before the camera screen, so the score carries "Scored without
  talks to camera: no read yet" unless the finding's copied `talksToCamera` holds a read. Competitor
  work never changes the score: the card shows "Works with {competitor}" either way, and vetting
  applies `"exclude"`. The rubric in **Scoring** above is for other
  campaigns.
- **Recommendation passes** fill each lane from Meta's own rankings, per the block below.
- **Ad figures on every card**, in the card's `stats` (the rates and the Meta counts) and `details`
  (past paid partners, talks to camera, partnership readiness, category, contact route, and Meta
  recommends), and in `detail.adFigures`, worded per **Creator card**, **Creator-ads details**. Write `detail.adFigures` with exactly these keys,
  each a number, list or string as Atlas returned it, and leave out a key Atlas holds nothing
  for: `hookRate`, `reelsInteractionRate`, `pastPaidPartners` (the names), `partnershipReadiness`
  ("Ready", "Partly" or "Not yet"), `isPaidPartnershipMessagesEnabled`, `views`, `interactions`,
  `reach`, `engagedAccounts`, `category` and `contactRoute` (the route in words, never the
  address). One more key, `talksToCamera` (`{score, speech, toCamera, explainer, analysedPosts,
  totalAnalysed, weights, minPosts, maxPosts, scoredAt}`), is the camera screen's read: discovery never writes it, and when
  discovery writes a new version of a finding that holds one, it copies `talksToCamera` from the
  newest version unchanged. `get_cas_selection` reads them for the selection widget; it also accepts the
  Instagram field names cited below (`reelsHookRate`, `pastBrandPartnershipPartners`,
  `totalViews`, `accountInteractions`, `creatorMarketplaceReach`, `creatorEngagedAccounts`), so
  a finding written earlier still shows. The figures:
  - Hook rate (`instagram.reelsHookRate`)
  - Talks to camera, from `detail.adFigures.talksToCamera` (**Creator card**, **Creator-ads
    details**); "—" when the camera screen hasn't read the creator
  - Reels interaction rate (`instagram.reelsInteractionRate`)
  - Past paid partners (`instagram.pastBrandPartnershipPartners`, named, at most five)
  - Partnership readiness: "Ready" when `isPaidPartnershipMessagesEnabled` is true and the
    creator has partnership experience, "Partly" when only one holds, "Not yet" when neither
    does
  - Total views (`instagram.totalViews`), labelled "Views (Meta)"
  - Account interactions (`instagram.accountInteractions`), labelled "Interactions (Meta)"
  - Marketplace reach (`instagram.creatorMarketplaceReach`), labelled "Reach (Meta)"
  - Engaged accounts (`instagram.creatorEngagedAccounts`), labelled "Engaged accounts (Meta)"
  - Category (`instagram.category`), as a chip. When the call that found the creator sent
    `creatorInterests`, say whether the category matched it.
  - Contact route: "Email on profile" when `instagram.email` is held, else "Partnership
    messages on" when `instagram.isPaidPartnershipMessagesEnabled` is true, else "No route in
    Atlas"
  - Meta recommends: `detail.recommendationTypes` as chips in plain words ("High ad
    performance", "Most ads experience", "Similar brands"); left out when empty

  Project the leaf paths above that are not card fields, per **Creator brief**, **Atlas quirks**. A
  figure Atlas does not hold shows "Not in Atlas", never a guess. Atlas gives no period for
  views or interactions, so never call them "30-day" or "lifetime". TikTok cards carry one
  plain line: "Hook rate is not available on TikTok."
- **The page groups by lane.** Each card's `group` is "{lane} · #{number}", the cards follow the
  order the lanes were saved, and each lane's persona and "{undecided} of {target}" is a
  `sections.kpis` tile. Inside a lane, tiers and fit score sort as above. Numbering still runs
  from 1 across the whole page. The file name "<Brand> Creator Discovery: <Campaign>" stays.
- **Decisions come from Gate 2.** The main thread writes the verdicts when the client's slate
  decisions close Gate 2 (**CAS campaign**, **Gate 2**). The agent still writes only undecided
  findings.

### Recommendation passes

Creator-ads mode only. Meta ranks marketplace creators for the brand in several ways, and three
of them are the strongest paid signal the marketplace offers: `high_ad_performance`,
`most_ads_experience` and `similar_brands`. Each returns a different set from Meta's default
ranking, so each is its own pass. A regular campaign never runs them and never sends
`recommendationType`.

**When.** Per lane, after tier 3 and before tier 4's own `search_creators` pass, tier 5's
keyword passes, and web research. Run the three in this order: `high_ad_performance`, then
`most_ads_experience`, then `similar_brands`. Stop the moment the lane is at its target, and
skip any pass left once it is. Tier 4's search and tier 5's keyword and web passes still run
after, if the lane is still short.

**The call.** One `search_creator_marketplace` per pass per lane, with no `keyword`:

- `networks: ["instagram"]`; the recommendation type is the keyword-less anchor.
- `instagram.filters`: `recommendationType`, the lane's `creatorCountries`,
  `creatorMinFollowers` / `creatorMaxFollowers` snapped outward from the lane's size band,
  `featuredInPaidAds: true`, `excludeMessagedCreators: true`, and `creatorLanguage` only when
  the lane or campaign criteria name a language in the enum.
- Never `similarToCreators` (the pair returns nothing), never `keyword`, and never `false` for
  a yes-only filter.

Poll each job and read its results through `search_creators` per **Creator brief**, **Atlas
quirks** (1 to 3 minutes after the job completes). `excludeMessagedCreators` is best effort, so
the campaign dedupe set is still what keeps decided creators out. `most_ads_experience` can
return nothing for a brand: that is a valid result, not an error.

**Tier and source.** No new tier, and `tierScheme` stays 2. Note the time each pass starts. A
returned creator counts as already indexed when Atlas holds a post by them indexed before that
time (the `search_posts` call for topic evidence answers it); they are tier 4. Anyone else
entered the index through this pass and is tier 5. The `source` names the pass either way:
`Meta: high ad performance`, `Meta: most ads experience`, or `Meta: similar brands`.

**Keyword passes.** A creator-ads tier 5 keyword call may carry
`recommendationType: "high_ad_performance"` beside the keyword; the pair works. Its source is
`Meta: keyword "{kw}" + high ad performance`.

**Provenance, not points.** Record `detail.recommendationTypes` on every candidate any pass
returned, listing each ranking that returned them. A creator two passes return keeps both and is
written once, with the source of the first pass that found them. Recommendation types add
nothing to the fit score.

**In the summary.** Per lane: which passes ran and how many creators each returned. A pass that
returned nothing is named under Gaps as a gap line, never as an error.

## Atlas quirks that apply here

Inherited from **Creator brief** and **Readouts**: `media` and the author's picture come back on
every hit, so project only the leaf paths a card shows; exclude stories with `exists mediaKind`; some
`/thumbnail` routes 404 on image posts; published pages cannot load `cdn.aspire.io` images, so embed them.
New for creator discovery: `search_creators` carries no post-level fields, so topic evidence always
needs a second `search_posts` call per candidate; `lookup_creators` has no status-check tool
(re-call it with the same item to re-read a `fetching` result); attribute it with
`asProfileId`.
