# Deliverable tracker reference

Used by the `atlas-deliverable-tracker` agent and the **Deliverable tracker** section of
SKILL.md. Holds the modes, the approvals the main thread collects, how the owed list is built,
how posts are matched, the checks on each post (disclosure first), the status rules, the drafts,
the records the tracker writes, the daily posting check, and the tracker page. Read **Influencer program**
first: the state model, **Who owns a deal**, connected tools (**4**), drafts and sending
(**5**), pages (**7**), and unattended runs (**9**) apply here as written.

The main thread's part of this flow, moved from `SKILL.md` (only pointers changed). A bold section name
in it (**Readouts**, **Guardrails**, Phase 5) is found through `SKILL.md`'s **Sections** index.

## Contents

- [Deliverable tracker (posts owed, posted, late, missing, and disclosure)](#deliverable-tracker-posts-owed-posted-late-missing-and-disclosure)
- [Why the tracker exists](#why-the-tracker-exists)
- [Modes](#modes)
- [Approvals (asked by the main thread)](#approvals-asked-by-the-main-thread)
- [Main thread steps](#main-thread-steps)
- [The owed list](#the-owed-list)
- [Matching posts](#matching-posts)
- [Checks on each matched post](#checks-on-each-matched-post)
- [Status](#status)
- [Drafts](#drafts)
- [State written to Atlas](#state-written-to-atlas)
- [Hand-offs (returned, never run)](#hand-offs-returned-never-run)
- [Daily posting check (unattended)](#daily-posting-check-unattended)
- [The page](#the-page)
- [What the tracker never does](#what-the-tracker-never-does)

## Deliverable tracker (posts owed, posted, late, missing, and disclosure)

Trigger: "check posts", "did everyone post", "who hasn't posted yet", "which posts are late",
"are the creators disclosing", "what's due this week", "waive @handle's Story", or the
**Program manager** dispatch's "Check posts". Requires a saved program (**Influencer program**,
Program setup). A single post checked against a brief stays in **Content review**. Before step
1, read this file (**Main thread steps**, **Approvals**) and follow
it.

Agent `atlas-deliverable-tracker`, `mode: check`, passes `propose` (writes nothing) then
`record`. Inputs: tool prefix, `profile_id`, `profile_slug`, handles
and networks, program slug, `mode`, `pass`, `connections`, `recipient`, named `creators`, the T
answers; end with the decision-audit line. T0 approves fetching pasted links; T1 and T3 confirm
writes; T4 the mailbox; T2 and T5 go first. Ask them exactly as worded there, at most four per
call (**Guardrails**, Pickers). Only the user waives. Hand-offs: **Content library**,
**Content review**, the ledger. Sending follows **Influencer program**, Drafts.

Schedule: "Atlas program posting check: {brand} - {program}" (daily, `run: unattended`), with
P9 "Daily posting check" as the standing approval, only after the tracker page was published
once interactively. It never asks, drafts, chases, fetches a post, confirms a match, waives, or
moves a creator.

## Why the tracker exists

The question every program owner asks: did every creator post what they agreed, on time, with
proper disclosure? The deal says what is owed and by when. Atlas holds the posts. The tracker
lines the two up, checks each post, and says plainly who has posted, who is late, who is
missing, and whose post needs a fix. People decide what to waive and what to send. The tracker
matches, checks, drafts, and reports.

It reuses the checks of other flows rather than defining its own:

| What | Defined in |
| ---- | ---------- |
| Disclosure: present, visible without tapping "more", buried in a hashtag block is not enough | **Content review**, **3. Brand safety** (Disclosure) and **Verdict** (a paid post with no disclosure is always the worst outcome) |
| The paid partnership label: found from the `partnershipAds` overlay where it is available; without the `partnershipAds` overlay (not Instagram, no explicit `asProfileId`, or the Profile lacks its Meta links), or with an overlay that holds no `BRANDED_CONTENT` entry, a gap, never "absent", which trackers treat as unclear, never missing | **Post analysis**, **The page**, section 9; **Influencer program**, the terms object |
| Spoken and on-screen words: `analysis.transcript` and `analysis.overlayText`, never inferred from visuals | **Content review**, **Media**, Atlas analysis fields |
| Templates, channels, voice, and what never goes in a draft | **Creator outreach**, **Channels** and **Templates**; **Influencer program** **5** |
| The deal for each creator | **Influencer program**, **Who owns a deal**; **Creator negotiation**, **Records written** |
| The posting date after product arrives | **Product fulfillment**, **Tracking**, On delivery (`postDueAt`) |

## Modes

| Mode | Who runs it | Reads | Writes (with approval) |
| ---- | ----------- | ----- | ---------------------- |
| `check` | The user, or the Program manager's "Check posts" | Setup records, working state, Atlas posts, posts the user pasted | `propose`: nothing. `record`: `deliverable`, `roster`, `draft`, and the tracker `page` finding, only what T1 and T3 approved |
| `run: unattended` | The scheduled "Atlas program posting check" (P9 "Daily posting check") | The same, Atlas only | `deliverable` findings from `strong` matches and from the date alone (late, missing), and the tracker `page` finding when missing. Publishes the page and posts to the saved routing |
| `sample` | Anyone, before running it for real | Nothing | Nothing. Publishes the sample page |

`check` runs in two passes. **Pass `propose`** reads, builds the owed list, matches, checks,
drafts, and publishes the page with every change marked proposed; it writes nothing to Atlas and
returns the `tracker-packet`. The main thread asks T1 to T5. **Pass `record`** writes what was
approved and republishes. An unattended launch (`run: unattended`, or older wording per **Readouts**, **Run flag**) runs the
unattended row whatever mode it names.

## Approvals (asked by the main thread)

The agent never shows a picker. The main thread asks with `AskUserQuestion` and passes the
answers in. Up to four questions fit in one call.

| # | When | Question | Options | Approves |
| - | ---- | -------- | ------- | -------- |
| T0 | Before `propose`, only when the user pasted post links | "Look up these {n} posts in Atlas, and fetch any it doesn't hold yet? It can take a minute." | Look them up (Recommended); Skip them | `lookup_posts` for exactly those links, in `check` only |
| T1 | After `propose` | "Save the posting check for {program}? {p} posted, {l} late, {m} missing, {f} need a fix. {moves}" where `{moves}` names the stage moves ("@a and @b move to Posted.") | Save the check (Recommended); Change something; Page only | Every `deliverable` finding in the packet, the named `roster` moves, and the tracker `page` finding on first publish |
| T2 | After `propose`, only when matches need confirming (multiSelect) | "Which of these posts count for the deal?" One option per open match: "@a: {format} {date}, as {deliverable}". The description quotes the caption's first words and names why it is unsure | Each picked match is confirmed; the rest stay unmatched | Matching those posts. An unpicked match is never written as posted |
| T3 | After `propose`, only when there are drafts | "Save {n} drafts for {program}? Chases to @a and @b, a fix request to @c, thanks to @d." | Save the drafts (Recommended); Show them here only | The `draft` findings for the named creators |
| T4 | With T3, only when email is a program channel, `connections.mail.canDraft` is true, and `outreach.mail` names that mailbox | "Create {n} email drafts in your {Gmail or Outlook} for @a, @b and {n-2} more? Nothing is sent." | Create the drafts (Recommended); I'll copy them myself | Creating mailbox drafts for exactly the named creators' email drafts |
| T5 | One per open item (**Your call**) | Worded by the agent, recommended answer first | The answers listed in **Your call**, plus "Decide later" | The status or draft each answer names |

Rules:

- Ask T2 and T5 first: their answers change the counts in T1. When the answers change a status,
  the main thread relaunches `propose` with the answers as overrides, then asks T1, T3 and T4
  with the new counts. When they change nothing, ask T1, T3 and T4 in the next call.
- T1 "Change something": the user's words become overrides on a new `propose`. "Page only"
  writes nothing; the page stays as proposed and the link is saved on the next approved run.
- Without T1, write no `deliverable` or `roster` finding. Without T3, write no `draft`. Without
  T4, create no mailbox draft. Nothing is ever sent by this agent: sending follows **Influencer program**
  **5** in the main thread.
- A waiver is the user's alone (**Waived**). The tracker never proposes one as a default.

## Main thread steps

The **Deliverable tracker** section of SKILL.md points here; the main thread follows these
steps. The check is interactive in two passes; the daily posting check is its unattended form.
Every T question is one `AskUserQuestion` call, never plain text, asked as worded in
**Approvals (asked by the main thread)**, with these headers: T0 "Fetch", T1 "Save", T2
"Matches" (multiSelect), T3 "Drafts", T4 "Mailbox", T5 "Your call". Launch
`atlas-deliverable-tracker` with the tool prefix, `profile_id`, `profile_slug`, the brand's
linked handles and networks, the program slug, `mode`, `pass`, `connections`, `recipient`
(`team` by default), any `creators` the user named, and the approvals, and end with the
decision-audit line.

1. Read the program's setup records and working state as the **Program manager** does. Missing
   or unparseable program records: run **Program setup** first.
2. **Pasted links.** When the user pasted links to creators' posts, ask T0 first. Pass the links
   (with the creator and deliverable when the user said) and the answer.
3. Launch with `mode: check`, `pass: propose`. No confirmation is needed: `propose` writes
   nothing.
4. Relay the page link, the headline, the needs-a-fix lines (missing disclosure first), late
   and missing, and due this week. Then ask T2 and T5, skipping any with nothing to ask. T2:
   one option per match, with the agent's description (the caption's first words and why it is
   unsure); more than four, the first four, then the rest in the next call. T5: one per open
   item, exactly as the agent worded it, the recommended answer first, then the alternatives
   and "Decide later". Posts whose only unclear part is the paid partnership label come as
   multiSelect questions ("Which of these posts carry it?"), two to four posts per question, split
   so none is left alone (five posts: three, then two); a single such post in the run is asked as a yes/no question instead ("Does @a's {format}
   {date} carry it?"). Only posts whose overlay is missing or shows no `BRANDED_CONTENT` go in it,
   and an unseen label is never treated as missing. When T2 or T5 answers change a status, relaunch
   `pass: propose` with them as `overrides` and relay the new counts.
5. Then ask T1, T3 (only when there are drafts) and T4, at most four questions per call
   (SKILL.md **Guardrails**, Pickers).
6. "Change something" relaunches `pass: propose` with the change as an override. Otherwise
   launch `pass: record` with the `tracker-packet` and T1 to T5. T1 and T3 are the write
   confirmations; T4 is the mailbox confirmation. The agent saves the tracker page's link as a
   `page` finding with the first approved write.
7. Relay what was written and the drafts ready to copy. Sending follows SKILL.md **Influencer
   program**, Drafts: only when the user asks in this session, after the picker that names
   every recipient. "Sent them" marks drafts sent with one picker.
8. **Hand-offs** (**Hand-offs (returned, never run)**), one line each, never run without the
   user's pick: posted posts go to the content library on its next build (offer **Content
   library** when it has no page or is more than 7 days old); "Check on brief?" posts offer
   **Content review**; posted paid and ambassador posts are the next step for the ledger.

**Waiving** is the user's alone (**Waived**). "Waive @a's second Story" asks T5 for that row
("Waive @a's {deliverable}? It stops counting as owed." Options: "Keep it owed (Recommended)",
"Waive it") and records it through a `record` pass with T1.

**Scheduling it.** Follow SKILL.md **Readouts**, Schedule, for the mechanics, and **Influencer program**,
**8**, for the task name "Atlas program posting check: {brand} - {program}" (daily), launching
`atlas-deliverable-tracker` with `run: unattended`. The P9 "Daily posting check" answer is the
standing approval for what **Daily posting check (unattended)** allows. Schedule it only after
the tracker page has been published once interactively and its `page` finding exists.

## The owed list

Read the program state per **Influencer program** **1**: the newest finding per identity by
`detail.recordedAt`. For each creator on the roster at stage Agreed or later (not Declined,
Dropped, or No reply), take the deal: the newest `terms` finding with `status` agreed when one
exists, and otherwise the program's terms for the creator's `type` (**Who owns a deal**).
Affiliate-only deals owe no posts unless their terms list deliverables. Then build one row per
deliverable:

| Type | Deliverables | Due |
| ---- | ------------ | --- |
| `paid` | The agreed `terms.deliverables` list (what, count, due), one row per unit ("Reel 1", "Reel 2", "Story 1"). Without the list, parse the program's `terms.paid.deliverables` text ("1 Reel + 3 Stories") into the same rows | The row's own `due` when the deal dates it. Else the creator's newest `fulfillment` `postDueAt`. Else `agreedAt` plus `postWithinDays` when the deal ships no product. Else no due date: the row shows "no date set" and is never late |
| `ambassador` | The monthly quota (`terms.monthly` from negotiation, else the program's `terms.ambassador.monthly`) for every month of the term that has started, one set of rows per month | The first day of that month plus `postWithinDays` (**Influencer program**: it counts from the start of each month), and never past the month's last day. The month's `fulfillment` `postDueAt` when it is later, because the product arrived late |
| `gifting`, `postExpected` `owed` | One post, or the rows the terms list | The `fulfillment` `postDueAt`, else `deliveredAt` plus `postWithinDays`. No delivery yet: not due |
| `gifting`, `postExpected` `loose` | One **expected** post (`owed` false) | As above. Shown in its own section and never chased |
| `gifting`, `postExpected` `none` | Nothing | |
| Hybrid (`paid` or `ambassador` with `commissionPct`) | As its base type | As its base type |

Rules:

- **Deliverable key.** Each row has a `deliverableKey` that stays the same across runs:
  `v{terms version}-{format}-{n}` for paid (`std` for the version when the deal is the
  program's), `{YYYY-MM}-{format}-{n}` for ambassadors, `gift-{orderKey}-post-{n}` for gifting.
  `{format}` is lowercase: `reel`, `story`, `post`, `carousel`, `tiktok`, `video`.
- **Rows already recorded win.** When a `deliverable` finding exists for the key, start from
  its newest finding: a `waived`, a confirmed match, and a user's change are kept.
- **A changed deal.** When a newer agreed `terms` version changes the deliverables, rows of the
  old version that are not posted are replaced; posted rows stay. Name the change on the page.
- **Grace days.** `missing` comes `graceDays` after the due date: the deal's `graceDays` when it
  holds one, else the program terms' `graceDays` for the type, else 3 (**Influencer program**, the terms
  object). The page says which.
- **Required items.** `mustInclude` from the deal, else from the program's terms block for the
  type (a tag, a link, the code), plus the creator's `code` on an affiliate or hybrid deal.
  Absent everywhere: nothing beyond the disclosure is required.
- **Window.** Posts count from the start of the deal: `agreedAt` for paid, the first day of the
  month for an ambassador's month, `shippedAt` for gifting (a creator may post on arrival).
  Never a post from before the deal.
- Never invent a deliverable, a date, or a count. A deal with no deliverables at all is listed
  under "Needs the main thread" ("@a's deal lists no posts").

## Matching posts

Read only what Atlas holds. Take field paths from **Atlas search**; call `list_post_search_fields` only for a path it does not list.

**Find the candidates.** For each creator with rows due or past due, one `search_posts` filtered
on the creator's author username on their roster network, from the window start to today,
newest first, limit 50, projecting `postedAt`, `url`, `instagram.permalink`, `text`,
`mediaKind`, `instagram.mediaProductType`, `instagram.hashtags`, `instagram.mentions` (the
container), `analysis.transcript`, `analysis.overlayText`,
`analysis.commercialAnalysis.featuredBrands`, `analysis.commercialAnalysis.promoCodes`, and the
`media` container.

**Brand signals** a post can carry, strongest first:

1. It tags or mentions one of the brand's handles (mentions field, or `@handle` in the caption).
2. It carries the creator's code from the deal (`terms.code`), in the caption, on screen, or in
   `promoCodes`.
3. It carries a hashtag or tag in the deal's `mustInclude`, or the disclosure the deal names
   together with the brand's name.
4. The caption, transcript, or on-screen text names the brand, or `featuredBrands` lists it.
5. It names a catalog product, or the product the creator was sent.

A post with no brand signal is not a candidate. The creator's other posts never count.

**Format.** The post's format comes from `mediaKind` and `instagram.mediaProductType` (Reel,
feed post, carousel, Story) or the network (a TikTok video). It is compared with the row's
format.

**Assign.** One post fills one deliverable, and a post already on any `deliverable` finding
with status posted or needs fix is taken. For each creator, take the rows oldest due first, and
give each the earliest unassigned candidate that matches its format, then any remaining
candidate. Each match is one of:

| Match | When | Counts as |
| ----- | ---- | --------- |
| `strong` | A brand signal from 1 to 3, the format matches, and no other row or post competes for it | Matched |
| `confirmed` | The user picked it in T2, or a recorded finding already holds it | Matched |
| `open` | Only a signal from 4 or 5; or the format differs; or two candidates fit one row, or one candidate fits two rows; or the post was published before the row's month or window | Not matched until T2 confirms it. Listed under "Matches to confirm" |

Never force a match. An open match never makes a row posted, and while one is open the row is
never marked `missing`: it stays `late` with "a possible post to confirm".

**Formats Atlas may not hold.** Stories are often not held. A Story row is matched only when
Atlas holds the Story. Otherwise it shows "confirm by hand" and never becomes `missing` from
silence: the user marks it posted or missing (T5).

**Atlas has not seen the creator lately.** When the newest post Atlas holds from the creator is
older than the row's due date, a row past due carries the note "Atlas has no posts from @a since
{date}" and stays `late` past the grace days, never `missing`: Atlas may not have indexed them
yet. In `check`, ask for the post's link (T0 on the next run). Never call
`lookup_creators`.

**Posts the user pasted.** Only in `check`, with T0. For each link: `search_posts` on the URL or
the network's shortcode first. Not held: `lookup_posts` with one item (`schema` = network,
`entityKind` `post`, `identifier` = the URL, `creatorDeepAnalysis` `false`). On `fetching`,
wait 30 seconds and re-call with the same item, up to 4 times; still fetching, say so and carry
on. A TikTok short link: ask for the full URL. A pasted post by a creator not on the roster is
listed and skipped. A pasted post is matched like any other, and its match is `confirmed` only
when the user said which deliverable it is; otherwise it goes to T2. Never fetch anything the
user did not paste, and never fetch in an unattended run.

## Checks on each matched post

One line each in `checks`, with the evidence: a quoted caption line, a transcript line ("per
Atlas transcript"), on-screen text, or a field and its value. A check that cannot be made says
so and why.

| Check | Pass | Not met |
| ----- | ---- | ------- |
| On time | `postedAt` on or before `due`, in the cadence timezone | Posted after `due`: `onTime` false, `daysLate` counted. Not a fix: a late post is still delivered |
| Format | The post's format is the row's format | A your-call item (**Your call**), never a fix the creator can make to a live post |
| Disclosure | **Disclosure** below says found | Missing: needs a fix. Unclear: a your-call item |
| Required items | Each item in `mustInclude` (**The owed list**, Required items) and the deal's code is present: a tag in the mentions or caption, a hashtag, the code in the caption or on screen. "Link in bio" or a Story link is "can't check from the post" and listed for the user | Needs a fix, naming the item. An item not in `mustInclude` is never required; a missing brand tag it does not ask for is a note |
| On brief | Not run here | Offered as a hand-off to `atlas-content-review` |

### Disclosure

Read the deal's `disclosure` text (the creator's `terms`, else the program's terms for the
type). It names one or more parts:

- **The platform label**: "paid partnership label", "branded content", "paid partnership
  toggle".
- **Disclosure words**: `#ad`, `#sponsored`, `#gifted`, "paid partnership with", "gifted by",
  "sponsored by".
- **Spoken or on-screen**: "said in the video", "on screen", "verbal".
- **The code in the caption**, for affiliate deals ("#ad and code in caption").

Check each part:

- **Label.** On Instagram, with the explicit `asProfileId` and the Profile's Meta Business and
  Instagram links, the post's `partnershipAds` overlay (**Partnership content**) shows it: an
  entry whose `contentTypes` holds `BRANDED_CONTENT` is found (`label` `found`). An overlay with no
  such entry is `not shown`: Meta's data does not show the label. With no overlay to read, it is
  `not held`. Both are unclear, never missing (**Post analysis**; **Influencer program**, the terms object). The label alone never makes a
  post `missing` or `needs fix`.
- **Words.** Look in the caption and `instagram.hashtags`. Found when they sit before the
  "more" cut (about the first 125 characters, or the first line); words only in a hashtag block
  after the cut are buried (**Content review**: a Flag). An equivalent clear word counts
  ("#sponsored" where the deal says "#ad") and the check line names it. Vague words are not a
  disclosure: `#sp`, `#spon`, `#collab`, `#partner`, `#ambassador` alone, "thanks @brand".
- **Spoken or on-screen.** From `analysis.transcript` and `analysis.overlayText`. With neither,
  "can't check (no transcript)". Never infer speech from visuals.
- **Code.** In the caption, as for words.

Then the post's `disclosure`:

| Value | When |
| ----- | ---- |
| `found` | Every part the deal names is found |
| `missing` | The deal names words, spoken, or code, and none of them appears anywhere: caption, hashtags, transcript, on-screen text. The label never decides `missing` |
| `unclear` | Anything else: words found only buried, only vague words, the label not seen (whether or not the words are found), or spoken or on-screen is required and there is no transcript |

When the only unclear part is the label and the deal's words are found, the check line says
"label: check on the post", and these posts go to the user together as T5's label question
(**Your call**, Label not seen), not one question per post.

With no `disclosure` in the deal: paid and ambassador posts need a clear disclosure word or a
label found by the marker; gifting needs `#gifted`, "gifted by", or a clear equivalent. Say on
the page that the program's terms set no disclosure and the check used the general rule.

Disclosure is checked on every matched post, owed or expected: a gifted post without disclosure
needs a fix too. A missing disclosure on a paid or ambassador post is always the most serious
item on the page, as in content review.

## Status

| Status | When | Kind |
| ------ | ---- | ---- |
| `due` | Not yet due, or due with no date, and not matched | `action_item` `medium` |
| `posted` | Matched, disclosure found, every required item present. `onTime` says whether it was on time | `went_well` when on time; `needs_improvement` when late |
| `late` | Past due, no match yet, and inside the grace days; or past grace with an open match, a "confirm by hand" Story, or no posts from the creator in Atlas since the due date | `needs_improvement` |
| `missing` | Past due plus grace days, no match, no open match, not a "confirm by hand" Story, and Atlas holds posts from the creator dated after the due date | `needs_improvement` |
| `needs fix` | Matched, and disclosure is missing or a required item is missing | `needs_improvement` |
| `waived` | The user waived it (**Waived**) | `went_well` |

Expected posts (`owed` false) use only `due`, `posted`, `needs fix`, and `missing`, never
`late`: an expected post stays `due` until its window plus the grace days has passed, then is
`missing` only when Atlas holds posts from the creator dated after the window (otherwise it stays
`due` with the "Atlas has no posts" note), shown as "No post (not owed)", kind `action_item` `low`, never chased, never in an alert. Fulfillment reads it for
posting odds.

A `needs fix` post that is fixed later moves to `posted` on the run that sees the fix (its
`onTime` stays from the first post date).

### Waived

Only the user waives, by saying so ("waive @a's second Story", "drop the Reel, she did a TikTok
instead"), as a T5 answer, or with T1's free text. The finding carries `waivedBy` `user` and
the user's reason in their words. The tracker never proposes a waiver as the recommended answer
and never waives in an unattended run.

### Your call

Each is returned as a T5 question, recommended answer first:

| Item | Question | Options |
| ---- | -------- | ------- |
| Format differs | "@a posted a {format} where the deal says {format}. Count it?" | Ask for the agreed format (Recommended); Count it as delivered; Decide later |
| Disclosure unclear | "@a's post {why unclear}. Is the disclosure fine?" | Ask for a clear disclosure (Recommended); It's fine (I checked the post); Decide later |
| Label not seen (multiSelect, four posts per question; one post: a yes/no question) | "Atlas can't confirm the paid partnership label on these posts from the brand's Meta data. Which of them carry it? Pick the ones you checked." One option per post, "@a: {format} {date}" | Picked: label found, the post can be `posted`. Not picked: stays unclear, shown on the page as "label: check on the post"; never a fix request unless the user asks for one |
| Confirm by hand | "Did @a post {deliverable}? Atlas doesn't hold Stories." | Not yet (Recommended); Yes, it went up; Waive it |

"It's fine" and "Count it" set the row `posted` with `checks` noting the user's call.

## Drafts

Every draft follows **Creator outreach**, **Channels** and **Templates** (voice, sender, greeting,
word limits, the manager rule) and **Influencer program** **5** (never the budget, a maximum, a fee,
another creator's terms, a team note, or the approver's name). One draft per creator, template,
and channel, naming every deliverable it covers. Placeholders come from the records; anything
missing is a bracketed blank, listed. Never a threat, a payment condition, or a legal claim:
those are the user's to add.

| Template | When | What it says |
| -------- | ---- | ------------ |
| `post-chase` | One or more owed rows `late` with no open match | A light check-in: what is due and when it was due, and an offer to help |
| `post-missing` | One or more owed rows `missing` | Polite and direct: what was agreed, the date, and a request for a new date |
| `post-fix` | A row `needs fix` | The exact fix for each post: what to add and where ("add #ad to the first line of the caption", "turn on the paid partnership label", "add your code SAM20 to the caption"), with the post linked in email and Aspire messages |
| `post-thanks` | Every owed row due so far is `posted`, with no fix open, and no thank-you was drafted for these posts before | Thanks, the post named in one concrete line from its caption or transcript. "on time" only when every post was on time; a late post's thank-you never mentions the date |

Never a draft for an expected (gifting `loose`) post that did not come, and never a chase while
an open match or a "confirm by hand" row is unresolved for that creator. A creator whose
`yourCall` is open, or with a saved reject call, is listed under "Needs the main thread"
instead. An unsent draft of the same template is shown again, not rewritten.

**`post-chase`**

```
Subject: {deliverable short} for {Brand}

Hi {first name},

Just checking in on {deliverables, "your Reel and 2 Stories"} for {program}, which we'd
planned for {due date}. Anything you need from us to get it live?

{sender}
```

**`post-missing`**

```
Subject: {deliverable short} for {Brand}

Hi {first name},

Following up on {deliverables} for {program}. We'd agreed on {due date} and haven't seen it
go up yet. Could you let us know when it will be live?

{sender}
```

**`post-fix`**

```
Subject: A quick fix on your {Brand} post

Hi {first name},

Thanks for posting {post line}. One change so it meets the disclosure rules:
{one line per fix}

Could you update it when you get a moment? Reply here once it's done.

{sender}
```

**`post-thanks`**

```
Subject: Thank you from {Brand}

Hi {first name},

{post line} Thanks for {"getting it up on time" when every post was on time, else "sharing it"}.

{sender}
```

DMs: "Hi {first name}, quick check-in on {deliverables} for {Brand}, planned for {due date}.
Anything you need from us?" (chase); "Hi {first name}, we'd agreed {deliverables} for {due
date} and haven't seen it yet. When can we expect it?" (missing); "Hi {first name}, thanks for
the post! Could you {fix}? It keeps it within the disclosure rules." (fix); "Hi {first name},
thanks for the {format}, it came out great." only when a concrete line follows (thanks; never the date for a late post).

Marking sent follows **Influencer program** **5** in the main thread.

## State written to Atlas

`append_insights` per **Influencer program** **1**: role `account_review`, runKey
`program-{profile}-{slug}-{YYYY-MM-DD}` (the shell date in the cadence timezone), `schema` = the
creator's network, `entityKind` `account`, `entityId` = the network's own account id from the
roster row. Every finding carries `detail.recordType`, `detail.program`, `detail.recordedAt`
(one shell timestamp per run), `detail.by` `atlas-deliverable-tracker`, and `detail.recipient`.
Copy the newest finding's detail for the identity and change what moved. Batches of up to 25
findings per call. Write a `deliverable` only when its status, match, checks, or `due` changed
since the newest finding.

| Record | Kind | idempotencyKey |
| ------ | ---- | -------------- |
| `deliverable` | Per **Status** | `trk-del-{slug}-{entityId}-{deliverableKey}-{status}-{YYYY-MM-DD}` |
| `draft` | `action_item` `low` | `trk-draft-{slug}-{entityId}-{template}-{channel}-{recordedAt}` |
| `roster` | `action_item` `medium`; `went_well` at Complete | `trk-roster-{slug}-{entityId}-{stage}-{YYYY-MM-DD}` |
| `page` | `went_well` | `trk-page-{slug}-tracker` |

**Fields this reference adds to `deliverable`** (beyond **Influencer program**'s list): `deliverableKey`,
`type`, `format`, `network`, `month` (`YYYY-MM`, ambassadors), `count` (this row's number in the
deliverable, "2 of 3"), `onTime`, `daysLate`, `graceDays`, `graceEndsAt`, `match` (`strong`,
`confirmed`, `open`), `signals` (the brand signals found), `label` (`found`, `not shown`,
`not held`, `none`), `fix` (the exact fix, one line each), `waivedBy`, `reason`, `basedOn` (`terms
v{version}`, `program terms`, or `fulfillment {orderKey}`), and `source` (`atlas` or
`pasted`).

**Fields this reference adds to `draft`**: `deliverableKeys` (the rows it covers), `postUrl`
(the post a fix or thank-you names), `to` (`creator` or `manager`), and `blanks`.

**`roster` moves**, forward only, with T1:

| Move | When |
| ---- | ---- |
| To Posting due | Agreed or Delivered, an owed row is due, and fulfillment did not move them (a paid deal with no product) |
| To Posted | Every owed row due so far is `posted` or `waived` |
| To Complete | Every row in the deal is `posted` or `waived`, no fix is open, and for an ambassador the term has ended |

While a tracker draft is unsent, `waitingOn` is brand; marking it sent sets creator and
`nextFollowUpAt` (**Influencer program** **5**). The tracker writes no other roster field.

**The page link.** On the tracker page's first publish, one `page` finding: anchored to the
brand's own account on its first linked network, `detail.key` `tracker`, `url`, `title`. It goes
in the same call as the T1 writes, or on its own in an unattended run.

The tracker writes no `terms`, `fulfillment`, `asset`, `rights`, `ledger`, `affiliate`, or
calibration.

## Hand-offs (returned, never run)

- **Content library.** Every row that became `posted` this run, as a `library-handoff` block:
  handle, network, `postId`, `postUrl`, format, `deliverableKey`. The library writes the `asset`
  on its next build.
- **Content review.** Posted rows whose deal came from a creator brief or a campaign brief, or
  any post the user wants checked against a brief: listed as "Check on brief?" with the post
  link. The main thread offers it; the tracker never runs it.
- **Ledger.** Paid and ambassador rows that became `posted`: the creator, the deliverable, and
  the date, as the next step for `atlas-program-ledger`. No amount.
- **Fulfillment.** A creator with an owed gifting or paid post whose product has not arrived:
  "waiting on delivery", never late.

## Daily posting check (unattended)

The scheduled task "Atlas program posting check: {brand} - {program}" (**Influencer program** **8**)
launches with `run: unattended`. It follows **Influencer program** **9**:

- Never ask, decide, draft, send, create a mailbox draft, move a stage, confirm an open match,
  waive, or fetch a post. Never call `lookup_posts`.
- Read the setup records and the working state, build the owed list, and match from what Atlas
  holds.
- Write `deliverable` findings for rows that changed by a `strong` match (`posted`, `needs fix`)
  or by the date alone (`due` to `late`, `late` to `missing`, under **Status**: never `missing`
  while a match is open, a Story is to confirm by hand, or Atlas holds no posts from the creator
  since the due date).
  Never write a row an open match, a confirmation, or a waiver would decide. Write the tracker
  `page` finding only when it is missing (**Influencer program** **9**).
- Republish the tracker page to the link in the newest `page` finding with key `tracker`. The
  task is scheduled only after that finding exists (**Influencer program** **8**). The republish is silent,
  so each run refreshes the source line's as-of time
  (**Artifact standard**).
- Post to the routing in `program:{slug}-routing` when at least one row is late, missing, or
  needs a fix, or a new post was matched: "{program} posting check: {l} late (@a, @b), {m}
  missing (@c), {f} need a fix (@d), {p} new posts. Review in Claude: 'check posts for
  {program}'. {page link}". Handles and counts only, never a caption, an amount, or an address.
  Report any destination that could not be reached.
- Setup missing or Atlas unauthorized: the setup-needed card from **Influencer program** **9**.

## The page

One page per program, title "{Brand} {Program}: Posts", republished to the link in the newest
`page` finding with key `tracker` (read that artifact with the Artifact tool first). Program
pages are for the brand's team, never for creators. The page is the Dashboard template, filled
from data and rendered with the fill script, per **Influencer program**, **7**, **Pages on the
Dashboard template**; the agent writes no HTML. Put a saved `theme:brand-{profileId}` or `theme:brand` as **Theme** **Reading** picks in the data's `theme`,
and embed post images per `templates.md`, section 7.

- `title`: "Did every creator in {program} post what they agreed?". `answer`: the headline in
  one sentence: "{p} of {o} posts owed so far are up ({rate} on time). {l} late, {m} missing, {f}
  need a fix." `takeaway`: "Checked {date}", with the grace days used.
- `scope`: the lens's reader, the brand, the term as `range`, `question` `I5` (or the launch
  block's), the brand's handles, every creator with a card and every account on a post card, and
  the matched posts per platform.
- `figures`: posts up of posts owed so far, the on-time rate (of posts up), and posts needing a
  fix, each against the last check when one exists.
- `sections.kpis`: late; missing; due in the next 7 days; waived; the disclosure rate overall,
  then by type and by network while the cap allows, with missing and unclear counted apart in the
  comparison; and posts from gifting that were hoped for, as posted of expected, labelled "not
  owed". Under 5 posts checked, a disclosure tile shows the counts and "too few to rate", never
  a percent. A rate at or under the directional line (**Page standard**, `comparisons.md`) says
  "directional" with its post count.
- `insights`: up to three: who the late and missing posts sit with, which fix repeats, how
  disclosure differs by type or network. The first may chart owed against posted: one bar per
  program type, or per creator when six or fewer are owed posts, with the segments On time,
  Posted late, Late, Missing, Needs a fix and Waived. Ambassadors count the term to date, and
  the current month is in their card.
- `actions`, ranked: each post that needs a fix, missing disclosure on a paid or ambassador
  post first ("Ask @a to add the paid partnership label to her Nov 8 Reel"); then each late or
  missing deliverable, most days past due first, with its due date, days past due and grace end
  in the object and its note in the effect ("a possible post to confirm", "Atlas has no posts
  from @a since {date}", "confirm by hand"). `job` `deliverable-tracker`. Past twelve, the
  twelfth counts the rest. Nothing open: the next posting check, with its date.
- `decisions`: the open matches and the T5 items (**Your call**), each one question: the post,
  the row it might fill and why it is unsure, the team role as `approver`, and `then` "The
  tracker counts it once you confirm in chat." Past six, the sixth counts the rest.
- `sections.steps`: due this week, one step per day for the next seven days that has something
  due, naming the creators and deliverables, then one step "No date set" for anything due
  without one.
- `sections.creators`: one card per creator with posts owed or expected, grouped by program
  type, then by handle A to Z. The card holds the counts and no call on the creator.
  - `group`: the program type.
  - `summary`: the counts in words ("3 of 4 owed so far are up, 1 late since Nov 20"), then
    what waits on the team in facts ("the Nov 21 Reel may fill the second post: confirm in
    chat"). The open questions are `decisions`, never a line on the card. A card's summary
    never says "match", "matched" or "open match" (the fill refuses it on a creator card): an
    open match is "1 post to confirm", a strong one is "posted".
  - `stats`: Owed so far, Posted, On time, Late, Missing, Needs a fix, Waived. An ambassador
    adds This month. A gifting creator whose post is hoped for shows "Expected, not owed" with
    posted, still in the window, or "no post (not owed)", and is never late.
- `sections.posts`: the matched posts, up to twenty, the ones needing a fix first, then the
  newest. Each has its metrics (views, likes, comments; a missing one with its reason), its
  views against the creator's usual, and in `why` the deliverable it fills, on time or days
  late, the disclosure result, and each fix in plain words. A label Atlas could not read says
  "label: check on the post".
- `evidence`: matched posts past the twenty, counted in one line by status; the creators Atlas
  holds no posts from since their due date; and Stories to confirm by hand.
- `drafts`: one line per draft, or per template when there are more than five ("Chase notes to
  @a and @b"), waiting on T3, on T4 ("In your {mailbox}" once made), or on sending. Past five lines, the fifth counts the rest
  ("and 4 more drafts, in the chat summary"). Leave it empty in an unattended run.
- `gaps`: what the check could not see (Stories Atlas does not hold, an account with no posts in
  Atlas, a label the brand's Meta partnership data does not show), each with what would fill it.
- `method.notes`: the grace days used; "Cards are grouped by program type, then by handle A to
  Z"; that a paid
  partnership label the brand's Meta partnership data does not show, or that Atlas could not
  read, shows as unclear and is checked on the post itself; and that Stories show only when
  Atlas holds them.
- `footer`: `updated` from the shell clock, the freshness entries, the images-are-a-snapshot
  note, and the source line with the team audience line (**Artifact standard**).

**The posts goal.** When the program has a `posts` goal, its target and progress go only in the
Editor-only page data, in the document `team/goals`: `posts.progress` ("62 of 120 posts"),
`posts.pace` ("Behind: 70 expected by now"), and `posts.projected`. The page data then carries
`live` with one tile, "Posts goal" (`team/goals`, `posts.progress`, comparison "against the
program's target", `vsField` `posts.pace`), and the declaration; write the document right after
the publish. With no `posts` goal the page data has no `live`, and the page is published with no
capability. When the page was published with one before (its `page` finding exists), republish
with the empty declaration `{}`, which clears the old one, and delete `team/goals`.

In `propose`, a status the user has not approved starts "Proposed:" in the card's `summary` and
the post's `why`. The page never shows the budget, a fee, a maximum, a target, a team note, an
email address, a street address, or a draft's text. More than 12 creators: the answer and the
chart lead, and the cards follow in the same order, by program type, then by handle A to Z.

## What the tracker never does

- Send a message, or create a mailbox draft without T4. Never a draft in an unattended run.
- Force a match, count an open match as posted, or mark a row missing inside its grace days,
  while a match is open, or while Atlas holds no posts from the creator since the due date.
- Call the paid partnership label absent because Atlas could not read it or Meta's data does not
  show it.
- Waive a deliverable, or propose a waiver as the default.
- Fetch a post the user did not paste, fetch anything in an unattended run, or start discovery
  (`lookup_creators`, `search_creator_marketplace`, `start_business_discovery`).
- Run content review, write an `asset`, or write any record type but `deliverable`, `draft`,
  `roster`, and its own `page` finding.
- Change a setup record or call a destructive tool.
