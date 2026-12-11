# Readout reference (daily and weekly)

Shared by the `atlas-daily-insights-report` and `atlas-weekly-insights-report` agents (formerly
`atlas-daily-readout` and `atlas-weekly-readout`; a scheduled task naming an old agent means the
new one) and by the **Readouts**
section of SKILL.md. Holds the calibration set, metric definitions, page structures, delivery
mechanics, and the rules for scheduled (unattended) runs.

The main thread's part of this flow, moved from `SKILL.md` (only pointers changed). A bold section name
in it (**Readouts**, **Guardrails**, Phase 5) is found through `SKILL.md`'s **Sections** index.

## Contents

- [Readouts (daily and weekly performance digests)](#readouts-daily-and-weekly-performance-digests)
- [Why readouts exist](#why-readouts-exist)
- [Readout calibrations (shared brand memory)](#readout-calibrations-shared-brand-memory)
- [Data pull (both agents)](#data-pull-both-agents)
- [Meta Ads enrichment (optional, both agents)](#meta-ads-enrichment-optional-both-agents)
- [Resolving "today" (both readouts)](#resolving-today-both-readouts)
- [Daily readout](#daily-readout)
- [Daily launch pulse (campaign window)](#daily-launch-pulse-campaign-window)
- [Weekly readout](#weekly-readout)
- [Page mechanics](#page-mechanics)
- [Delivery (Slack and email)](#delivery-slack-and-email)
- [Scheduled (unattended) runs](#scheduled-unattended-runs)
- [Main thread: the run and the launch pulse](#main-thread-the-run-and-the-launch-pulse)
- [Scheduling (main thread)](#scheduling-main-thread)
- [Atlas quirks that apply here](#atlas-quirks-that-apply-here)

## Readouts (daily and weekly performance digests)

Trigger when the user asks for a daily or weekly readout, "what happened yesterday", "how did last
week go", a weekly social report, a recurring digest, or to schedule any of these. Requires at
least one linked channel with indexed posts. Before anything, read this file
(**Readout calibrations**, **Main thread: the run and the launch pulse**, **Scheduling (main
thread)**, **Delivery**) and follow it.

### Setup

The six readout keys are shared brand memory. Ask the missing R1 to R6 one at a time, never in
plain text, exactly as worded in the reference; R2 is the standing approval to deliver (it covers
R6 destinations). One batch confirmation writes; changes are supersedes, one confirmation per key.

### Run

Ask "Which insights report?", then launch `atlas-weekly-insights-report` and/or
`atlas-daily-insights-report` (run mode `interactive`, `recipient`, a window only if the user
named one, and the `storyline` pass per **Main thread: the run and the launch pulse**; never pass
"today" or an assumed date). The agents add Meta Ads figures on their own
when the connector is live (`readout.md`, **Meta Ads enrichment**); never hold a run for it.
Pass the user's ask, verbatim, as `meta_request`, and nothing else in it. Relay each summary,
page link, and resolved window; confirm delivery ("Post to {channel} and email {recipients}?")
when an agent asks.

### Launch pulse

While a campaign window is open, the daily readout adds a launch pulse. Offer it after a campaign
brief or when the user asks how a launch is landing: one question call, one write confirmation
for `campaign:{slug}-pulse`. It rides on the daily schedule; readout setup must exist first.

### Schedule (two schedules, one pass)

After the first successful run, or on request, offer "Set up the recurring schedules now?" and
follow `readout.md`, **Scheduling (main thread)**: UTC cron from `policy:readout-cadence`, the
session's scheduled-task tools (never local cron), replace old-named tasks, one confirmation for
both. Show the always-allow block in SKILL.md **1.6** with that confirmation, which names it
as 1.6 says. Tell the user three things: the tasks run in fresh sessions, so Aspire Atlas (and
Slack or email, if routed, and Meta Ads for its optional block) must be enabled for scheduled
tasks, each with only the tools 1.6 lists on Always allow; approval must be "Automatically approve"; the task
can be paused or edited from the scheduled tasks list. Readouts deliver only to
destinations saved in setup. Unattended runs never ask questions;
with setup incomplete they publish a "setup needed" card and stop.

## Why readouts exist

Onboarding asks every brand how findings should reach them (`policy:cadence`) and what a good
week looks like (`target:weekly-health`). Readouts are the consumers of those answers. They
turn Atlas data into a short, recurring account of what changed, whether it matters, and what
to do, and they save what they find so the next run can say what changed since the last one.

## Readout calibrations (shared brand memory)

Readout preferences live in Atlas calibrations, never in local notes, so a scheduled run,
a teammate, or a new session picks them up without asking again. All are written with
`append_calibration`, `provenance: "interview"`, `statement` under 280 characters, prose in
`detail`. `key-exists` on write follows the supersede rule in SKILL.md Phase 5.

Before asking anything, call `search_calibrations` (no filter, limit 100 per page, paged to the end,
`includeSuperseded: true`) and skip any question whose key is already occupied.

| # | Question (via `AskUserQuestion`) | Options | kind | key | detail |
| - | -------------------------------- | ------- | ---- | --- | ------ |
| R1 | When should readouts arrive? Give the daily time, the weekly day and time, and your timezone. | 1) Daily 8:00, weekly Monday 8:00, my timezone (Recommended); 2) Daily 7:00, weekly Friday 16:00; 3) I'll set the times (type them) | `policy` | `policy:readout-cadence` | `{area: "cadence", cadence: "daily+weekly", body: "<daily HH:MM>, <weekly DAY HH:MM>, <IANA timezone>"}` |
| R2 | Where should each readout land? (multiSelect) | 1) Published page + chat summary (always on); 2) Slack channel (type the channel); 3) Email (type the recipients) | `policy` | `policy:readout-routing` | `{area: "routing", body: "page; slack:#channel; email:a@x.com,b@x.com"}` |
| R3 | What counts as worth flagging? | 1) 25% above or below the 28-day median (Recommended); 2) 50% swing only; 3) I'll set thresholds (type them) | `guideline` | `guideline:readout-thresholds` | `{concern: "preference", appliesTo: ["readout"], body: "<threshold rule>"}` |
| R4 | Which metric should lead every readout? | 1) Engagement per post; 2) Reach and views; 3) Saves and shares; 4) Follower growth | `guideline` | `guideline:readout-focus` | `{concern: "preference", appliesTo: ["readout"], body: "<metric>"}` |
| R5 | What should interrupt you between scheduled readouts? | 1) Red-line hits only (Recommended); 2) Red-line hits and a 50%+ drop in the lead metric; 3) Nothing, wait for the schedule | `policy` | `policy:readout-escalation` | `{area: "escalation", body: "<rule>"}` |
| R6 | Who reads the weekly readout? The first one picked leads the page; each other gets a line on it and its own bullets in the summary. (multiSelect) | 1) Our social team (tactical) (Recommended); 2) Leadership (outcome first); 3) Product and product marketing (parity and messaging); 4) Growth (creator and channel efficiency). A reader may carry its own destination in the free text field, for example "product > slack:#product-feedback" | `guideline` | `guideline:readout-audience` | `{concern: "preference", appliesTo: ["readout-weekly"], body: "primary: <lens>; lenses: <lens>[><destination>], ..."}` |

