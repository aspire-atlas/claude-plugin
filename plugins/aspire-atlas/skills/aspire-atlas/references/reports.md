# Reports

The daily and weekly insights reports: what changed on the brand's accounts, whether it matters,
and what to do next. Each run answers in chat, publishes one page (**Page**), saves its findings,
and delivers to the saved destinations. Needs at least one linked account with indexed posts. A
bold section name is another part of this skill (`SKILL.md`, **Sections**).

## Contents

- [1. Setup](#1-setup)
- [2. The run](#2-the-run)
- [3. Data](#3-data)
- [4. Daily report](#4-daily-report)
- [5. Weekly report](#5-weekly-report)
- [6. Findings](#6-findings)
- [7. Delivery](#7-delivery)
- [8. Scheduled runs](#8-scheduled-runs)

## 1. Setup

Read brand memory once (`get_brand_context`, `includeSuperseded: true`). With all six keys saved,
say in one line that the saved setup is used and offer "Change setup" on the run question. Otherwise
ask the missing ones, one per call, then confirm the batch: "Save these report preferences for
{brand}? Everyone on the team and every scheduled run will use them." Write each with
`append_calibration`, `provenance: "interview"`; a change to a saved one gets the supersede
confirmation (**Atlas tools**, Destructive tools).

| # | Question | Options | kind, key, detail body |
| - | -------- | ------- | ---------------------- |
| R1 | When should reports arrive? The daily time, the weekly day and time, and your timezone. | Daily 8:00, weekly Monday 8:00, my timezone (Recommended) / Daily 7:00, weekly Friday 16:00 / I'll type the times | `policy` `policy:readout-cadence`: "{daily HH:MM}, {weekly DAY HH:MM}, {IANA timezone}" |
| R2 | Where should each report land? (multiSelect) | Page and chat summary (always on) / A Slack channel (type it) / Email (type the recipients) | `policy` `policy:readout-routing`: "page; slack:#channel; email:a@x.com" |
| R3 | What counts as worth pointing out? | 25% above or below the 28-day median (Recommended) / A 50% swing only / I'll type a rule | `guideline` `guideline:readout-thresholds` |
| R4 | Which metric should lead every report? | Engagement per post / Reach and views / Saves and shares / Follower growth | `guideline` `guideline:readout-focus` |
| R5 | What should interrupt you between reports? | Red-line hits only (Recommended) / Red-line hits and a 50% drop in the lead metric / Nothing | `policy` `policy:readout-escalation` |
| R6 | Who reads the weekly report? The first one picked leads the page. (multiSelect) | Our social team (Recommended) / Leadership (outcome first) / Product and product marketing | `guideline` `guideline:readout-audience`: "primary: {team, leadership or product}; lenses: ..." |

Every `detail` also carries `concern` or `area` and `appliesTo: ["readout"]`. R2's question says:
"Scheduled reports will post to {channel} and email {recipients}, and save their findings, without
asking each time." That is the standing approval for scheduled runs to deliver and save. A saved
`target:weekly-health` is the weekly page's benchmark; it is not asked again.

## 2. The run

Ask once, unless the argument or the scheduled prompt names daily or weekly: "Which insights
report?" Options: Weekly (last week) / Daily (yesterday) / Both now / Change setup. The run
question also asks "Save the findings to {brand}'s Atlas insights?" Save (Recommended) (description:
"Saves the findings and keeps the page's link, so the next report updates the same page.") / Page
only (description: "Nothing is saved: the next report has no follower count from today to compare
with, and the page link is kept only if you say so after it publishes."). Never take "today" from
the prompt or a session header: the date comes from the shell clock, `TZ={R1 timezone} date +%F`.
An earlier window the user named explicitly is used as given.

## 3. Data

Filter searches unless noted; fields from **Atlas tools**, Search.

1. Brand memory: the six report keys, the brand red lines (**Atlas tools**, Calibration kinds),
   `competitor`, `brand:summary`, `target:weekly-health`. Drop flow-owned keys as that section says.
2. Freshness: `search_creators` on the linked handles for each `freshness`. Nothing is refreshed.
3. Posts: `search_posts` per linked handle, `postedAt` from the window start, `exists mediaKind`,
   newest first, limit 100, paged. Baseline: the same for the 28 days before (daily) or the prior
   week and the 8 weeks before (weekly). One `limit: 0` call with `aggs` `terms` on `mediaKind` gives
   the format mix.
4. Followers: `search_creators` per handle; compare with `detail.followers` on the last report's
   account finding for that handle (step 5). With none saved yet, show the count without a change.
5. Last run: `search_insights` with `prefix` `readout-daily-{profile}-` or `readout-weekly-{profile}-`,
   newest first, limit 50: open action items, the last follower count. A window already saved is a
   stale clock, not new data: publish with a "Repeat window" line and save nothing.
6. Content reviews: `search_insights` with `prefix` `content-review-{profile}-`, the `verdict`
   findings whose `detail.reviewedAt` falls in the window (**Content review**, Findings).
7. Red-line scan: per brand red line, one semantic `search_posts` with `queryText` the rule's body,
   filtered to the window and the brand's handles, limit 10. Report hits by link; never invent one.

Anomaly: a day or post whose lead metric (R4) is outside the R3 rule against the baseline median,
reported with the metric, the median and the percent change.

## 4. Daily report

Window: yesterday, 00:00 to 23:59 in R1's timezone. A day with no post Atlas holds reads "Atlas has
no data for {day}" unless Atlas fetched the account after the day ended ("no posts yesterday").

- Chat, under 150 words: the headline (the lead metric against the 28-day median, with the percent
  change), three bullets each with the posts or views behind it, yesterday's posts and the post that
  did best with its number, the anomalies and red-line hits with links ("none" is fine), the
  follower change, the content reviews run yesterday by verdict, the freshness line, the page link.
- Page: title "How did {brand}'s posts do on {day}?"; the answer; figures (posts, lead metric,
  followers, each with its comparison); the three insights; actions (each red-line hit and
  escalation first, per R5, then open action items that came due); yesterday's posts with their
  numbers; evidence; gaps.

## 5. Weekly report

Window: Monday to Sunday of last week in R1's timezone; compared with the prior week and the 8-week
median. The primary R6 reader shapes the page; each other reader gets two bullets.

- Chat, under 250 words: the headline, three bullets with their evidence, the numbers (posts,
  engagement, engagement rate, views, followers with change), what worked (top three posts and the
  pattern they share), what did not (bottom two and the likely reason), the format mix, open items
  with their age in weeks, the content reviews, three next steps each tied to a number above, the
  freshness line, the gaps, the page link.
- Readers: `team` leads with the posts; `leadership` with the outcome in one sentence and the trend,
  on one screen; `product` with the week's market signal findings (`search_insights`, `prefix`
  `market-signal-{profile}-`): what was compared, friction, the words creators use. With no market
  signal run that week, one line says so and offers it (**Listening**).
- Page: title "How did {brand}'s week of {week} go?", the same parts as the chat, top and bottom posts
  as a table, open items as evidence. Rank posts by the lead metric for `team`, by engagement per
  1,000 views otherwise, and say which.

## 6. Findings

When saving was confirmed: `append_insights`, role `account_review`, `schema` the network,
`entityKind` `account` or `post`. The date in a `runKey` is the window's, never the run's. Daily:
`runKey` `readout-daily-{profile}-{YYYY-MM-DD}`, the day reported, `went_well` for the post that did
best, `needs_improvement` per anomaly, `action_item` only for red-line hits and escalations, at
most 5. Weekly: `runKey` `readout-weekly-{profile}-{ISO week}`, the week reported (e.g. `2026-W50`),
`went_well` per pattern that worked, `needs_improvement` per one that did not, `action_item` with
`priority` per next step (3 at most). Every run also puts the follower count it read (step 4) on
one `account` finding per linked handle, as `detail.followers` and `detail.followersAt`: on that
handle's first finding of the run, or, when the run has none for it, on a `went_well` "Followers
read" finding, so the next run has a baseline. An older open item now done gets a new `went_well` naming its
`idempotencyKey` in `detail.resolves`. Content review edits are closed only by a later review.

## 7. Delivery

The page and the chat summary always ship. Then, per the saved routing (`policy:readout-routing`,
or `marketsignal:routing` for the market signal):

- Slack, when a channel is saved and a Slack connection is in the session: one message with the
  headline, the three bullets and the page link, no images.
- Email, when recipients are saved and an email connection is in the session: subject "{brand}
  {Daily|Weekly} Insights Report, {date}", the chat summary as the body, the page link.
- No connection for a saved destination: say so in the summary and carry on.
- An interactive run confirms once: "Post to {channel} and email {recipients}?" Send (Recommended) /
  Page only this time. A scheduled run sends under the saved approval without asking.
- Never send anywhere the routing does not name. A new destination is saved first (a supersede, with
  its confirmation).

## 8. Scheduled runs

After the first run, offer "Set up the recurring reports now?" Yes, daily and weekly (Recommended) /
Weekly only / Daily only / Not now, and follow **Schedules**. A scheduled run follows `SKILL.md`,
**Unattended runs**: with any of R1 to R6 missing, or no record for the brand summary at all (a
`brand:summary`, or the user's `decline:brand-summary` or `gap:brand-summary` from onboarding, each
counts as answered), it publishes "{brand} Insights Report: setup needed" and stops. A run with only
the decline or gap record goes ahead and leaves the summary out of the page.
