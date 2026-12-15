# Atlas tools

The Atlas tools this plugin calls, and the rules every call follows. A bold section name is
another part of this skill; `SKILL.md`'s **Sections** table names its file.

## Contents

- [The tools](#the-tools)
- [The context argument](#the-context-argument)
- [Ids](#ids)
- [Search](#search)
- [Freshness](#freshness)
- [Write shapes](#write-shapes)
- [Calibration kinds](#calibration-kinds)
- [Destructive tools](#destructive-tools)
- [After a widget](#after-a-widget)

## The tools

Load a flow's tools in one `ToolSearch` `select:` call under the prefix SKILL.md 1 found. A tool
missing from the server: say so in one line and carry on without it where the flow allows.

| Flow | Tools |
| ---- | ----- |
| Every run | `mint_run_id`, `get_status`, `list_my_profiles`, `list_my_organizations` |
| **Status** | `get_dashboard`, `get_onboarding_report`, `list_channels` |
| **Onboarding** | `create_profile`, `update_profile`, `connect_channel`, `list_channels`, `add_hashtags`, `list_hashtags`, `list_available_hashtags`, `get_brand_context`, `search_calibrations`, `append_calibration`, `supersede_calibration` |
| **Listening**, **Reports** | `get_brand_context`, `search_calibrations`, `search_posts`, `search_creators`, `search_insights`, `list_post_search_fields`, `list_hashtag_posts`, `append_insights`, `append_calibration`, `supersede_calibration`, `get_brand_theme`; `lookup_creators` for a named account (**Listening**, Account review) |
| **Discovery** | `get_brand_context`, `search_calibrations`, `search_creators`, `search_posts`, `search_insights`, `search_creator_marketplace`, `get_job_status`, `list_creator_marketplace_labels`, `append_insights`, `append_calibration`, `supersede_calibration` |
| **Vetting** | `get_brand_context`, `search_calibrations`, `get_brand_instruction`, `search_creators`, `search_posts`, `search_insights`, `lookup_creators`, `append_insights`, `append_calibration`, `supersede_calibration` |
| **Content review** | `get_brand_context`, `search_calibrations`, `get_brand_instruction`, `search_posts`, `search_creators`, `search_insights`, `lookup_posts`, `append_insights`, `append_calibration`, `supersede_calibration`, `retract_calibration` |
| Cards on request | `lookup_creators` or `lookup_posts` with `forceRefresh` off, at most twelve, only for creators or posts Atlas already holds |

`get_brand_instruction` is read only here: never call `set_brand_instruction`. `get_more_tools`,
when it appears, is never called.

## The context argument

Every Atlas call requires `context`: `[<runId>]` from `mint_run_id`, then 15 to 25 words, third
person, saying why the call is made, with no names of people, no handles and no credentials.
Example: "[aspire-20261215t090012-a3f9] Weekly insights report reading last week's posts for the
brand's linked Instagram account." Write a fresh one per call.

## Ids

- `asOrganizationId` (`org_…`) and `asProfileId` (a uuid) come only from this run's `get_status`,
  `list_my_*` or `create_profile` result. Tools reject slugs. `create_profile` takes
  `asOrganizationId` only; `get_job_status`, `list_creator_marketplace_labels`,
  `list_*_search_fields`, `list_my_*` and `mint_run_id` take neither.
- `entityId` in findings is the network's own id (`externalId` from a search hit), never a handle.

## Search

- **Creators** (`search_creators`): every hit carries the card fields (handle, name, followers,
  country, median views, engagement, picture) and `freshness` under `document.channels[]`. Ask for
  `fields: ["username"]` for a list; add `externalId`, `instagram.biography`,
  `tiktok.bioDescription` or `instagram.email` only when the answer shows them. Filter on
  `username`, `network`, `followersCount`, `country`, `verified`, `instagram.category`, and bio
  words with `match_phrase` on `instagram.biography` or `tiktok.bioDescription`.
- **Posts** (`search_posts`): list fields `externalId`, `url`, `postedAt`, `mediaKind`, `text`,
  `likeCount`, `commentCount`, `viewCount`, `saveCount`, `shareCount`, `author.username`; analysis
  fields `analysis.brandSafety`, `analysis.commentSentimentBreakdown`, `analysis.transcript`,
  `analysis.overlayText`, `analysis.emotionalAnalysis.tone`,
  `analysis.commercialAnalysis.featuredBrands`. With no card, `exclude: ["media",
  "instagram.account", "tiktok.account"]`. Filter on `author.username`, `network`, `postedAt`,
  `mediaKind`, `instagram.hashtags`, `tiktok.hashtags`, and caption words with `match_phrase` on
  `text`. Mentions only inside `nested`: `{"nested": {"path": "instagram.mentions", "query":
  {"terms": {"instagram.mentions.username": ["handle"]}}}}` (`tiktok.mentions` the same way).
  `exists mediaKind` drops stories. `queryText` makes a search semantic (seconds, top 1,000).
- **Insights** (`search_insights`): a run's findings with `prefix` on
  `detail.account_review.runKey`; a bare `runKey` filter is refused. Findings are tenant-wide, so
  always filter on the prefix. Every prefix here ends in `-` after the profile slug, and a result
  counts only when the rest of its `runKey` starts with a date (`YYYY-MM-DD` or an ISO week), so
  `acme-` never reads a sibling profile `acme-2`.
- `limit` is 1 to 100. `aggs` takes `terms` and `cardinality` only, never with `cursor` or
  `queryText`; sums come from paged hits. A count needs `limit: 1` and `totalHits`. Page with the
  previous call's `nextCursor`, re-sending the same filter. "Invalid projection" names a field: drop
  it and retry once. A path not listed here: read `list_post_search_fields` first, never guess.
- Atlas holds no paid-partnership field: a post with no paid label may still be paid, so never call
  it organic or unpaid.

## Freshness

`freshness {lastFetchedAt, newestPostAt, postsHeld, postsHeld30d}` on each channel of
`search_creators` and `list_channels` says how current Atlas's data is. A reply or page that cites an
account's data carries one freshness line per account: "@handle on Instagram: newest post Atlas holds
{date}, last fetched {date}." `lastFetchedAt` null reads "not fetched by Atlas yet"; no `freshness`
reads "freshness unknown". A window Atlas has not fetched reads "Atlas has no data for {window}",
never "no posts". Never exclude with a wildcard when the answer needs freshness.

## Write shapes

`append_calibration`, one fact; every part must hold or the call is refused whole:

```json
{"asProfileId": "<profile id>", "kind": "guideline", "key": "<namespace>:<slug>",
 "statement": "<one line, under 280 characters>",
 "detail": {"concern": "preference", "appliesTo": ["<flow>"], "body": "<prose>"},
 "provenance": "interview"}
```

`provenance` is `interview`, `web` (with `sourceRef`), `inferred` or `known-absent`.

`append_insights`, up to 100 findings under one `runKey`:

```json
{"asProfileId": "<profile id>", "runKey": "<the flow's run key>",
 "insights": [{"role": "account_review", "schema": "instagram", "entityKind": "post",
   "entityId": "<externalId>", "summary": "<one line>", "idempotencyKey": "<unique per finding>",
   "detail": {"kind": "action_item", "priority": "high", "rationale": "<why>",
              "evidence": ["<url or figure>"]}}]}
```

`schema` is `instagram` or `tiktok`; `entityKind` `account` or `post`. `detail.kind` is
`went_well`, `needs_improvement` or `action_item`; `rationale` is required; `priority` (`high`,
`medium`, `low`) only on an `action_item`. A flow's own fields go in `detail`, never `runKey`.

## Calibration kinds

| kind | detail (required fields) |
| ---- | ------------------------ |
| `brand_fact` | `{section, body}`; sections `brand_summary`, `brand_context`, `business_context`, `voice_and_content_ops`, `limits_and_gaps` |
| `user_fact` | `{role, relationship: in_house \| agency \| owner}` |
| `competitor` | `{handle, tier: a \| b, spellingVariants?}` |
| `partner` | `{handle, platform: instagram \| tiktok}` |
| `red_line` | `{action: block \| flag \| escalate, appliesTo[], body?}` <!-- red-line-check: defines the kind --> |
| `guideline` | `{concern: ceiling \| requirement \| preference, appliesTo[], body?}` |
| `policy` | `{area: escalation \| cadence \| routing, cadence?, body?}` |
| `decline` | `{topic, askedAt?}` |

**Keys** match `^[a-z0-9]+:[a-z0-9-]{1,48}$`: a namespace of letters and digits, a colon, then
lowercase letters, digits and hyphens. Turn capitals into lowercase and any other character into a
hyphen; drop doubled, leading and trailing hyphens. A `{slug}` from a campaign or list name is 30
characters at most. Read every page of `search_calibrations` (`limit` 100 is a page size).

**Creator keys** are `creator:{ig|tt}-{handle}`, one per creator per network: the handle lowercase,
each `.` written `-d` and each `_` written `-u` (`@jane.doe` is `creator:ig-jane-ddoe`, `@jane_doe`
is `creator:ig-jane-udoe`). The doubled, leading and trailing hyphen rule above does not apply to
creator keys: `@_jane` stays `creator:ig--ujane`. A handle of letters and digits only gets the key
the full Aspire Atlas plugin writes. If the part after the colon would pass 48 characters, cut it to
45. On any `key-exists` whose record names a different handle in `detail.body` (a key the full
plugin wrote for another creator, or a cut key), add `-2` (and on) until the key is free or holds
this handle. The exact
handle and network are always in `detail.body` (`handle: @{handle}; network: {network}`), and
readers match a creator's records by those two, across every `creator:` key, never by the key:
records the full plugin saved, which turns `.` and `_` into a plain hyphen, are found the same way,
and a change to one supersedes the record found.

**Flow-owned keys.** `review:` keys belong to **Content review** and `vetting:` keys to
**Vetting**; every other flow drops them. Every flow also drops keys it does not use that other
Aspire flows own (`applicantreview:`, `lastrun:`, `orchestrator:`, `program:`, `library:`,
`theme:`, `fees:`) and the campaign keys ending `-cas`, `-terms` or `-decision-defaults`, or holding
`-lane-`. None of them is a brand guideline.

**A brand red line** is a `red_line` record whose key starts with none of `review:`, `vetting:`
or `applicantreview:`. Content review alone also applies its own `review:rule-*` records.
<!-- red-line-check: defines the term -->

## Destructive tools

Each gets its own `AskUserQuestion`, naming the exact object, safe option first, run only on the
confirming option:

| Tool | Question | Options |
| ---- | -------- | ------- |
| `supersede_calibration` | Show the saved and the new wording. "Replace the saved fact?" | Keep current (Recommended) / Replace |
| `retract_calibration` | "Withdraw this saved fact from brand memory: *{statement}*?" | Keep it (Recommended) / Withdraw |

`supersede_calibration` takes the record's `ifVersion`. No flow here deletes a profile, disconnects an
account, removes hashtags or changes the brand instruction; send those asks to atlas.aspire.io.

## After a widget

Where the host draws an Atlas widget, the next thing said is one line, then nothing else that
needs the person until they act. Never in an unattended run.

| Tool | Needs a click | Line |
| ---- | ------------- | ---- |
| `get_status`, before an organization is picked | Yes | "Pick the organization above, then say continue." End the turn. |
| `get_status`, other calls | No | "The status card above is for reference. I'm carrying on with {next step}." |
| `connect_channel`, start or awaiting-selection | Yes | "Use the button above to sign in to {network}. I'll keep watching for it to finish." Then only the resume calls. |
| `get_dashboard` | No | "The dashboard above is for reference. I suggest {next step}: one question next." |
| `get_onboarding_report` | No | "The report above is for reference. I'm carrying on with {next step}." |
| `lookup_creators`, `lookup_posts`, when cards were asked for | No | "The cards above are for reference." |
| Any other widget | No | "The card above is for reference. I'm carrying on with {next step}." once per reply |