Rules:

- One `AskUserQuestion` per question, in order. The tool adds its own free text field; never add
  "Other" or "Skip".
- R2 doubles as the **standing approval to deliver**. Say so in the confirmation: "Scheduled
  runs will post to {channel} and email {recipients} without asking each time." Only on that
  confirmation may an unattended run send anything.
- Confirm the batch once before writing (Guardrails: one confirmation may cover a batch of the
  same kind). Then write all six.
- R6 is the readouts' saved reader; in a person's own interactive run, their own default reader
  can override it. An interactive run's save choice goes on `lastrun:daily-insights-report` or
  `lastrun:weekly-insights-report` (**Orchestration contract**, **2**, Saved answers).
- R6 lenses are `team`, `leadership`, `product`, `pmm`, and `growth` (**Recipient lens**).
  Option 3 saves both `product` and `pmm`. A destination named on a lens is covered by the R2
  standing approval; say so in the same confirmation. A saved R6 in the older wording maps as:
  "The social team" is `team`, "Marketing leadership" is `leadership`, "Both" is `team` then
  `leadership`.
- If `target:weekly-health` (onboarding question 10) exists, reuse it as the benchmark row on
  the weekly page. Do not re-ask.
- A teammate re-running setup sees the saved answers and is offered "Keep as saved
  (Recommended)" / "Change" per item. Changes go through `supersede_calibration` with its own
  confirmation.

**In the main thread.** Call `search_calibrations` with `asProfileId` = `profile_id`. If all six
keys are present, skip to the run: tell the user in one line that the saved setup is being used
and offer "Change setup" as an option on the run question. Otherwise ask the missing questions
R1 to R6, one `AskUserQuestion` each, in order. Daily and weekly are configured together in this
one pass; the only per-cadence answer is the time in R1 and the readers in R6. Never ask in plain
text. Never skip a question the user has not answered or declined. The R2 standing approval
covers any destination named on an R6 reader too; say so in the batch confirmation. Confirm the
batch once with `AskUserQuestion` ("Save these readout preferences for {brand}? Everyone on the
team and every scheduled run will use them."), then write all answers with
`append_calibration`, `provenance: "interview"`. A teammate changing a saved answer is shown
current vs new, and each change uses `supersede_calibration` with the Destructive tools
confirmation, one confirmation per key.

## Data pull (both agents)

Filter-only path, no `queryText`, unless noted. Every call carries a `context` argument
(`[<runId>]`, then 15 to 25 words, third person; the run id prefix does not count toward them).

1. `search_calibrations` as above. Extract: readout calibrations, brand red lines (**Atlas tools**, Calibration kinds), `guideline`,
   `competitor`, `partner`, `brand:summary`, `target:weekly-health`, `theme:brand-{profileId}` or `theme:brand` as **Theme** **Reading** picks. Drop every
   `review:` key (content review only; see **Atlas tools**), every `applicantreview:` key (one
   campaign's applicant screening only), and every `lastrun:` key (a flow's
   saved setup answers, never a rule). `theme:brand-{profileId}` or `theme:brand` as **Theme** **Reading** picks styles the page and is never a guideline.
2. Take field paths from **Atlas search**; call `list_post_search_fields` only for a path it does not list.
2b. Freshness (**Page standard**, section 9): `search_creators` on the linked handles, with no
   wildcard `exclude`, for each channel's `freshness`, and the freshness read (section 9.1) per
   handle. An unattended run refreshes nothing: it gives each handle the freshness line and any
   behind-pace note only (section 9.5, the unattended row). A relaunch with handles in
   `approved.refresh` refreshes those before step 3, so steps 3 onward read what the refresh
   brought in, and makes no new offer. An interactive
   run with `approved.refresh` null works out each handle's pace from the freshness read (section
   9.4) and offers the refresh, with its time and cost, for each handle behind it, up to the refresh limit (section 9.5),
   holding its findings and delivery until the relaunch. The page's source line and the chat
   summary carry the freshness line.
