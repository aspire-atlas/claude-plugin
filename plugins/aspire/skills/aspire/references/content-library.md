# Content library reference

Used by the **Content library** section of SKILL.md and by the `atlas-content-library` agent.
One searchable place for every piece of creator content about the brand, and what the brand is
allowed to do with each piece. The agent catalogs posts Atlas already holds, tags them, joins
the rights the brand has on record, answers questions about them, and publishes one library
page.

It reads the program contract in **Influencer program** (state model, pages, unattended runs) and reuses
the tagging and scoring of other flows rather than defining its own:

| What | Defined in |
| ---- | ---------- |
| Ad readiness score and its six components | **Ad reuse**, **Hook score** |
| Hook patterns | **Ad reuse**, **Hook patterns** (the list **Hooks and CTAs** also uses) |
| Retention proxy and the author's own median | **Ad reuse**, **Hook score** and **Candidate pool** |
| Frames, when the agent reads them | **Content review**, **Media: what the agent can and cannot see**, with the ad reuse sampling in **Ad reuse**, **What to read per candidate** |
| People on screen and what reuse would need cleared | **Post analysis**, **The page**, section 11, and its **Rules** |
| Brand safety categories | **Post analysis**, **The page**, section 8 (the 12 categories) |
| Topics creators talk about | **Market signal**, the `marketsignal:topics` record, when saved |
| Rights records | **Influencer program**, the `rights` record type, written by `atlas-content-sourcing` |

The main thread's part of this flow, moved from `SKILL.md` (only pointers changed). A bold section name
in it (**Readouts**, **Guardrails**, Phase 5) is found through `SKILL.md`'s **Sections** index.

## Contents

