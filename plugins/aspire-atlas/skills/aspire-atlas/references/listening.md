# Listening

Two reads of the conversation around the brand: an **account review** (how the brand's own
accounts, or one named account, are doing) and the **market signal** (what creators say about the
brand against its saved competitors, with an account benchmark). Both answer in chat; the market
signal also publishes a page (**Page**). A bold section name is another part of this skill
(`SKILL.md`, **Sections**). Metrics: engagement is likes + comments + saves + shares; a post's
figure is engagement per 1,000 views; a rate is never added across accounts of different sizes.

An ask about the brand's own accounts or one named handle is an account review; an ask about
competitors, share of voice or what creators say, and every scheduled run, is the market signal.
Otherwise ask: Review our accounts (Recommended) / What creators say about us vs competitors.

## Contents

- [1. Account review](#1-account-review)
- [2. Market signal setup](#2-market-signal-setup)
- [3. Market signal run](#3-market-signal-run)
- [4. Scheduled market signal](#4-scheduled-market-signal)

## 1. Account review

1. Ask once, header "Account": "Which account should the review cover?" Options: {brand}'s connected
   accounts (Recommended) / Another account (description: "Type the network and handle, for example
   instagram @acme."). A handle the user already named is the answer to this question only.
2. Own accounts: `search_posts` on each linked handle with `limit: 1`; with nothing indexed yet, say
   indexing is still running and offer to check back. Another account: `search_creators` on the
   handle. When Atlas holds it and `lastFetchedAt` is under a day old, go to 3. Otherwise ask before
   any fetch, header "Fetch": "Atlas {doesn't hold @handle yet / last fetched @handle on {date}}.
   Fetch it now? Fetching collects its new posts, which may use Atlas credits." Fetch (Recommended) /
   Use what Atlas holds (only when it holds the account) / Stop. Only Fetch is the approval: one
   `lookup_creators` call with that item (`forceRefresh: true` when Atlas holds it). Then re-read
   with the same item and `forceRefresh` off (a refresh is never sent twice) while it reads
   `fetching` or until `lastFetchedAt` moves, at most 5 reads; then go on with what Atlas holds and
   say how current it is.
3. Read: `search_creators` for followers and `freshness`; `search_posts` per handle for the last 30
   days and the 90 days before, `exists mediaKind`, newest first, paged, with the list fields
   (**Atlas tools**, Search) and `instagram.mediaProductType`.
4. Work out: posts per week, engagement per 1,000 views against the account's own 90-day median, the
   format mix, the top three and bottom two posts with what they share (format, theme, hook, day),
   and the gaps (too few posts, no view counts). A named account is compared with its own past only,
   never with the brand or its competitors.
5. Answer: a headline with its number, three insights each with the posts behind it, three content
   pushes for next week (own accounts), the freshness line, and the data gaps. Then one question:
   "Save these findings to {brand}'s Atlas insights?" Save (Recommended) / Don't save. On Save,
   `append_insights`, `runKey` `account-review-{profile}-own-{YYYY-MM-DD}` or
   `account-review-{profile}-{handle}-{YYYY-MM-DD}`: `went_well` per pattern that worked,
   `needs_improvement` per one that did not, `action_item` (`priority`) per content push, with
   `detail.push: true`, at most 8 findings.

## 2. Market signal setup

Read brand memory once (`get_brand_context`, `includeSuperseded: true`) and skip any question whose
key is saved. Ask the open ones, one per call, then confirm the batch once: "Save this market signal
setup for {brand}? Everyone on the team and every scheduled run will use it." Write each with
`append_calibration`, `provenance: "interview"`. A teammate changing a saved answer gets the
supersede confirmation (**Atlas tools**, Destructive tools).

| # | Question | Options | kind, key, detail body |
| - | -------- | ------- | ---------------------- |
| M1 | Which competitors should creators' posts be compared against? (multiSelect) | Up to four saved `competitor` records; the free text field adds others, offered as new `competitor` records in the same confirmation | `guideline` `marketsignal:scope`: "competitors: {names and handles}; networks: instagram, tiktok" |
| M2 | Which products, features or topics should it track? (multiSelect) | Three or four drawn from `brand:summary` and `brand:business-context` | `guideline` `marketsignal:topics`: one topic per line with the words creators use for it |
| M3 | Who reads it? (multiSelect) | Product (what was compared, won or lost) / Product marketing (the words creators use) / Social team (what to post next) | `guideline` `marketsignal:lenses`: "primary: {lens}; lenses: {lens}, ..." |
| M4 | Where should each run land? (multiSelect) | Page and chat summary (always on) / A Slack channel (type it) / Email (type the recipients) | `policy` `marketsignal:routing`: "page; slack:#channel; email:a@x.com" |
| M5 | How often should it run? | Weekly, Monday 7:00, my timezone (Recommended) / Weekly on another day (type it) / On demand only | `policy` `marketsignal:cadence`: "weekly {DAY HH:MM}, {IANA timezone}" or "on demand" |

Every `detail` also carries `concern` or `area` (**Atlas tools**, Calibration kinds) and
`appliesTo: ["market-signal"]`. M4's question says: "Scheduled runs will post to {channel} and email
{recipients}, and save their findings to Atlas, without asking each time." That is the standing
approval to deliver and save. After the batch, offer once to track the competitors' branded hashtags
(**Onboarding**, Hashtags), with its own confirmation.

## 3. Market signal run

1. **Window.** The last completed Monday to Sunday in M5's timezone, from the shell clock
   (`TZ={tz} date +%F`), unless the user named another. Baseline: the four weeks before. An
   interactive run then asks once, "Save the findings to {brand}'s Atlas insights?" Save
   (Recommended) (description: "Saves the findings and keeps the page's link, so the next run
   updates the same page.") / Page only (description: "Nothing is saved: the next run has nothing
   from this week to compare with, and the page link is kept only if you say so after it
   publishes."). A scheduled run saves under M4 and never asks.
2. **Last run.** `search_insights` with `prefix` `market-signal-{profile}-`, newest first. When its
   `detail.window` equals this window, publish with a "Repeat window" line and save nothing.
3. **Freshness.** `search_creators` on the brand's and each competitor's handles for `freshness`.
   A competitor Atlas does not hold is never fetched here: say so and offer an account review of
   that handle (1), which is the approved way to fetch it.
4. **Mention sets**, per entity (the brand, each M1 competitor): `search_posts` whose `text` matches
   its name or a spelling variant (`match_phrase`), or that mentions its handle (`nested`), or carries
   its hashtag; `must_not` its own handles and the brand's; `exists mediaKind`; the window on
   `postedAt`. Page up to 500 hits and say when a set is capped. `totalHits` counts posts; `aggs`
   `cardinality` on `author.username` counts creators.
5. **Comparison set.** The brand's posts that also name a competitor, plus one semantic `search_posts`
   per competitor with `queryText` "{brand} vs {competitor}", window-filtered, limit 25, deduped.
6. **Read what matters.** For the comparison set and the top 20 posts per entity by engagement,
   project `text`, `analysis.transcript`, `analysis.overlayText`, `analysis.emotionalAnalysis.tone`
   and the metrics.
7. **Account benchmark.** For the brand's and each competitor's own handles: posts in the window,
   engagement per 1,000 views (median), and the format mix, each against its own baseline. Shown
   side by side, never summed.
8. **Analysis.**
   - Share of voice: each entity's posts, creators and engagement as a share of the total, and the
     move against the baseline in points.
   - Features compared: per M2 topic in the comparison set, `won`, `lost`, `even` or `unclear` per
     competitor, each resting on a quoted caption line or a transcript line with its time. Tone alone
     is `unclear`.
   - Friction: complaints about the brand, grouped by issue with quotes and links; two creators make
     an issue, one is a single report.
   - Framing: phrases of two to four words at least 3 creators use per product; spreading when the
     creator count at least doubled and is 3 or more.
   - What changed against the last run: share moves of 3 points or more, new or flipped outcomes, new
     issues, new spreading phrases. A change that could help or hurt is a trend to watch, with both
     readings and the signal that would settle it, never an action.
9. **Answer and page.** Chat: the headline with its number, three bullets each with its evidence,
   what changed, the freshness line, the page link. The page (**Page**): title "What are creators
   saying about {brand} vs {competitors}?", the share of voice and the benchmark as tables, the
   features compared, friction and framing as sections with quotes and links, the method (window,
   caps, that no post carries a paid label in Atlas) and gaps. The primary M3 reader's section leads.
10. **Findings**, when saving was confirmed (the Save answer in step 1, or M4 for a scheduled run;
    the link is kept as **Page**, Publishing says):
    `append_insights`, `runKey` `market-signal-{profile}-{ISO week, e.g. 2026-W50}`, anchored on
    the brand's own account, `detail.window` set, at most 10 findings.
11. **Delivery** per `marketsignal:routing`, as **Reports**, Delivery.

## 4. Scheduled market signal

After the first run with a weekly M5, offer "Track this weekly?" Yes, weekly (Recommended) / Not now,
and follow **Schedules**. A scheduled run follows 3 with no question and `SKILL.md`, **Unattended
runs**; any of M1 to M5 missing gives the setup-needed page.