3. `search_posts` per linked handle: `author.username` = handle, `postedAt` gte the window
   start, `exists mediaKind` (drops stories). Sort `postedAt` desc, limit 100, page on the
   cursor. Project the fields of the "What landed and why" row of the required metrics
   (`${CLAUDE_PLUGIN_ROOT}/skills/page-standard/SKILL.md`, section 8), with `media` as the container, never leaf URLs, plus
   `text`, `instagram.hashtags`, `instagram.account` (container, for the profile picture and
   follower count), and `tiktok.account` where present.
4. Baseline: the same query for the 28 days before the window (daily) or the prior week and
   the prior 8 weeks (weekly). Per window, the paged hits give the
   daily or weekly sums of likes, comments, saves, shares and views, and one `limit: 0` call with
   `aggs` `terms` on `mediaKind` gives the format mix (`aggs` has no sums or date buckets).
5. `search_creators` filtered on the username for the current follower count. Compare with the
   follower count stored in the last readout's insights, if any.
6. `search_insights` with a `prefix` filter on `detail.account_review.runKey` =
   `readout-daily-{profile}` or `readout-weekly-{profile}` (a bare `runKey` filter is rejected as
   unmapped), sorted newest first, limit 50. This is the "since last time"
   source: open `action_item` findings, last follower count, last flagged posts. The weekly
   also reads `creator-brief-{profile}` and the account review's content pushes (`action_item`
   findings with `detail.push: true` under `onboarding-{profile}` and
   `account-review-{profile}-own-`) on the same path, as open items.
6b. Content reviews: `search_insights` with a `prefix` filter on
   `detail.account_review.runKey` = `content-review-{profile}`, newest first, paged. Group the
   findings by `runKey` (one review each) and keep the reviews whose `detail.reviewedAt` (UTC) falls
   in the window once converted to the R1 timezone; every finding of a review carries the same value. Within a review, read by
   `detail.findingType`: `verdict` carries `verdict`, `creator`, `counts`, `openEdits`,
   `hardRuleHits`, `reviewPage`, `permalink`, and `postedAt`; `feedback` carries the user's
   `userVerdict`; `check` with `result: "Fail"` feeds the most failed check; `edit` is a
   required edit. Open edits span every review, not just the window: an `edit` stays open
   until a `close` finding names its `idempotencyKey` in `detail.closes`. See
   **Content review**, **Feeding the readouts**. Read only; never write a review finding.
   A content review edit is closed only by a later review's `close` finding, never by a
   readout: the readout's own resolving `went_well` applies to readout and brief items only.
7. Red-line scan: for each brand red line with `action: block|flag|escalate`, one semantic
   `search_posts` with `queryText` = the red-line body, filtered to the window and the brand's
   handles, limit 10. Report hits by permalink. Never invent a hit. `review:` and
   `applicantreview:` keys were dropped in step 1; hits on content review hard rules come from step 6b (`hardRuleHits`).

Metric definitions:

- Engagement = likes + comments + saves + shares.
- Engagement rate = engagement ÷ follower count at run time.
- The per-post engagement figure the page shows (`data-metric="engagement"`) is engagement per
  1,000 views, never the follower-based rate above, which stays an account-level figure.
  Engagement per 1,000 views, the account's usual, and how a missing metric reads on the page
  follow the required metrics (`${CLAUDE_PLUGIN_ROOT}/skills/page-standard/SKILL.md`, section 8).
- Anomaly = a day or post whose lead metric (R4) sits outside the R3 threshold against the
  baseline median. Report the metric, the baseline median, and the percent delta.
- Cadence = posts per day (daily) or per week (weekly), against the baseline.

### Ranking

The headline's figure, the best post, and the order of the top and bottom posts follow **Recipient
lens**, **Rendering for a lens**, Headline and rank by the reader's result. What is local to these
reports:

- **`team` primary lens.** Posts rank by the lead metric (R4). Follower growth is an account
  figure and no post carries it, so when R4 is follower growth it leads the headline and the
  figures, the posts rank by engagement per 1,000 views, and one line says so.
