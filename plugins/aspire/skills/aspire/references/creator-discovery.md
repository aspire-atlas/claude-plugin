# Creator discovery reference

Shared by the `atlas-creator-discovery` agent and the **Creator discovery** section of SKILL.md.
A bold section name not in this file (**Readouts**, **Guardrails**, Phase 5) is found through
`SKILL.md`'s **Sections** index.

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
campaign; it is not the creator brief. The main thread follows **Setup**, **Decisions**, **Jobs
and task names** and **Main thread: setup, run, and schedule**.

### Setup

Skip to **Run** when the five `campaign:{slug}-*` keys exist; otherwise S1, 3 to 5 generated
questions, S7 to S9, then one batch confirmation before writing. S8 and S9 are the standing
approvals to deliver and to run discovery unattended.

### Run

Per **Main thread: setup, run, and schedule**: the run question, then `atlas-creator-discovery`;
relay its summary in text (cards only on request); decisions stay in the main thread. Ask every
question as worded here, at most four per call (**Guardrails**).

### Schedule (two schedules, one pass)

Never for a CAS campaign (`type: creator-ads`); offer the CAS weekly call instead. Otherwise per
**Scheduling** and **Scheduled (unattended) runs** below: the only flow that may start discovery
work on a schedule, under the saved `campaign:{slug}-cadence` record.

## Why the discovery agent exists

Each run adds unseen creators, re-scores the pool, and republishes one shortlist;
decisions free slots for the next run. The pool lives in Atlas, never in a session. Every key,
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

- One `AskUserQuestion` per question, in order; never add "Other" or "Skip".
- S8 is the **standing approval to deliver**: "Scheduled runs will post to {channel} and email
  {recipients} without asking each time." The page and chat summary always ship.
- S9 is the **standing approval to run discovery unattended**: "Scheduled runs will search Atlas
  and the creator marketplace on their own to keep the shortlist full." No cadence record, no
  unattended discovery.
- `{slug}` is the campaign name, lowercase, hyphenated, no dates, shown once; never ask for it.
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

In creator-ads mode under `"exclude"`, an undecided candidate with competitor work (`detail.excluded`,
**Excluded and no Instagram**) occupies no slot, and every count (quota, `figures`, lane tiles,
row 3, the camera screen) leaves it out. Under `"flag"` a stored mark is cleared, so it counts.

Any decision frees a slot for an unseen candidate.
A rejected creator never comes back from any source: the dedupe set is every entity id ever
written for the campaign. Only a person can add one, straight onto the active list (**Added by
the team** below).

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

Creator-ads mode runs the **Recommendation passes** and **Talkers from the posts index** between
tiers 3 and 4 (**Creator-ads mode**, **Sourcing order**); a regular campaign never runs them.

**Lookalike seeds** (tier 3):

1. **Pick up to five seeds**, in this order, and stop at five: accepted creators in this
   campaign whose posts about the brand beat their own median engagement per post; stars in
   the newest roster review of the program whose `discoveryCampaign` is this campaign
   (`program-{profile}-{slug}` prefix, `roster-health` findings, newest per creator, with
   `detail.seedEligible: true`); creators named in `went_well` findings of the weekly readout's growth lens (`readout-weekly-{profile}`
   prefix, `detail.creator` set, `detail.seedEligible: true`); `partner` creators whose collab
   posts beat the brand's median; in creator-ads mode, last, the lane's pool findings with
   `source` `pitch`. No seed qualifies: skip the tier and say so under Gaps.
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
     the band, one call per seed so each result is credited to its seed. A TikTok seed gets the
     first two ways only. Never send `keyword` (rejected) or `recommendationType` (returns
     nothing) with `similarToCreators` (**Creator brief**, **Atlas quirks**).
3. Read marketplace results through `search_creators` once they land (**Creator brief**,
   **Atlas quirks**).
   Record `source` `lookalike of @{seed}` and `detail.seed` on each candidate; the card's
   `details` name the seed with the source (**Badges**). Resemblance earns no points.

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
- A skipped network goes under Gaps with the reason.

Rules:

- Work the tiers in order and stop at target; filling from tiers 1 and 2 alone is a good run.
- Record the tier and the exact source on every candidate; the page shows it.
- Never put into the pool or on a card the brand's own handles, any `competitor` handle, any
  handle already decided for this campaign, or any creator whose active `creator:*` calibration has stance `reject`
  (the team's call from creator vetting, **Creator vetting**) and applies to this brand: one whose
  body names a brand profile (a brand-safety reject from an applicant review, **Applicant
  screening**, **Brand-wide brand-safety rejects**) applies only to that profile, confirmed,
  unconfirmed, or disputed alike. Any other stance, a lifted reject included, is shown on the
  card under "Notes". A reject from an applicant review for anything but brand safety stays in
  that review and never hides a creator here. The one exception: in creator-ads mode a reject
  record a step returned is named under **Excluded and no Instagram**, never as a candidate.
- Web research is evidence, never a write; the source URL goes in the candidate's evidence.

## Scoring

A fit score out of 100, worked out exactly as **Creator vetting**, **1. Brand fit**, **How
criteria become points** says (the criteria map, credit, measures, defaults and scaling), so a
creator scores the same in discovery and in vetting. Never split points per creator.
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
- **One map per campaign, kept between runs.** Build it before scoring and score every candidate
  in the run against it. Each candidate's finding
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
50"), and Next steps says where to search next. The pool is never padded.

The findings live on the page only; every pool record stays a candidate, and vetting works them
out again.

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
decided, `seed` for a lookalike, and `tierScheme: 2`; in creator-ads mode also
`recommendationTypes` (**Recommendation passes**), `matchingPosts` (**Talkers from the posts
index**), and `noInstagram` and `excluded` (**Excluded and no Instagram**). Records without `tierScheme` were written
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
    rejects come to more, fold in this order until they fit: the Excluded creators (**Excluded and no
    Instagram**), the rejected creators, then the active list, then the lowest-ranked pool candidates. Each fold is one `evidence` line under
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
- **`theme`**: the saved brand theme (`theme:brand-{profileId}` or `theme:brand` as **Theme** **Reading** picks) per **Theme**, **Applying the theme**.

## Decisions

Decisions happen in chat, in any later session, off the numbers on the page.

- The user replies in their own words ("keep 1, 3 and 4, drop the rest"). Resolve the numbers
  against the newest run's shortlist, and say which run when the page was republished since.
- Confirm the batch once with `AskUserQuestion`, naming the counts and the rejected handles
  ("Keep @a, @b, @c and reject the other 9?").
- Write the verdicts as new findings with `append_insights` under the current run's `runKey`,
  never with `supersede_calibration` or a destructive tool, then republish the page.
- An undecided candidate is never rejected by age; only a person rules on it.

## Delivery

Per `campaign:{slug}-routing` and **Readouts**, **Delivery**: one message with the headline, top
bullets and page link; interactive runs confirm the send once, unattended ones send under S8;
never to a destination outside the routing record.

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

1. Ask S1.
2. Write S2 to S6 from the S1 answer, `brand:summary`, `brand:business-context`, the brand red
   lines, and the `competitor` and `guideline` records (never `review:`, `applicantreview:`,
   `theme:` or `lastrun:` keys), per **Writing the generated questions** above.
3. Ask S7, S8 and S9 with the two standing-approval statements.
4. Confirm the batch once with `AskUserQuestion` ("Save this campaign setup for {brand}? Everyone on the team and every
   scheduled run will use it."), then write the five records with `append_calibration`,
   `provenance: "interview"`. A `key-exists` follows the Phase 5 supersede rule with its own
   confirmation.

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
(SKILL.md, **Reading the ask**; `growth` for more creators like the ones working). Relay its
summary, the page link, the numbered range, and its `Folded:` and `Excluded:` lists when there
are any, and name the top additions with their numbers and fit scores. Then offer each
"Proposed criteria changes" item through its own Destructive tools confirmation
(`supersede_calibration` on `campaign:{slug}-criteria`, gate `approve-record-changes`), one per
call; a scheduled run's proposals wait on the page. Keep the `creator-cards` block for when the
user asks (**Creator card**, **Cards in chat**).

**Recording decisions** ("Record decisions on the shortlist", or a reply against the page
numbers) stays in the main thread, never the agent, per **Decisions** above.

**Scheduling.** Never for a `type: creator-ads` campaign (**Schedule** above). Otherwise, after
the first successful run or on request, ask with `AskUserQuestion` "Set up the recurring discovery now?" with "Yes,
discovery and shortlist (Recommended)", "Discovery only", "Shortlist only", "Not now". On yes,
follow **Readouts**, Schedule (**Scheduling (main thread)**): times and timezone from
`campaign:{slug}-cadence` as UTC cron, one task per job named as in **Jobs and task names**, the
always-allow block in SKILL.md **1.6** confirmed with them in one `AskUserQuestion`, and the note
that tasks run in fresh sessions, so Aspire Atlas must be enabled for them with its tools on
Always allow, except the ones 1.6 holds back. Prompts say "do not ask questions", name the brand
by its exact Atlas profile `name` and the campaign slug, and state no date.

## Scheduled (unattended) runs

- Never ask a question. If `campaign:{slug}-brief`, `-criteria`, `-pool`, `-routing`, or
  `-cadence` is missing, publish a one-card page titled "<Brand> Creator Discovery: setup needed" listing what
  is missing (it still carries the mark and the footnote, with the "No Atlas data on this page" variant in
  **Artifact standard**), write nothing to Atlas, and end with "Run /aspire:aspire and ask for creator
  discovery setup."
- **Discovery is allowed unattended for this agent only**, under the S9 cadence record:
  `search_creators`, `search_creator_marketplace` (with `get_job_status` and
  `list_creator_marketplace_labels`), `lookup_creators`, and web research. No other scheduled run
  starts discovery work, except an applicant review's screening of its own applicants
  (**Applicant screening**, **Scheduled screening**).
- Never run a destructive tool or record a verdict: publish and write `action_item` findings only.
- Resolve the date from the shell clock in the cadence record's timezone (`TZ=<tz> date +%F`),
  per **Readouts**, **Resolving "today"**.
- If Atlas returns an unauthorized error, publish the "setup needed" card with "Aspire Atlas
  needs a fresh sign in" and stop.
- A pass that finds nothing new publishes the page with "no new candidates this run" and the
  tiers searched.

## Creator-ads mode (CAS campaigns)

A campaign whose `campaign:{slug}-brief` body starts with `type: creator-ads` is a creator ad
campaign, set up by the **CAS campaign** section of SKILL.md, not by S1 to
S9. The main thread passes `campaign_type` `creator-ads` and the lane to fill when there is one.
Everything above applies, with these changes:

- **Lanes replace S1.** Each `campaign:{slug}-lane-{lane}` record (persona and casting filter,
  plus the shared `campaign:{slug}-criteria`) is one criteria set; score against its own lane.
- **One pool per lane.** Every finding carries `detail.lane`; each lane's target, in
  `campaign:{slug}-pool`, is three times its need. Fill the named lane, or the
  emptiest lane first when none is named, and stop each lane at its target. The dedupe set
  stays campaign-wide, so a creator sits in one lane only.
- **The setup check** reads `-brief`, `-criteria`, `-pool`, `-cadence` and a `-lane-*` record;
  missing any, return one line telling the main thread to run CAS campaign setup.
- **The cadence is the standing approval** for the marketplace and paid lookups on this
  campaign, in interactive runs too (SKILL.md, **Guardrails**). The weekly sync never launches
  discovery; it runs when the CM picks it.
- **The fit score is the campaign's match score.** Score every candidate with the one procedure
  in **CAS campaign**, **Creator Selection**, **The match score**, against their lane's
  concept, with the weights and settings in `match` in `campaign:{slug}-cas` (read it and `-terms` for this
  campaign only), so the shortlist and the campaign page show the same number for the same
  inputs. When `match` has a `basis`, the page says
  "Weights tuned {date} from {n} client decisions" in its About this data, else "Default weights". Budget vs target uses **Rates and terms**, **Expected cost** (the
  roster's offer, counter or agreed fee for a creator carried from an earlier round, else the
  calculator's target plus the uplift) and **Target rate**. The candidates' `roster` findings on the
  `cas-campaign-{profile}-` prefix, across the brand's campaigns, give those fees and past work.
  Past paid partners are a plain count here; the category read is vetting's (**Creator vetting**,
  **Creator-ads lanes**), and the campaign page uses it once vetting has screened the lane.
  Write the result in `detail.match` (`{score, band, factors, without, conflict, pastDeals,
  weights, scoredAt}`) with `fitScore` equal to `score`, and show the band and any competitor
  line on the card. The page shows the date of the run, and its strong and weak signals rank the
  lane's own pool. The dormant account cap (50 with no posts in the last 30 days) is part of
  that procedure. Discovery runs before the camera screen, so the score carries "Scored without
  talks to camera: no read yet" unless the finding's copied `talksToCamera` holds a read. Competitor
  work never changes the score: under `"flag"` the card shows "Works with {competitor}", and
  `"exclude"` leaves the creator out (**Excluded and no Instagram**). A creator with no hook rate
  stays in the pool, scored without it. The rubric in **Scoring** is for other campaigns.
- **Casting words.** The casting keywords and target cities are `casting` in the lane record
  (the campaign page's edits are pulled into it), used as saved, else derived from the lane's
  persona and casting filter: phrases specific to the lane, never a common phrase on its own
  ("worth it", "my students"). The **size band** is the follower range the lane's casting filter
  names, else the size line in `campaign:{slug}-criteria`, else 2,000 to 100,000. The **persona
  words** are up to four words from the lane's persona and casting filter that such a creator
  puts in a bio ("teacher", "student", "mom"), never saved; one matches a bio as a whole word,
  case ignored, plural included ("teachers"). About this data names each lane's band, persona
  words and keywords, marking each derived one "derived".
- **Sourcing order** per lane, below.
- **Ad figures on every card**, in the card's `stats` (the rates and the Meta counts) and `details`
  (past paid partners, talks to camera, partnership readiness, category, contact route, and Meta
  recommends), and in `detail.adFigures`, worded per **Creator card**, **Creator-ads details**. Write `detail.adFigures` with exactly these keys,
  each a number, list or string as Atlas returned it, and leave out a key Atlas holds nothing
  for: `hookRate`, `reelsInteractionRate`, `pastPaidPartners` (the names), `partnershipReadiness`
  ("Ready", "Partly" or "Not yet"), `isPaidPartnershipMessagesEnabled`, `views`, `interactions`,
  `reach`, `engagedAccounts`, `category` and `contactRoute` (the route in words, never the
  address). One more key, `talksToCamera` (`{score, speech, toCamera, explainer, analysedPosts,
  totalAnalysed, weights, minPosts, maxPosts, scoredAt}`), is the camera screen's read: discovery
  never writes it, and copies it unchanged into any new version of a finding that holds one. `get_cas_selection` reads them for the selection widget; it also accepts the
  Instagram names `reelsHookRate`, `pastBrandPartnershipPartners`, `totalViews`,
  `accountInteractions`, `creatorMarketplaceReach` and `creatorEngagedAccounts`, so a finding
  written earlier still shows. The figures:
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
  from 1 across the whole page. The file name "<Brand> Creator Discovery: <Campaign>" stays. The
  run's left-out creators close the page as **Excluded** (**Excluded and no Instagram**).
- **Decisions come from Gate 2**: the main thread writes the verdicts when it closes (**CAS
  campaign**, **Gate 2**).

### Sourcing order

Per lane, each step runs only while the lane is short of its target (`campaign:{slug}-pool`), and
the lane stops at the target:

1. Tiers 1 to 3, as above.
2. **Recommendation passes**, until the lane holds two thirds of its target. Skipped when tiers
   1 to 3 already reach that; without the cap they fill the whole pool.
3. **Talkers from the posts index**, up to the target.
4. Tier 4's index search, then tier 5's keyword and web passes.

The summary says, per lane, how many creators each step added and how many it left out, and
which recommendation passes ran (**In the summary** below).

### Recommendation passes

Three of Meta's rankings of marketplace creators for the brand are its strongest paid signal,
each its own pass. A regular campaign never runs them and never sends `recommendationType`.

**When.** Step 2 of **Sourcing order**: `high_ad_performance`, then
`most_ads_experience`, then `similar_brands`.

**The call.** One `search_creator_marketplace` per pass per lane, with no `keyword`:

- `networks: ["instagram"]`; the recommendation type is the keyword-less anchor.
- `instagram.filters`: `recommendationType`, the lane's `creatorCountries`,
  `creatorMinFollowers` / `creatorMaxFollowers` snapped outward from the lane's size band,
  `featuredInPaidAds: true`, `excludeMessagedCreators: true`, and `creatorLanguage` only when
  the lane or campaign criteria name a language in the enum.
- Never `similarToCreators` (the pair returns nothing), never `keyword`, and never `false` for
  a yes-only filter.

Poll each job and read its results through `search_creators` per **Creator brief**, **Atlas
quirks**. `excludeMessagedCreators` is best effort; the dedupe set keeps decided creators out.
`most_ads_experience` returning nothing is a valid result.

**Tier and source.** No new tier; `tierScheme` stays 2. A returned creator with a post Atlas
indexed before the pass started (the topic evidence `search_posts` answers it) is tier 4, anyone
else tier 5. The `source` names the pass:
`Meta: high ad performance`, `Meta: most ads experience`, or `Meta: similar brands`.

**Keyword passes.** A creator-ads tier 5 keyword call may add
`recommendationType: "high_ad_performance"`; its source is `Meta: keyword "{kw}" + high ad
performance`.

**Provenance, not points.** Record `detail.recommendationTypes` (every ranking that returned the
candidate); a creator two passes return is written once, with the first pass's source. They add
nothing to the fit score.

**In the summary.** Per lane: which passes ran and how many creators each returned. A pass that
returned nothing is named under Gaps as a gap line, never as an error.

### Talkers from the posts index

Step 3 of **Sourcing order**: creators who talk about the concept in their own analysed videos.
Read only; no credits. Every call is per campaign network (a `network` filter).

1. The posts: a `bool` with `"minimum_should_match": 1`, a `should` of `match_phrase` on `text`,
   `instagram.caption`, `tiktok.caption` and `analysis.transcript` for the lane's casting keywords
   (`casting.keywords`, else derived as above), and a `filter` on `network`, `mediaKind` `video`,
   `analysis.analyzedAt` exists, `postedAt` in the last 180 days and a `range` on
   `author.followersCount` with the lane's size band. Send it with `asProfileId`,
   `limit: 0` and `aggs` `{"authors": {"terms": {"field": "author.username", "size": 100}}}`:
   once with every keyword, which ranks the authors by matching posts, and once per keyword,
   which gives each author's source keyword: the keyword with the most posts among the buckets
   they appear in, else the first keyword. Posts with no author are in no bucket.
2. Leave out a reject record (**Excluded and no Instagram**), checked before the dedupe set;
   then skip the dedupe set, the brand's handles and every `competitor` handle. Read the rest,
   in rank order, with one `search_creators` per 100 authors, `limit: 100` (`terms` on
   `username`, and `network`; `fields` `followersCount`, `instagram.biography`, `tiktok.bioDescription`, and
   under `"exclude"` `instagram.pastBrandPartnershipPartners`). Keep an author only when Atlas
   holds their creator record on that network, its current `followersCount` is inside the band
   (the post's author count can be older), and their bio on that network holds a persona word.
   Under `"exclude"`, leave out competitor work, checking the bio and past paid partners from
   this read, not one of its own.
3. In rank order, keep an author only when Atlas holds at least `match.talksToCamera.minPosts`
   (default 20) analysed videos by them on that network, the camera screen's minimum: one
   `search_posts` on `author.username`, `network`, `mediaKind` `video` and `analysis.analyzedAt`
   exists, `limit: 1`, read from `totalHits` (`limit: 0` goes only with `aggs`). Stop counting
   once the lane is at its target; only authors who pass every check count.

Each is tier 4 with `source` `Atlas posts: "{keyword}"` (their keyword with the most matching
posts) and `detail.matchingPosts`, their bucket in the all-keyword call, so a post matching two
keywords counts once; the card's `details` show both. They are scored like every other candidate.

**In the summary.** Per lane: talkers added, and those left out per reason, each under the
first check it fails: no creator record, outside the band, no persona word in the bio, under the
video minimum.

### Excluded and no Instagram

**Excluded.** A creator a step returns is left out at sourcing, never written, when they have an
active `creator:*` reject record for this brand (**Rules** above, brand-wide rejects included),
or, under `match.competitors` `"exclude"`, their bio, past paid partners or a partnership marked
post names a saved competitor. Under `"flag"` (the default) a competitor's creator enters the
pool with the "Works with {competitor}" Badge. Under `"exclude"`, the competitor check runs on
the pool when the quota is set, and the step 5 re-score marks each match `detail.excluded` (the
reason), so it holds no slot (**The pool**) and is never screened or vetted. A re-score under `"flag"` writes it again without `excluded`.

The page closes with the Excluded creators (this run's left-out ones and the pool's
`detail.excluded` ones), after the lanes, in the Shortlist's `no`
group, which a lanes page names `"no": "Rejected or excluded"`: one `verdict` `no` card each, no
image or thumbs, `group` "Excluded · {lane} · {step}" (its `source`, the original one for a pool candidate), `reason` "Rejected
under the team's saved call: {reason}" or "Works with {competitor}". They are cards; only past the
100-card cap do they fold, first, per **The living page**. The chat reply's `Excluded:` list names
them all. Saved rejects no step returned stay off it. The page is the agency's, never the client's.

**No Instagram.** A CAS option runs as a Meta partnership ad from the creator's Instagram
account. A candidate with no Instagram account Atlas already holds stays in the pool with the
chip "No Instagram" in `details` and `detail.noInstagram: true`, and is never an option
(**Creator vetting**, **Creator-ads lanes**). Nothing is looked up to find one.

## Atlas quirks that apply here

Inherited from **Creator brief** and **Readouts**: `media` and the author's picture come back on
every hit, so project only the leaf paths a card shows; exclude stories with `exists mediaKind`; some
`/thumbnail` routes 404 on image posts; published pages cannot load `cdn.aspire.io` images, so embed them.
New for creator discovery: `search_creators` carries no post-level fields, so topic evidence always
needs a second `search_posts` call per candidate; `lookup_creators` has no status-check tool
(re-call it with the same item to re-read a `fetching` result); attribute it with
`asProfileId`.