- [Content library (creator content about the brand, and the rights to use it)](#content-library-creator-content-about-the-brand-and-the-rights-to-use-it)
- [Scope: one program, or the whole brand](#scope-one-program-or-the-whole-brand)
- [Modes](#modes)
- [Approvals (main thread)](#approvals-main-thread)
- [Running the library (main thread)](#running-the-library-main-thread)
- [Collecting assets](#collecting-assets)
- [Tagging each asset](#tagging-each-asset)
- [Rights](#rights)
- [Expiring rights](#expiring-rights)
- [Worth requesting](#worth-requesting)
- [Query mode](#query-mode)
- [The library page](#the-library-page)
- [Asset findings](#asset-findings)
- [Delivery](#delivery)
- [Unattended runs](#unattended-runs)
- [What the library never does](#what-the-library-never-does)

## Content library (creator content about the brand, and the rights to use it)

Trigger: "content library", "what creator content do we have", "find unboxing videos of
{product}", "what's cleared for ads", "what can we use in ads", "which rights expire soon",
"update the content library". Requires a brand profile with a linked Instagram or TikTok
channel; a program is optional (without one, it covers the whole brand).

Before step 1, read this file (**Approvals (main thread)** and **Running
the library (main thread)**) and follow it. Launch `atlas-content-library` with `mode` `build`,
`query`, or `expiring` (inputs: tool prefix, `profile_id`, `profile_slug`, handles and networks,
program slug or `all`, `connections`, `recipient`, L1 to L3, the question for `query`). L1 picks
the content, L2 confirms the write, L3 the alert; ask them exactly as worded there
(**Guardrails**, Pickers). Worth-requesting rows and rights to renew hand off to **Content
sourcing**; the library never drafts a request.

### Schedule

Steps: the reference's Schedule. "Atlas program library refresh: {brand} - {program}" (weekly;
P9 "Weekly content library refresh" is the standing approval) and, for the whole brand, "Atlas
content library refresh: {brand}" (`library:cadence` is the standing approval), both `mode:
build`, `run: unattended`, scheduled only after one interactive build. Unattended runs never
ask, never write rights, and post only to the saved routing.

## Scope: one program, or the whole brand

The program is optional.

- **With a program**, the library holds the program's creators' posts plus everything else
  about the brand (tagged, mentioned, tracked hashtags), and rights come from that program's
  records first.
- **Without a program**, the library covers the whole brand. Rights come from every program's
  records. A post that no program holds a rights record or a deal for shows **No rights**.

Say the scope on the page header and in the summary: "{Program} content library" or "{Brand}
content library, all programs".

## Modes

| Mode | What it does | Writes to Atlas | Publishes |
| ---- | ------------ | --------------- | --------- |
| `build` | Collects, tags, joins rights, and republishes the library | `asset` findings, new or changed only, and the `page` finding on first publish, when L2 says save | The library page |
| `query` | Answers one question from the catalog with ranked result cards | Nothing | Nothing; returns cards and a filtered page link |
| `expiring` | Lists rights expiring within 30, 60, or 90 days and those expired in the last 30 | Nothing | Nothing; posts the alert when L3 says so |
| `build` with `run: unattended` | A scheduled refresh: build, republish, and the expiring-rights alert to saved routing | `asset` findings only when the program's cadence, or `library:cadence` for the whole brand, names the library (**Unattended runs**) | The library page |
| `sample` | The page from invented data (**Sample artifacts**, the agent brief) | Nothing | A sample page |

`run` is `interactive` (the default) or `unattended`. Older launch wording (**Readouts**, **Run
flag**) means `mode: build`, `run: unattended`.

`query` and `expiring` read the saved catalog. When no `asset` finding exists for the scope, or
the newest is more than 14 days old, say so in one line and recommend a `build` first; still
answer from what is saved.

## Approvals (main thread)

The agent asks nothing. The main thread asks these in one `AskUserQuestion` call, with the
**Reading the ask** confirmation, skipping what the user already said, and passes the answers in.

| # | Question | Options | Modes |
| - | -------- | ------- | ----- |
| L1 | Which content? | One option per active program, "All our programs and everything about {brand}" (Recommended when there is no program or several), and for `build` the window: "Last 180 days (Recommended)", "Everything Atlas holds", or typed. For `expiring`: "Next 30 days (Recommended)", "Next 60 days", "Next 90 days". | all but `sample` |
| L2 | Save the catalog to Atlas, so the team and scheduled runs can search it? | "Save (Recommended)", "Page only" | `build` |
| L3 | Post the expiring-rights alert to {channel} and email {recipients}? Only when routing is saved. | "Post (Recommended)", "Page only this time" | `build`, `expiring` |

The library's link is a `page` finding (key `library`, **Influencer program**, **Working state**). The
agent writes it itself on first publish under the same L2 approval as the catalog. On "Page
only" it writes nothing, so the next run publishes a new page; say so in the summary.

## Running the library (main thread)

Moved here from the **Content library** section of SKILL.md, which points at it.

### Run

1. Call `search_calibrations` (no filter, limit 100 per page, paged to the end,
   `includeSuperseded: true`) and keep the active `program:*-program` records. Pick the mode from
   the ask: a question about specific content is `query`; "what expires" is `expiring`;
   "build", "update", or a first run is `build`.
2. Ask L1 to L3 in one `AskUserQuestion` call, with the **Reading the ask** confirmation (`team`
   by default; `performance` and `creative` for "cleared for ads" or "what can we run"; `brand`
   for "is any of it risky"), skipping what the user already said. Headers and wording:
   - L1, header "Content": "Which content?" One option per active program (up to three), and
     "All our programs and everything about {brand}" (Recommended when there is no program or
     several). For `build`, a second question, header "Window": "Last 180 days (Recommended)",
     "Everything Atlas holds", or typed. For `expiring`, header "Horizon": "Next 30 days
     (Recommended)", "Next 60 days", "Next 90 days".
   - L2 (`build` only), header "Save": "Save the catalog and the page link to Atlas, so the
     team and scheduled runs can search it?" Options: "Save (Recommended)", "Page only".
   - L3 (`build` and `expiring`, only when the program's routing names Slack or email), header
     "Alert": "Post the expiring-rights alert to {channel} and email {recipients}?" Options:
     "Post (Recommended)", "Page only this time".
3. Launch `atlas-content-library` with the tool prefix, `profile_id`, `profile_slug`, the
   linked handles and networks, `mode`, the program slug or `all`, L1 to L3, the user's question
   for `query`, `connections`, and `recipient`, ending with the decision-audit line.
4. Relay the page link and the headline, and name the top results from the agent's
   `visual-data` block in text per **Visual output** (the posts are drawn only when the user
   asks to see them). Say once that rights shown come from the brand's records and agreed deals,
   and that the signed agreement decides paid use.
5. **Needs the main thread.** Relay any proposal for content sourcing as a line, never as a
   write. The library saves its own page link as a `page` finding under L2.
6. **Hand-offs.** When the agent lists assets worth requesting or rights to renew, offer once
   with `AskUserQuestion`, header "Next": "Request rights for these {n} posts?" Options:
   "Request rights (Recommended)", "Not now". The first launches `atlas-content-sourcing` with
   the asset list: `mode: rights` for the worth-requesting rows, `mode: renewal` for the rights
   to renew. The library never drafts a request itself.

### Schedule

Follow **Readouts**, Schedule, for the mechanics, and **Influencer program**, **8**, for the task name
"Atlas program library refresh: {brand} - {program}" (weekly), launching
`atlas-content-library` with `mode: build`, `run: unattended`. The P9 "Weekly content library
refresh" answer is the standing approval; it lets scheduled runs save `asset` findings. Show the
scheduled-run tools block in SKILL.md **1.6** with that answer, as 1.6 says.
Unattended runs never ask, never write rights, and post only to the saved routing. Schedule it
only after the library has been built once interactively and its `page` finding exists.

**The whole brand.** A library built for "All our programs and everything about {brand}" has no
P9 and no program routing. After its first saved build, offer once with `AskUserQuestion`,
header "Schedule": "Refresh the {brand} content library every week on {day} at {time}
{timezone}? Scheduled runs save the catalog to Atlas and post the expiring-rights alert where
you choose next, without asking each time." Options: "Schedule it (Recommended)", "Not now";
the free text takes another day or time. On "Schedule it", ask once, header "Alerts": "Where
should the library alert go?" (multiSelect): Published page + chat (always on); Slack channel
(type it); Email (type recipients). The confirm writes the
`library:cadence` calibration with `append_calibration` (`policy`, `{area: "cadence", cadence:
"weekly", body: "library weekly <DAY HH:MM>, <IANA timezone>", routing: "page; slack:#channel;
email:a@x.com"}` in the `program:{slug}-routing` body format, `provenance: "interview"`; a
`key-exists` follows the Phase 5 supersede rule) and creates the task "Atlas content library
refresh: {brand}", launching `atlas-content-library` with `mode: build`, `run: unattended`, and
program `all`. That record is the standing approval for the refresh, the `asset` findings, and
the alert. Prompt:

> Run the Atlas content library for {brand}, all programs, handles {handles and networks}.
> Launch atlas-content-library with mode build, run unattended, program all. Use the saved
> records. Read the date from the shell clock. Do not ask questions. Write no rights records
> and send nothing to creators.

## Collecting assets

Read only what Atlas holds. Never call `lookup_posts`, `lookup_creators`,
`search_creator_marketplace`, `start_business_discovery`, or `add_hashtags`.
Take field paths from **Atlas search**; call `list_post_search_fields` only for a path it does not list.

**Window.** Default the last 180 days, from the shell clock. On the first build for a scope (no
`asset` finding saved for it), read everything Atlas holds. A window the user typed wins. Cap a
run at 1,000 posts, newest first; when the cap is hit, say how many were left for the next run.

**Sources.** A post can come from several; keep them all in `sources`, listed in this order:

| Source | How it is found |
| ------ | --------------- |
| `program` | The author is on a program roster (the newest `roster` finding per creator, any stage from Agreed on, or a `deliverable` finding with this `postId`), and the post is a matched deliverable, tags or mentions the brand, carries a tracked hashtag, or names a catalog product. A roster creator's unrelated posts stay out. |
| `tagged` | `search_posts` where the mentions field names one of the brand's handles. |
| `mention` | `search_posts` where the caption or transcript matches the brand's name, a handle, or a catalog product name (`match_phrase`). |
| `hashtag` | `list_hashtags` for the watch list, then `list_hashtag_posts` for every tracked hashtag on each network, paged with the cursor, `since` and `until` set to the window. `hashtag-not-tracked` and `no-linked-channel` are normal states. |

Every `search_posts` call keeps `exists mediaKind` (no stories), excludes the brand's own
handles and every saved `competitor` handle, and pages with the cursor. Dedupe on the
network's post id. `search_creators` reads each author's followers and profile picture once
per run.

Project `postedAt`, `text`, `url`, `author.username`, `author.followersCount`, the metrics,
`mediaKind`, `media` (container), `instagram.mediaProductType`, `instagram.mediaAudioType`,
the mentions and hashtags, and
`analysis.transcript`, `analysis.overlayText`, `analysis.brandSafety`,
`analysis.commercialAnalysis.featuredProducts` and `featuredBrands`.

## Tagging each asset

Tag from fields Atlas holds and from frames the agent viewed. A tag with no evidence is left
empty and counted under gaps, never guessed.

| Tag | Rule |
| --- | ---- |
| Format | Reel, TikTok video, feed video, image, or carousel, from `instagram.mediaProductType` and `mediaKind`. |
| Products | Match each product name from every `program:{slug}-catalog` in scope, and the products named in `brand:summary` and `brand:business-context`, against the caption, `analysis.transcript`, `analysis.overlayText`, and `featuredProducts`. Keep which field matched. A product seen only in frames counts when the agent viewed the frame, with its time. |
| Themes | One or two from: unboxing, review, tutorial or how-to, get ready with me, day in the life, haul, comparison, in use (recipe, workout, routine), before and after, lifestyle, testimonial. Add the brand's `marketsignal:topics` names when saved. From the caption, transcript, and overlay text. |
| Hook pattern | One pattern from **Ad reuse**, **Hook patterns**, read from the first three seconds of the transcript and overlay text, or from frames when read. Video only. No transcript, overlay text, or frames: untagged. |
| Ad readiness score | The **Ad reuse** **Hook score**, out of 100, with its six components and their evidence. Video only; images and carousels show "Not scored: no hook timing". See **Scoring at library scale**. |
| People on screen | Per **Post analysis**, section 11: how many people, their roles (the creator, others, possible minors), and names only when the caption, on-screen text, transcript, or the account names them. Never identify a person from a face alone. From frames when read; otherwise from the caption and transcript, marked "not checked on screen". |
| Reuse needs | What a reuse cut would need cleared: others' likeness, trademarks on screen, and the audio (`instagram.mediaAudioType` original or licensed, or "unconfirmed"; "music rights unknown" when music is present). A checklist for the brand's legal team, not legal advice. |
| Brand safety | Atlas's `analysis.brandSafety` categories at medium or higher, one semantic `search_posts` per brand red line (**Atlas tools**, Calibration kinds) (its body as `queryText`, filtered to the catalog's post ids, skipping `review:` and `applicantreview:` keys), and any saved competitor named or in frame. `clear`, `flag` (named flags), or `block` (a `block` red line hit or a competitor). |
| Source | Per **Collecting assets**. |

### Scoring at library scale

The full hook score needs frames. A library holds hundreds of posts, so:

1. **Every video** is scored from fields: hook by 3 seconds and brand by 3 seconds from timed
   transcript lines and overlay text, works without sound from overlay text, the retention
   proxy from views per follower against the author's own median (or saves plus shares per
   view), the standalone segment from transcript timing, ready for paid from disclosure,
   competitors, red lines, and music. A component with no data scores zero and is listed as
   missing; the page shows it as "not available: {reason}", never as 0 (**Page standard**,
   section 8). Basis `fields`.
2. **The top 12 new or changed videos by field score** in each build are then read with frames
   per **Ad reuse**, **What to read per candidate**, and rescored. Basis `frames`. View every
   frame extracted. People on screen come from these frames too.
3. **Older posts keep their score.** A post more than 30 days old whose saved `asset` finding
   has a score keeps it, unless its tags changed. Metrics settle after about a month.

The page shows the basis next to each score ("from frames" or "from transcript and fields").

## Rights

The library reads rights. It never writes them: `rights` findings belong to
`atlas-content-sourcing` (**Influencer program**, **Working state**).

**Read**, with `search_insights` on the prefix `program-{profile}-{slug}` (or `program-{profile}-`
for the whole brand), paged to the end, newest first, filtered on `detail.recordType`:

- `rights`: the newest finding per post and grant (by `detail.recordedAt`).
- `terms`: the newest agreed deal per creator (`status` agreed).
- `deliverable`: posts matched to a creator's deal (`postId`, `postUrl`, `status` posted).
- `roster`: who is on each program and at what stage.

Also read `search_insights` on the prefix `creator-brief-{profile}` for deliverables that asked
for rights, as **Ad reuse** does.

**The rights status per asset**, first match wins per usage:

| Status | When | Badge |
| ------ | ---- | ----- |
| Paid usage, Whitelisting, Organic repost | A `rights` finding with `status` granted for that usage and `expiresAt` in the future (or none set) | The usage, the channels, and "until {date}"; "Get this in writing" when `inWriting` is false |
| From the deal | No grant for that usage, but the creator's deal includes it and the post is one of their matched deliverables. The deal is the newest agreed `terms` finding, or the program's terms for the creator's type when none exists (**Influencer program**, **Who owns a deal**). `usage` with `usageDays` and `usageChannels`; whitelisting when `whitelisting` is true, with `whitelistingDays` | The usage, the channels, "from the deal", and the end date: the post date plus `usageDays` (or `whitelistingDays`), or "no end date in the deal" |
| May be covered by the deal | A roster creator's post in the deal's term that the tracker has not matched to a deliverable | "Check the deal": never shown as cleared |
| Requested | A `rights` finding with `status` requested or renewal requested, or a creator brief deliverable that asked for rights | "Requested {date}" |
| Countered | `status` countered: the creator answered with different terms or a fee | "Creator countered {date}" |
| Wanted | `status` wanted | "Wanted" |
| Declined | `status` declined | "Declined {date}" |
| Expired | `status` expired, or a grant or deal end date in the past | "Expired {date}" |
| No rights | None of the above | "No rights" |

Rules:

- **Rights are never assumed.** Only a record or a matched deliverable clears an asset. A
  `paid` or `ambassador` program type alone clears nothing.
- **Cleared for ads** means a current Paid usage or Whitelisting, from a grant or from the
  deal. Organic repost alone is "cleared for organic", shown apart.
- **The deal is derived, not recorded.** Rights from the deal show "from the deal" and are never
  written as `rights` findings. When the brand wants deal rights tracked like grants (renewals,
  expiry alerts in sourcing), say so under "Needs the main thread" as a proposal for
  `atlas-content-sourcing`; never write them.
- **Disagreement is shown.** When a grant and the deal disagree (a declined request for a post
  the deal covers, different channels, different end dates), show both and mark the asset
  "Records disagree" for the team to settle.
- **Channels** come from the grant, or from the deal's `usageChannels`. A deal without them
  shows "channels not stated in the deal".
- Show usage, channels, and end dates only. Never show a fee, the budget, or a maximum
  (**Influencer program**, **7**).
- Instagram's paid partnership label and signed contracts are not held in Atlas: list them under
  gaps, never as absent.

## Expiring rights

From the joined rights, every grant or deal end date within the horizon from today (the shell
clock, in the cadence timezone when there is one): 30 days, 60 days, or 90 days, plus the ones
expired in the last 30 days. Per row: the asset, the creator, the usage and channels, the end
date, days left, whether it is cleared for ads, and its ad readiness score. Sort by end date.

Each row ends with the next move, as a hand-off: "Renew with @{handle}" for the ones worth
keeping (cleared for ads, or ad readiness 60 and up), "Pull from ads by {date}" for the rest.
Renewal requests are `atlas-content-sourcing`'s job; the library only lists them.

## Worth requesting

Assets the brand should ask rights for: video, ad readiness score 60 or more and in the top
quarter of the library's scored videos, brand safety not `block`, no current rights (or organic
repost only), not declined in the last 90 days, and the author not a competitor. At most 12,
by score. Each row: the asset, the score with its two strongest components, the hook pattern,
the products, and what reuse would need cleared. The list hands off to
`atlas-content-sourcing` for rights requests.

## Query mode

The launch carries the user's question in their words. Turn it into filters, show the filters
read back in one line, and answer from the catalog:

| Filter | Values |
| ------ | ------ |
| Product | A catalog or brand product name |
| Format | Reel, TikTok video, feed video, image, carousel, or "video" |
| Theme | From the theme list |
| Creator | A handle |
| Rights | No rights, requested, countered, cleared for organic, cleared for ads, paid usage, whitelisting, from the deal, expired |
| Expiring | Within N days |
| Ad readiness | A minimum score |
| Date | Posted after or before |
| Source, network, safety | As tagged |

A word the filters cannot hold ("with a dog", "outdoors") runs one semantic `search_posts` with
that text as `queryText`, filtered to the catalog's post ids; those results are labelled
"matched by search, not by a tag".

Rank: every filter matched first, then ad readiness, then newest. Return at most 12 result cards
(media, creator, posted date, format, products, theme, hook pattern, score, rights badge, end
date, link). Zero results: say which filter emptied the list and the nearest match without it.
When the library page exists, add its link with the filters in the address, built from the
facets in **The library page** (`#product=…&rights=Cleared%20for%20ads`), so the page opens
filtered. A filter the page has no facet for stays out of the address. So does a value its facet
does not hold, unless a wider value holds every result: "within 45 days" becomes `Within 60
days`, a minimum score of 70 becomes `60 and up`, and "video" stays out. A creator filter goes in
the search box's key (`#q=handle`). The summary names each filter the link widens or leaves out,
so the reader knows the page shows more than the answer.

## The library page

Title "<Brand> {Program} Content Library", or "<Brand> Content Library" for the whole brand.
Republish to the same link: the newest `page` finding with key `library` on the program's
prefix, or on `content-library-{profile}` for the whole brand. None yet: publish a new page and
write its `page` finding (**Asset findings**).

The page uses the **Dashboard** template and answers question code P3. Return its page data and
fill it per `skills/page-standard/templates.md` (sections 1, 2, 7 and 8); write no HTML. The
template sets the order, the blocks, the mark and the footer (**Artifact standard**). Put a saved
`theme:brand-{profileId}` or `theme:brand` as **Theme** **Reading** picks in the data's `theme`;
render for `recipient` per **Recipient lens**. The grid's filters are the template's `filters` part, which runs on the cards
in the page, so the page is published with no capabilities (`live.capabilities` is `{}`). The
shared rules are **Influencer program**, **7**, **Pages on the Dashboard template**, which this
page follows without a team part.

**An empty library.** With no asset to show, leave `live` and `sections.posts` out altogether:
the fill script refuses filters with nothing to filter, and a `live` with no part. The `answer`
says no creator content was found, the first gap names the sources searched and that indexing
may still be running or the window is too narrow, and the one action is the next refresh.

What goes in each field:

- **`title`**: "Which posts do we still have rights to, and when do they expire?", or the
  user's own question in `build` when they asked one. **`answer`**: how many posts are cleared
  for ads out of how many, and how many of those end within 30 days, with the move ("9 of 24
  creator posts are cleared for ads, and 3 of those end within 30 days: renew 2 and pull 1").
  **`takeaway`**: the cleared share, or the count worth requesting.
- **`scope`**: `reader` from `recipient`, the scope (the program, or the whole brand) and the
  window as `range`, `question` `P3`, the brand's handles and every creator with a card in
  `accounts`, and the posts cataloged per platform.
- **`figures`**: Cleared for ads, ad rights ending within 30 days, and Worth requesting, each
  against the last build, the 60 and 90 day counts, or the scored videos. **`sections.kpis`**:
  assets in the library, cleared for organic only, requested or countered, expired in the last
  30 days, and no rights, each against the library's size or the last build.
- **`insights`**: the three findings that most change what the reader does. The first carries
  the chart: posts by product, one bar per product (the five with the most posts, then "Other"),
  stacked by rights (Cleared for ads, Organic only, In progress, No rights). Posts by format and
  by rights status are given in words or as tiles.
- **`actions`**, soonest end date first: one per expiring right from **Expiring rights**, "Renew"
  with @{handle} or "Pull" @{handle}'s post from ads by {date}, with `job` `content-sourcing` for
  a renewal and `content-library` for a pull (the team takes the ad down, and the next refresh
  shows the right as ended); then "Request" rights to the worth-requesting videos as one action (`job`
  `content-sourcing`); then the next refresh. Past twelve, the twelfth counts the rest.
- **`decisions`**: each "Records disagree" asset, for the team to settle, and nothing else. The
  library decides no rights.
- **`sections.posts`**: the grid, one card per asset, up to 100. The primary lens sets the one
  order the cards print in: `team` puts cleared for ads first, by ad readiness, then every other
  asset by ad readiness, then newest; `performance` and `creative` put cleared for ads first, then
  worth requesting; `brand` puts `block` and `flag` first. Each card:
  - `href`, `account`, `postedAt`, and `image` (**Creator card**, **Images**, page profile,
    `thumb@96x171`) with its `alt`.
  - `metrics` and `missing` per the P3 row of the required metrics, and `usual` from the author's
    own median.
  - `why`, in this order and within its 200 characters: the format; the rights badge from
    **Rights**, with its channels and end date; the ad readiness score with its basis ("from
    frames" or "from transcript and fields"), or "Not scored: no hook timing"; then "Worth
    requesting", a safety flag by name, "Get this in writing", or "Records disagree" when one
    applies. For the `brand` lens, people on screen and reuse needs come before the score. Past
    200 characters, cut from the end of that order and keep the format, the rights badge and its
    end date: the card's tags still carry what was cut.
  - `tags`, the card's filter values (below).
- **`live.filters`**: `target` `posts`, `search` true (the box searches each card's handle, date
  and `why`), and these facets. A card carries every value that is true of it:

  | Facet (`key`) | Label | Values |
  | ------------- | ----- | ------ |
  | `product` | Product | Each product tagged, up to six a card |
  | `format` | Format | Reel, TikTok video, Feed video, Image, Carousel |
  | `theme` | Theme | The one or two themes tagged |
  | `rights` | Rights | "Cleared for ads" and "Cleared for organic", plus the status that applies: Paid usage, Whitelisting, From the deal, Requested, Countered, Wanted, Declined, Expired, No rights |
  | `expires` | Rights end | "Within 30 days", "Within 60 days" and "Within 90 days", each one the end date falls in; "Expired in the last 30 days" |
  | `next` | Next move | Worth requesting, Renew, Pull from ads, Check the deal, Get this in writing, Records disagree |
  | `readiness` | Ad readiness | "60 and up" and "80 and up", each one the score reaches; "Under 60"; "Not scored" |
  | `safety` | Safety | Clear, Flag, or Block, and "Flag or block" on both of the last two |

  The three shelves the page used to draw are filter values: Rights "Cleared for ads", the Rights
  end buckets, and Next move "Worth requesting". The address keeps the filters as
  `#{key}={value}`, joined by `&`, with the value as the table words it
  (`#rights=Cleared%20for%20ads&expires=Within%2030%20days`). For the `brand` lens the page link in
  the summary ends `#safety=Flag%20or%20block`.
- **`evidence`**: how many assets are cleared only by an agreed deal; expired rights from the last
  30 days, linked; the expiring rows past the twelve actions, counted; assets past the page's
  cards, counted (below); and a link to the sourcing page when its `page` finding exists.
- **`gaps`**: the three that most change what the reader can conclude, from: untagged counts per
  tag, videos scored from fields only, sources not tracked, and what Atlas does not hold (signed
  contracts, the paid partnership label). The rest go in the chat summary.
- **`method.notes`**: what "cleared for ads" means and where rights come from, how ad readiness was
  scored and on what basis, and the order of the cards with the filters the page offers.
- **`footer`**: `updated` from the shell clock; one `freshness` entry per cited account; `notes`
  holds "Rights shown are what your records and agreed deals say. Check the signed agreement
  before paid use." and the images-are-a-snapshot line; `source` is the source line with the team
  audience line (**Artifact standard**).

**Past the page's cards.** The page holds 100 cards and cites at most 120 accounts. A library
with more shows every asset that is cleared, expiring within 90 days, or worth requesting first,
then the highest-scored, and counts the rest in one evidence line ("212 more posts are in the
library; ask for them by product, creator or date"). Query mode answers from the whole catalog.
Keep images under the budgets in **Creator card**, **Images**: when the fill refuses the page on
`page-size`, drop images from the lowest-scored cards first and say so under `gaps`.

**What the template does not carry**, so the page leaves it out: a sort (newest, ad readiness,
end date); filters by creator, network, source, hook pattern and posted date (the search box finds
a handle; query mode answers the rest); a minimum score or a day count typed by the reader (the
buckets above stand in); the chips on each card (a card shows its tags' facts in `why`); and the
second and third bar charts.

## Asset findings

Written only in `build` with L2 "Save", or in an unattended run when the cadence names the library. Never in
`query`, `expiring`, or `sample`.

`append_insights` per **Influencer program**, **Working state**: role `account_review`, runKey
`program-{profile}-{slug}-{YYYY-MM-DD}`, kind `went_well`, anchored to the creator's
account (`entityKind` `account`, `entityId` the network's own account id, `schema` the network),
in batches of 50. Without a program the runKey is `content-library-{profile}-{YYYY-MM-DD}`
(**Influencer program**, **Brand-wide library**) and `detail.program` is left out. The Program manager's
dispatch and the program dashboard read these too, so a brand-wide build keeps every program's
library current.

Write a finding only for an asset that is new, or whose tags changed since its newest finding:
products, themes, format, hook pattern, people on screen, safety, or source changed, or the ad
readiness score moved 5 points or more. Unchanged assets are not written again.

`detail` carries the **Influencer program** fields (`recordType` `asset`, `program`, `recordedAt`, `by`
`atlas-content-library`, `postUrl`, `postId`, `handle`, `network`, `format`, `products`,
`themes`, `hookPattern`, `adScore`, `peopleOnScreen`, `safety`, `sources`) and adds:

| Field | Holds |
| ----- | ----- |
| `postedAt` | The post's date |
| `adScoreParts` | The six components, each with its points and evidence, or "missing" |
| `adScoreBasis` | `frames`, `fields`, or `not scored` |
| `productEvidence` | Per product, the field or frame time that matched |
| `reuseNeeds` | Likeness, trademarks, audio, as short lines |
| `captionExcerpt` | The first 120 characters of the caption |
| `recipient` | `{team, decision}` of the primary lens |

**The `page` finding.** On a first publish (no library `page` finding in scope), write one
`page` finding in the same `append_insights` call: `detail.key` `library`, `url`, `title`,
anchored to the brand's own account on its first linked network, `idempotencyKey`
`page-library-{scope}`.

Rights are never stored on an asset. They are joined at read time, so a new grant shows on the
next run without rewriting the catalog. `idempotencyKey`:
`asset-{network}-{postId}-{YYYY-MM-DD}`.

## Delivery

Read `program:{slug}-routing`. For the whole brand, read only the `routing` saved in
`library:cadence`; with none, or only `page`, the run is page only.
The page and chat summary always ship. Slack and email follow **Readouts**, **Delivery**: one
message with the counts expiring within 30 days, the five soonest (creator, usage, end date),
anything newly cleared for ads since the last run, and the page link. Interactive runs post only
on L3 "Post"; unattended runs post on the P8 standing approval (for the whole brand, the
`library:cadence` confirm). Never post to a destination
that is not saved. No rights expiring and nothing new: unattended runs still republish and skip
the message.

## Unattended runs

Follow **Influencer program**, **9**, and **Readouts**, **Scheduled (unattended) runs**:

- Never ask, never decide, never write a `rights` finding, never draft or send a message to a
  creator.
- Resolve the date from the shell clock in the cadence timezone.
- Collect, tag, join, republish to the link in the library's `page` finding, and post the
  alert to the saved routing. The republish is silent, so each run refreshes the source line's as-of
  time (**Artifact standard**).
- Write `asset` findings only when `program:{slug}-cadence` names the library (`library
  weekly`, the P9 "Weekly content library refresh" answer), or, for the whole brand, when the
  `library:cadence` calibration is saved (**Content library**, Schedule, in SKILL.md). Without
  it, republish and alert, write nothing, and say "Library refresh is not in the saved
  schedule: nothing saved" in the summary.
- No library `page` finding yet: publish nothing new, write nothing, and end with "Run the
  content library once from /aspire:aspire to create the page." Tasks are scheduled only after
  the page exists (**Influencer program**, **8**).
- Program records missing (a program run only; the whole brand needs none), or Atlas
  unauthorized: the "setup needed" card from **Influencer program**, **9**.

## What the library never does

- Look up, fetch, or discover posts or creators, or add hashtags to the watch list.
- Write any record type but `asset` and its own `page` finding, or change a `rights`, `terms`,
  `deliverable`, or `roster` finding.
- Show a post as cleared without a record or a matched deal.
- Name a person from their face, or show a fee or another creator's terms.
- Draft a rights request. It lists what is worth requesting and hands off to
  `atlas-content-sourcing`.
- Touch a creator ad campaign's records.