- **Every other primary lens** (leadership, growth, product, and pmm on the weekly; `campaign` or
  product on a launch pulse). These reports read no sales, sign-ups, spend, or campaign target for
  a post, and a capability or a message is not a figure a post carries. The posts rank by
  engagement per 1,000 views, with the fallback line naming the metric and the reason and no
  connection. The lead metric stays in the figures and does not set the order.
  The growth section keeps its own stand-in, estimated fee per 1,000 engagements (**Lenses**).
- **The headline's comparison** is the one its figure has. A figure from this data pull compares
  with the 28-day median (daily) or the prior week and the 8-week median (weekly). A leadership
  headline may cite a Meta Ads figure when the run has one (**Meta Ads enrichment**), labelled
  "Meta Ads", with the comparison Meta gives or none. A launch pulse saves no goal or target, so
  a `campaign` headline is the campaign creators' engagement per post against their own medians
  (**Daily launch pulse**, step 1).

## Meta Ads enrichment (optional, both agents)

When the Meta Ads connector is live, the daily and weekly reports add Meta's read tools' figures
to the page data, each with the source label "Meta Ads" and "Meta Ads" in `scope.tools`: a figure
that makes the top three is an insight, the rest are KPI tiles or evidence lines. The report never depends on it. Follow **Meta Ads** (**Detection**,
**Brand scope**, **Privacy**, **Reports**); in short:

1. After the Atlas data pull, detect the connector with one `ToolSearch` (`+Meta_Ads
   ads_get_ad_accounts`). Not found, or only `authenticate` tools: skip to step 4. Found: load
   the reads step 3 uses with one `ToolSearch` `select:` call under the resolved prefix.
2. Scope: `list_ad_accounts` with `asProfileId`, keeping only the rows marked as linked to this
   Profile (an account it lists that is merely reachable is out of scope), then
   `ads_get_ad_accounts`; keep only those linked accounts, dropping any whose
   `is_ads_mcp_enabled` is false. None left: skip to step 4.
3. Read, for the report window and the kept accounts only: `ads_insights_anomaly_signal` and
   `ads_get_errors` (daily and weekly); the weekly adds `ads_insights_performance_trend`,
   `ads_insights_industry_benchmark`, `ads_insights_auction_ranking_benchmarks`, and
   `ads_get_opportunity_score`. `advertiser_request` is the `meta_request` input (the user's own
   words) when the launch carries one, and otherwise the fixed line in **Meta Ads**
   **Privacy**, always in an unattended run. Each figure is labelled "Meta Ads", kept apart from
   Atlas's figures and from organic, and turned into an insight with a next step (a swing to
   check, a delivery error to fix, a recommendation to try).
4. Whenever Meta's figures are left out (connector missing, sign in expired, no linked or enabled
   account, a call failed), add "Meta Ads data not included: {reason}" to the page's `gaps`
   (or the chat summary when three gaps rank above it) and finish the report as normal. Never fail, stop, or retry more than once.

Never a Meta write tool, in any run mode. Findings drawn from Meta's figures may join the run's
`append_insights` under the same limits, with `detail.source: "meta_ads"`.

## Resolving "today" (both readouts)

The date a run starts on comes from the shell clock, never from text. Run
`TZ=<R1 timezone> date +%F` via Bash and derive the window from that. Dates stated in the
scheduled-task prompt, the session header, or the main thread's launch message are
unreliable (a session header can be a day stale) and are ignored, except an explicit target
window that is strictly earlier than the shell date. The page footer and chat summary always
state the shell date, the timezone, and the resolved window. Before writing insights, check
the previous run's `runKey` (filter path `detail.account_review.runKey`): a run that resolves
to a window already written is a stale
clock, not new data (see the duplicate-window guard in each agent).

## Daily readout

Window: the previous calendar day in the R1 timezone (00:00 to 23:59), resolved per
**Resolving "today"** above. If Atlas holds no post for the day,
say so in one line, worded as **Page standard**, section 9.3 sets it ("no posts yesterday" only
when Atlas fetched the account after the day ended; otherwise "Atlas has no data for {day}"), and
still report anomalies on older posts still accruing engagement, plus red-line hits.

Chat summary, under 150 words:

- Headline: one line, lead metric vs 28-day median with the percent delta.
- Storyline: the bullets the page opens with, each with the posts, accounts, or views
  behind it (**Scheduled (unattended) runs**, Storyline).
- Yesterday: posts published, engagement, the best post with its number.
- Flags: anomalies and red-line hits, each with a permalink; "none" is a valid line.
- Since last readout: follower delta, any action item that changed state.
- Content reviews: reviews run yesterday by verdict, and every Do not post or hard-rule hit
  with the creator's handle and the review page link (`reviewPage`). Leave the line out when
  there were none.
- Freshness: the freshness line (**Page standard**, section 9.2), with any refresh offer.
- One closing line: findings saved, page link.

**Page data** (the Readout template, `length: daily`; `skills/page-standard/templates.md`,
sections 2 and 7). The template sets the layout; this sets what goes in each field:

- `title`: "How did {brand}'s posts do on {day}?". `answer`: the headline, a finding with the
  lead metric against the 28-day median and its percent delta. An empty day says so in the
  wording above.
- `figures`: posts published, the lead metric, and followers with the delta since the last
  readout, each against its 28-day median or the last readout. `sections.kpis`: engagement,
  engagement rate, and the other metrics the primary lens reads besides the lead metric, each
  with its comparison.
- `insights`: the storyline's bullets (three, or fewer per **Orchestration contract** **2**,
  **Fewer bullets**: an empty window or a bullet the person dropped), each with the posts,
  accounts, or views behind it as `evidence` and the 28-day median as `comparison`. The first may
  chart yesterday against the median day as a stacked bar of likes, comments, shares, and saves.
- `actions`: each red-line hit and escalation first (owner and timing from R5), then open action
  items from earlier readouts that came due. With neither, the one action is reading the next
  daily report (job `daily-insights-report`, cost none). `decisions`: anything that needs the reader's
  approval; none is the usual.
- `sections.posts`: yesterday's posts, each with its metrics, its views against the account's
  usual, and its one-line takeaway as `why`.
- `evidence`: the anomalies that are not insights, each with its permalink; one line per content
  review run yesterday ("{verdict}: @{creator}, {deliverable}, {n} open edits", linked to the
  review page); and, per open launch pulse, its lines (**Daily launch pulse**).
- `footer.notes`: the repeat-window line when step 2b set it, and that images are a snapshot.

Insights written (`append_insights`): `runKey` `readout-daily-{profile}-{YYYY-MM-DD}`,
role `account_review`, `schema` = network, `entityKind` account or post, `entityId` the
network's own id. Kinds: `went_well` for the best post, `needs_improvement` for each anomaly
below threshold, `action_item` (with `priority`) only for red-line hits and escalations.
`idempotencyKey` per finding. Keep daily writes to 5 or fewer.

## Daily launch pulse (campaign window)

The campaign lens needs a live read during launch week, and product teams want to know how the
launch is landing. The daily readout adds a pulse while a campaign window is open.

**Pulse calibration** (written by the main thread after a campaign brief, or on request, with
its own `AskUserQuestion` confirmation): kind `policy`, key `campaign:{slug}-pulse`, `detail`
`{area: "pulse", body: "window <YYYY-MM-DD>..<YYYY-MM-DD>; topics: <launch terms creators would use>; hashtags: <#tags>; lenses: <lens>[><destination>], ..."}`, where each lens is `campaign` or
`product` and "Both" saves both, each with its own destination if one was typed. A destination
named there is covered by the R2 standing approval, and the confirmation says so.

On every daily run, read every `campaign:*-pulse` record and keep those whose window covers the
target date. A caller may also pass a campaign slug for an on-demand pulse. For each one:

1. **Campaign creators live.** The campaign's accepted creators (**Creator discovery**, **State
   written to Atlas**): their posts on the target date that mention the brand. Engagement per
   post against each creator's own median.
2. **Mentions.** A semantic `search_posts` with `queryText` = the pulse topics, filtered to the
   target date, excluding the brand's handles, limit 50; plus `list_hashtag_posts` for each
   pulse hashtag. Posts and distinct creators, against the day before.
3. **Reception.** From the posts in 1 and 2: tone (`analysis.emotionalAnalysis.tone`) as counts, and up to five verbatims with permalinks: the praise and the
   friction creators state. For the `product` lens, group the friction by issue.
4. **Drafts and verdicts.** The campaign creators' content reviews on the target date (step 6b).

On the page, the pulse's strongest finding is an insight when it outranks the day's others;
the rest are evidence lines, the first starting "How the launch is landing: {campaign}, day {n}
of {N}", with the verbatims as linked lines and the campaign creators' posts in
`sections.posts`. In the chat summary it is three bullets. A pulse lens with its own destination gets its own Slack
or email message with the pulse bullets and the page link. Up to three extra findings per
campaign (`detail.campaign`, `detail.recipient`), outside the daily cap of five. A pulse reads
only what Atlas holds: no lookups, no marketplace. In the freshness line (**Page standard**,
section 9), the campaign's accepted creators are subject accounts with their own entries and no
refresh; each creator whose post is in `sections.posts` gets its own entry (the template's `freshness`
rule), and verbatims cite no account.
Because a readout carries mention evidence, its page is checked for the paid label wording
(**Page standard**, section 8, **Paid label or none**): another account's post is never called
organic or unpaid.

## Weekly readout

Window: Monday to Sunday of the previous week in the R1 timezone, resolved per
**Resolving "today"** above (a Monday run reports the week that ended yesterday). Compare
with the prior week and the 8-week median.

Chat summary, under 250 words, ordered by the primary R6 lens (leadership: outcome bullets
first; team: post-level detail first; product, pmm, growth: that lens's block first), with two
bullets per other saved lens:

- Headline: the week in one line, lead metric vs prior week and vs 8-week median.
- Storyline: the bullets the page opens with, each with the posts, accounts, or views
  behind it (**Scheduled (unattended) runs**, Storyline).
- Numbers: posts, engagement, engagement rate, reach or views, followers with delta.
- What worked: top 3 posts with metric and the pattern they share (format, theme, day, hook).
- What did not: bottom 2 posts and the likely reason in one clause each.
- Mix: format split and cadence vs the prior week.
- Open items: action items from prior readouts, briefs, content pushes, and content reviews still open, with
  age in weeks.
- Content reviews: reviews run by verdict, the most common failed check, and creators
  reviewed more than once. For reviewed published posts, the lead metric against the
  creator's own median when Atlas holds it.
- Next steps: 3 ranked bullets, each tied to a number above and ending with its cost line. A
  change that could help or hurt the brand is a trend to watch with both readings, never a next
  step to act on (**Page standard**, `recommendations.md`).
- Freshness: the freshness line (**Page standard**, section 9.2), with any refresh offer.
- Data gaps and one closing line: findings saved, page link.

**Lenses.** The analysis runs once. The primary R6 lens shapes the page (**Page data** below);
each other saved lens is an evidence line there and two bullets in the chat summary. The `team`
lens is the post-level detail above. The others:

- **Leadership:** the outcome in one sentence, the trend, and two or three headline insights.
  One screen.
- **Product:** from the week's market signal findings (`search_insights` on the
  `market-signal-{profile}` prefix, the run covering the week): what changed since the last
  review, features compared with the clips as evidence, friction with quotes. No market signal
  run for the week: one line saying so and offering it, never a substitute analysis.
- **PMM:** from the same findings: creators' own phrases by theme and competitor, share of voice
  by message, and the language the brand's own top posts used this week.
- **Growth:** creator posts about the brand in the week (collab posts on the brand's account,
  partnership-marked posts, and mentions by accounts other than the brand), per creator and per
  format: engagement per post against the creator's own median and the brand's median, and the
  estimated fee from the fee calculator (**Fee calculator**) per 1,000 engagements, labelled as estimated
  because Atlas holds no spend. End with one recommendation: where the next dollar goes, with
  its cost line (**Page standard**, `recommendations.md`). Each
  creator that beat both medians gets a `went_well` finding with `detail.creator`,
  `detail.lens: "growth"`, and `detail.seedEligible: true`, which feeds discovery's lookalike tier.

**Page data** (the Readout template, `length: weekly`; `skills/page-standard/templates.md`,
sections 2 and 7). The page renders for the primary R6 lens; each other lens is one evidence line
here and its bullets in the chat summary and the delivery message (templates.md, section 7,
**Lenses**). The leadership lens keeps its argument to one screen.

- `title`: "How did {brand}'s week of {week label} go?". `answer`: the headline, the lead metric
  against the prior week and the 8-week median.
- `figures`: the lead metric (R4) and two others the primary lens reads, such as posts and
  engagement rate, each against the prior week, with the 8-week median or `target:weekly-health`
  in `comparison` when present. `sections.kpis`: the
  rest of the numbers bullet (posts, engagement, engagement rate, reach or views, followers with
  delta) and the format split against the prior week.
- `insights`: the storyline's bullets (three, or fewer per **Orchestration contract** **2**,
  **Fewer bullets**), drawn from what worked, what did not, the mix, and the primary lens's
  block, each with its evidence. The first may chart the format or theme mix, this week against
  the prior week, as stacked bars. The 9-week trend is the first insight's evidence in words.
- `actions`: the 3 ranked next steps, each tied to a number above, with its cost.
  `decisions`: anything a next step needs approved.
- `sections.posts`: the top 3 and bottom 2 posts, each with its metrics, its usual, and the
  pattern or the likely reason as `why`.
- `evidence`: open action items (one line each: the item, its source run, its age in weeks, the
  owner when known), the content reviews line (verdict counts, the most failed check, creators
  reviewed more than once), and one line per non-primary lens linking its findings.

Insights written: `runKey` `readout-weekly-{profile}-{ISO week, e.g. 2026-W38}`, role
`account_review`. Kinds: `went_well` per top post pattern, `needs_improvement` per bottom
pattern, `action_item` with `priority` per next step (3 max). Mark an older open action item
from a readout, a creator brief, or an account review's content push as resolved by writing a new `went_well` that references its
`idempotencyKey` in `detail`. Content review edits are never resolved here; only a later
review closes them (step 6b). Every finding carries `detail.recipient` (the primary lens); lens
findings carry `detail.lens`. Growth creator findings are outside the 3 next-step cap, at most 5.

## Page mechanics

Both readouts render through the fill script (`skills/page-standard/templates.md`, section 1)
and write no HTML. Post images, the saved brand theme, and the footer follow templates.md,
section 7; flags, deltas, and verdicts keep their semantic colors. Publish with the Artifact tool,
title "<Brand> Daily Insights Report" or "<Brand> Weekly Insights Report", and republish to the
same path each run so the link in Slack or email stays stable.

**The `page` finding.** On a readout page's first publish, the run's `append_insights` call adds one
`page` finding, shaped as a program page's (**Influencer program**, **Working state**): `runKey`
`readout-page-{profile}`, `detail.key` `daily` or `weekly`, `url`, and `title`, outside the
finding limit. A run answered "Page only" writes none, so its next interactive run asks the
Heard line instead (**Orchestration contract**, **2**, **The storyline**). It is how the main
thread tells a published readout from a new one, never the readout's other insights.

## Delivery (Slack and email)

Read `policy:readout-routing`. The page and chat summary always ship. Then:

- **Slack:** if the routing names a channel and a Slack connection is available in the session, send
  one message: the headline, the storyline's bullets with their evidence, up to two more key
  bullets, the page link. Plain text with Slack formatting, no images. If no Slack connection is
  present, say so in the chat summary and continue.
- **Per-lens destinations:** a lens in R6 (or a pulse lens) with its own destination gets its own
  message: the storyline's bullets, then that lens's three bullets and the page link. Same connection
  rules as below.
- **Email:** if the routing names recipients and an email connection is available, send one
  message with subject "<Brand> {Daily|Weekly} Insights Report, {date}", the chat summary as the body,
  and the page link; the summary's storyline bullets are the same ones the page and the Slack
  message carry. If no email connection is present, say so and continue.
- Interactive run: confirm the send once with `AskUserQuestion` ("Post to {channel} and email
  {recipients}?" Options: Send (Recommended) / Page only this time). Unattended run: the R2
  confirmation is the standing approval; send without asking.
- Never send to a channel or address that is not in the routing calibration, a lens destination
  in `guideline:readout-audience`, or an open `campaign:{slug}-pulse` record. If the user
  names a new destination mid-run, update the calibration first (supersede, with confirmation).

## Scheduled (unattended) runs

**Run flag.** Every agent takes `run`: `interactive` (the default) or `unattended`. Launch
messages and scheduled tasks written before the flag say "unattended mode" or `mode:
unattended`; both mean `run: unattended`, and the launch's other `mode` is the agent's default.
An agent that maps older wording further says so in its own inputs.

A scheduled run starts a fresh session with no memory of the setup conversation and nobody
to answer questions. The scheduled task prompt must therefore be standalone (templates in the
README). Rules for the agents:

- Never ask a question. If any of the six readout calibrations or `brand:summary` is missing,
  publish a one-card page titled "<Brand> Insights Report: setup needed" listing the missing items (it still carries the mark and the footnote, with the
  "No Atlas data on this page" variant in **Artifact standard**),
  write nothing to Atlas, and end with "Run /aspire:aspire and ask for readout setup."
- Never run a destructive tool. Never call `lookup_*`, `search_creator_marketplace`, or
  `start_business_discovery`, except the freshness refresh of the brand's own linked handles in
  **Data pull**, step 2b, which starts no discovery.
- If Atlas returns an unauthorized error, publish the "setup needed" card with "Aspire Atlas
  needs a fresh sign in" and stop.
- Meta Ads is optional: a missing connector or an expired Meta sign in leaves its figures out
  (**Meta Ads enrichment**) and the run carries on. Never call a Meta write tool.
- If a search returns nothing for the window, report it as **Page standard**, section 9.3 sets
  it ("Atlas has no data for {window}" unless Atlas fetched the account after the window ended)
  rather than inventing numbers, and still deliver the page and summary.

**Storyline.** A scheduled readout, or a rerun of one already published, never stops to confirm its
storyline: it is a `state` pass (**Orchestration contract**, **2**, **The storyline**): the agent
drafts three bullets from the window's posts, each with the posts, accounts, or views behind it,
and they are the page's insights, under the answer. The chat summary, the Slack
message, and the email carry the same bullets, in the same order and wording. A window under
the row's minimum (10 posts for what landed and why) still publishes, and the bullet it weakens says
how few posts it rests on. A window with no posts, on a first run's `draft` pass too, gives "No
posts indexed for {window}." as the first bullet, then up to two from the flags or the older posts still
gaining engagement, each with its evidence; with nothing there either, that one bullet is the
storyline (**Orchestration contract**, **2**, **Fewer bullets**). Where the run cannot watch a video or check a product fact, the method says so
(`skills/page-standard/SKILL.md`, section 4, step 0b). A readout's window is fixed, on the first
interactive run too: its draft names only more platforms or accounts in `widen`, or `null`, a
readout Widen never carries dates, and a window under the minimum builds with the thin bullet saying
so.

## Main thread: the run and the launch pulse

What the **Readouts** section of SKILL.md does around the agents.

**The run.** Ask once with `AskUserQuestion`: "Which insights report?" Options: "Weekly (last
week)", "Daily (yesterday)", "Both now", "Change setup". Then launch `atlas-weekly-insights-report`
and/or `atlas-daily-insights-report` with: tool prefix, `profile_id`, `profile_slug`, linked handles
and networks, run mode `interactive`, `recipient` (the lens SKILL.md **Reading the ask** confirmed,
or the saved R6 lenses when it found none), and the target window only if the user named one, and
the launch block's `storyline` pass: `state` when the readout's page is already published, since
the run republishes it. The page is published when Atlas holds its `page` finding
(`search_insights` with a `prefix` filter on `detail.account_review.runKey` =
`readout-page-{profile}`, the newest with `detail.key` `daily` or `weekly`; **Page mechanics**) and
the Artifact tool's `read` opens its `url`. The readout's other insights never count, nor does a
title in the Artifact tool's `list`. With no such finding (a first run answered "Page only" writes
none), the Heard line says whether the run updates a published report or builds a new one, and
the person's answer settles it (**Orchestration contract**, **2**, **The storyline**, New or
already published); a new page follows **The storyline** before it builds. Never pass "today" or any date the main thread assumed: session headers can be a
day stale, and a wrong "today" shifts the whole readout by a day (or a week). The agents resolve the
date themselves (**Resolving "today"**) and refuse a repeat window. Relay each agent's summary and
page link, including the resolved window it reports. When an agent asks the main thread to confirm
delivery, ask with `AskUserQuestion` ("Post to {channel} and email {recipients}?" Options: Send
(Recommended) / Page only this time) and relay the answer.

**Setting up a launch pulse** (**Daily launch pulse**). Offer it after a campaign brief, or when
the user asks how a launch is landing:

1. Ask in one `AskUserQuestion` call: the window (from the brief's first post date to its end
   (Recommended), or typed), the launch terms creators would use (options inferred from the
   campaign brief; free text for the rest), and who reads it (Campaign team (Recommended) /
   Product team / Both), with an optional destination typed per reader.
2. Confirm the write with `AskUserQuestion` ("Save a launch pulse for {campaign} from {start}
   to {end}? The daily readout, scheduled runs included, will add it and deliver to
   {destinations} without asking each time."), then write `campaign:{slug}-pulse` with
   `append_calibration`.
3. If the daily readout is not scheduled, offer the schedule below; the pulse rides on it.
   Readout setup must exist first.

## Scheduling (main thread)

The mechanics SKILL.md **Readouts**, Schedule names, which other flows' schedules reuse.

**This skill owns every schedule.** Every scheduled task a section of this skill creates has a
prompt that starts with `/aspire:aspire ` and then the section's prompt, so each run goes through
this skill, carries the `launch` block with `run: unattended`, and republishes to the same page
link. A scheduled task whose prompt does not run `/aspire:aspire` (the hourly "Run /aspire:aspire
next" prompt already does): offer once, in an interactive session, to update its prompt.

After the first successful run, or whenever the user asks to schedule, offer with `AskUserQuestion`: "Set up
the recurring schedules now?" Options: "Yes, daily and weekly (Recommended)", "Weekly only",
"Daily only", "Not now". On yes:

1. Read the times and timezone from `policy:readout-cadence`. Convert to UTC cron. Daily
   `M H * * *`; weekly `M H * * D` (0 = Sunday). If the UTC conversion crosses midnight, shift
   the weekday too.
2. Create the scheduled tasks with the session's scheduled-task tools (Cowork: the
   `create_trigger` tool on the Claude Code Remote server; load it with `ToolSearch` first).
   Never use local cron tools; they die with the session. First list the existing scheduled
   tasks and look for ones named "Atlas daily readout: {brand}" or "Atlas weekly readout:
   {brand}" (the names before the rename). Offer to replace each in the step 3 confirmation:
   update its name and prompt in place when the tools allow, otherwise create the new task and
   delete the old one only after the new one exists. Never leave both running, which would
   deliver twice. One task per cadence:
   - Name: "Atlas daily insights report: {brand}" / "Atlas weekly insights report: {brand}".
   - Prompt: the standalone templates in the README under **Scheduling the readouts**, with
     `{brand}` filled with the profile's exact Atlas `name` (from `get_status`), and the handles
     and networks filled in. Runs find the profile by that name. The prompt must say "do not ask
     questions" and "use the saved readout calibrations", and must not state a date; the
     templates tell the run to read the date from the shell clock.
   - Notifications: push on.
3. Show the always-allow block in SKILL.md **1.6**, then confirm both tasks in one
   `AskUserQuestion` before creating them, listing name, local time, and destinations. Its
   confirming option names the setting as 1.6 says. Create only on the confirming option.
4. Tell the user: the tasks run in fresh sessions, so Aspire Atlas (and Slack or email, if
   routed) must be enabled for scheduled tasks in their Claude settings, each with only the tools
   1.6 lists on Always allow (for email routing, the sending exception 1.6 describes), and the
   task's approval setting should be "Automatically approve". Either one missing stalls the run
   on its first permission prompt. Mention the task can be paused or edited from the scheduled
   tasks list.
5. If the scheduled-task tools are not present in the session, do not fake it: point the user
   to the manual steps in the README and stop.

## Atlas quirks that apply here

Inherited from **Creator brief**: project the `media` and `instagram.account` containers, not
leaf URLs; exclude stories with `exists mediaKind`; `/thumbnail` routes 404 on image posts; published
pages cannot load `cdn.aspire.io` images. New for readouts: `search_insights` returns findings
tenant-wide, so always filter on the `detail.account_review.runKey` prefix; and `aggs` only work on the filter path,
so run the red-line semantic query as a separate call.
