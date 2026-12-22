# Roster manager reference

Used by the `atlas-roster-manager` agent and the **Roster review** section of SKILL.md. Holds
who is reviewed, the evidence shown on each creator, the decisions asked, renewals, the drafts,
lookalike seeds, the decision packet, the records the agent writes, and the roster health page.
Read **Influencer program** first. Its state model, page vocabulary, **4** (connected tools), **5**
(drafts and sending) and **7** (pages) apply here unchanged.

The main thread's part of this flow, moved from `SKILL.md` (only pointers changed). A bold section name
in it (**Readouts**, **Guardrails**, Phase 5) is found through `SKILL.md`'s **Sections** index.

## Contents

- [Roster review (the evidence for renew, rebook, re-engage, or pause)](#roster-review-the-evidence-for-renew-rebook-re-engage-or-pause)
- [What the agent does](#what-the-agent-does)
- [Modes](#modes)
- [Who is reviewed](#who-is-reviewed)
- [Reads, per creator](#reads-per-creator)
- [The signals](#the-signals)
- [The evidence on each creator](#the-evidence-on-each-creator)
- [Your call](#your-call)
- [Renewals](#renewals)
- [Drafts](#drafts)
- [Lookalike seeds](#lookalike-seeds)
- [The decision packet](#the-decision-packet)
- [The questions (main thread)](#the-questions-main-thread)
- [Records written](#records-written)
- [The page](#the-page)
- [What the roster manager never does](#what-the-roster-manager-never-does)

## Roster review (the evidence for renew, rebook, re-engage, or pause)

Trigger: "review the roster", "roster health", "how are our ambassadors doing", "who should we
renew", "who should we rebook", "which creators missed posts", "ambassador renewals"; also the **Program manager** dispatch when ambassador renewals are inside the notice
window. Requires a saved program (**Influencer program**, Program setup). Interactive only:
never schedule it; without `AskUserQuestion`, say in one line that the review needs a person to
approve it, and stop.

Before step 1, read this file (**The questions (main thread)** and
**Running the review (main thread)**) and follow it. Launch `atlas-roster-manager` (`mode:
review`; `pass: propose`, then `pass: record` with the `roster-packet`; inputs: tool prefix,
`profile_id`, `profile_slug`, handles and networks, program slug, `connections`, `recipient`,
optional `creators`, `types`). K1 confirms the writes, K2 each pause or drop (the main thread
writes the `roster` row), K4 the mailbox; K3 hands renewals to **Creator negotiation**, K5
lookalikes to **Creator discovery**. Ask them exactly as worded there, at most four per call
(**Guardrails**, Pickers). Sending follows **Influencer program**, Drafts.

## What the agent does

The job: keep the roster healthy. For every creator on an active or recent deal it reads what
they delivered, how their program posts did, what they cost, what they sold, how their audience
reacted, how fast they answer, and which of their posts hit a red line. It shows each creator's
evidence against the program's own terms, lists the ambassador renewals coming due, asks the
user to decide on each, drafts the note the user's decision calls for, and offers the creators
the user picks as lookalike seeds for discovery.

It covers every program type. Ambassadors are the focus: they have a quota, a term, and a
renewal. Paid, gifting, and affiliate creators are reviewed the same way with the signals their
deal has.

The review never labels, ranks, or decides on a creator. Every decision (renew, rebook,
re-engage, pause, drop) is the user's, which the **Roster review** section asks and records.

Interactive only. No schedule runs it, and an unattended run writes nothing.

## Modes

| Mode | What it does |
| ---- | ------------ |
| `review` | The roster review, in two passes (below) |
| `sample` | No creators. A sample page from invented data (**Sample artifacts**) |

- **`propose`** (the default): read, compute, publish the page with every decision left open, and return the decision packet. Writes nothing to Atlas.
- **`record`**: the main thread passes the packet back with the user's answers. Check nothing
  moved, write the approved records, create approved mailbox drafts, and republish the page.

Optional launch inputs: `creators` (handles, to review only these), `types` (limit to some
deal types), `windowDays` (the review window, default 90), and `dormantDays` (default 45).

## Who is reviewed

Read the roster per **Influencer program** **1**: the newest `roster` finding per creator wins.

A creator is reviewed when their newest row is at Agreed or any later stage on the main line
(Details requested through Complete), or at Paused, and:

- the stage is not Complete or Paused, or
- it is Complete or Paused and the row's `recordedAt` falls inside the review window.

Declined, No reply, Dropped, and every stage before Agreed are left out. A handle in `creators`
that is not on the roster, or not reviewable, is listed and skipped.

**The review window** is the last `windowDays` days to today (the shell date in the cadence
timezone, else the user's). For an ambassador whose term started inside the window, it starts
at `termStart`.

**The deal** is the newest `terms` finding with status agreed, else the program's terms for the
creator's type (**Influencer program**, **Who owns a deal**).

## Reads, per creator

From the program's working state (`search_insights` on the prefix `program-{profile}-{slug}`,
newest first, paged to the end), the newest finding per identity:

- `roster`: stage, type, tier, contact, `lastContactAt`, `yourCall`, notes.
- `terms`: the agreed deal, `termStart`, `termEnd`, `version`.
- `deliverable`: every deliverable, its `due`, `status`, `postId`, `postedAt`, `disclosure`,
  `owed`.
- `fulfillment`: `deliveredAt` and `value` (gifting cost).
- `affiliate`: every period, `orders`, `revenue`, `commission`, `currency`, `codeStatus`.
- `ledger`: every line for the creator (`kind`, `amount`, `currency`, `status`, `dueAt`).
- `draft` and `reply`: `sentAt`, `receivedAt`, `channel`, `class`.
- The newest `roster-health` (the last review, for "changed since").

From Atlas (field paths from **Atlas search**; a `list_*_search_fields` census only for a path it does
not list):

- `search_creators` for the account: followers (for the tier and the band), bio.
- `search_posts` on the creator's author username, the review window plus the 90 days before
  it, newest first, projecting the fields of the "Program tracking" row of the required metrics
  (`${CLAUDE_PLUGIN_ROOT}/skills/page-standard/SKILL.md`, section 8), plus `instagram.permalink`, `text`,
  `instagram.mediaProductType`, `analysis.brandSafety`,
  `analysis.commentSentimentBreakdown`, and `analysis.transcript`.
- Once per brand red line (**Atlas tools**, Calibration kinds): one semantic `search_posts` with `queryText` the
  red line's wording, filtered to the reviewed creators' usernames and the window.

Work in batches of ten creators.

**Program posts** are the posts named by `postId` or `postUrl` on the creator's posted
`deliverable` findings. With no deliverable tracker records yet, add posts in the window that
tag or mention the brand's handles, and label
them "matched by mention". **Own posts** are the creator's other posts in the 90 days before
the window's end.

## The signals

Each signal is a number with where it came from, shown as a fact. None is called strong or
weak, and none is compared with other creators. A signal without its data is "not available",
with why.

**Engagement** is likes plus comments on one post. Views are shown beside it, never added. A
post with hidden likes is left out of every engagement figure.

| Signal | Number | Shown only when |
| ------ | ------ | --------------- |
| Quota | Posted ÷ owed: deliverables with `owed` true and `due` on or before today, waived left out. A late deliverable that was posted counts as posted and as late | At least one owed deliverable is due. Gifting with `postExpected` loose or none: "expected, not owed" |
| Trend | Median engagement per program post in the window ÷ the creator's median engagement per own post | Two or more program posts and five or more own posts |
| Cost per engagement | Cost in the window ÷ engagement on program posts in the window (**Cost**) | A cost and at least one program post |
| Revenue | Affiliate revenue over the last three closed periods, against the creator's cost in the same periods, and orders in the last two closed periods | At least one closed `affiliate` period |
| Sentiment | Positive and negative share of comments on program posts (`analysis.commentSentimentBreakdown`) | A breakdown on two or more program posts |
| Responsiveness | Median days from our sent draft to their next reply, over the last three exchanges, against the program's reply window. Auto-replies never count | At least one sent draft |
| Red line posts | The posts below | Always checked on the posts Atlas holds |

Reply windows by tier follow **Influencer program** **5**: nano and micro two days, mid and top 14 days.

**Red line posts** (each one cites the post or the record):

- A `block` red line the red-line search matched on one of their posts in the window.
- A brand safety category above low risk on a program post, or high risk on any post in the
  window.
- A paid partnership with a saved `competitor` in the window, or inside the exclusivity days
  of their deal.
- Two or more program posts with disclosure missing (`deliverable.disclosure`).
- A `creator:*` record the team saved with stance reject after the deal, as the team's decision.

A `warn` red line match is shown as a note.

### Cost

Cost is what the brand spent on the creator in the window, in the program's currency, and is
always labelled with where it came from:

- **From the ledger**, when the creator has `ledger` lines dated in the window: the sum of
  `fee`, `product`, `rights`, and `ugc` lines, any status but void.
- **From the deal**, otherwise: paid, the fee for each deliverable posted in the window plus
  its product value; ambassador, `monthlyFee` plus `productAllowance` for each month of the
  term inside the window; gifting, the `value` on delivered `fulfillment` findings; affiliate,
  product value only.

Commission is never in the cost. It shows beside it as "plus {commission} commission". The fee
calculator is never a cost: a creator with neither ledger lines nor an agreed fee has no cost,
and cost per engagement is not available.

## The evidence on each creator

There are no segments. The plugin directory refuses a plugin that scores, ranks, or flags a named
person for a decision about them, so the review gives no creator a label (no star, slipping, or
retire), no strong or weak call, and no rank against the roster. Each creator's card shows the
facts above against the program's own terms, the posts that hit a red line, and what is missing:

- **Against the terms.** Quota: "Posted 5 of 6 owed since August; the September Reel is missing."
  Disclosure: "2 program posts with no disclosure", with the posts. The term's renewal date.
- **The numbers**, each with its source and none compared with other creators: program posts'
  engagement against the creator's own posts, cost per engagement with its basis, affiliate
  revenue against cost, comment sentiment, and days to reply against the program's reply window.
- **Red line posts**, each with its link: the brand red lines and safety posts listed under
  **Red line posts** above.
- **What is missing**: each number Atlas could not work out, with why ("too early to judge: 12
  days since the deal was agreed").

Cards sit in the order the user chose (name, follower count, date agreed, or renewal date, the
default), said on the page. **Changed since the last review.** When an earlier `roster-health`
exists, show what moved in the facts ("posted 2 more; replied in 3 days, was 9").

## Your call

The agent never decides anything about a creator and never recommends a decision. Each creator
with something the user may want to act on comes back as a K2 question that states the facts and
lists the moves, none marked Recommended:

- A missed deliverable, a red line post, a dormant account (no program post and no reply in
  `dormantDays` days), or a renewal coming due: "@marco has posted 1 of 4 owed since July, and
  his last reply was 40 days ago. What would you like to do?" Options: "Send a check-in note",
  "Pause him", "Drop him from {program}", "Decide later", in that fixed order for every creator.
- A renewal: "Renew @marco's term, which ends Oct 31? He posted 12 of 12 owed, none late." Options:
  "Renew on the same terms", "Renew with a raise", "Renew lower", "Let it end", "Decide later", in
  that fixed order.
- A deal type change the user raises (affiliate or gifting to paid or hybrid).

The **Roster review** section writes the answer (**Influencer program**, **3**): a pause or a drop is a
new `roster` finding at Paused or Dropped, copied from the newest row with `yourCall` cleared. The
packet carries the rows ready to write (`rosterChange`, one per stage the user may pick). "Keep"
writes nothing on the roster. "Decide later" follows **Influencer program**, **3**, Decide later:
the section writes the creator's newest `roster` row again with `yourCall` set to the question and
`yourCallDeferredAt`, so the question stays on the status screen and the page without leading the
next step for 7 days.

**What each move costs.** Every your-call item ends with its cost line (**Page standard**,
`recommendations.md`). A check-in, a re-engagement note, a pause, and a drop are "No spend". A
rebook, a renewal as is, a raise, or a promotion gives the cost per month or per post from the
creator's agreed terms or the ledger's last period, as an estimate with its basis; on this page
amounts live in the team data, so the line reads "Cost: in the team view" and the amount with its
arithmetic sits there. The agent never prices a new term, so a raise or a change of deal type with
no fee on record reads "Cannot be priced: next term's fee is not set, and the person who approves
the renewal has it".

## Renewals

Ambassadors whose `termEnd` is within `terms.ambassador.renewalNoticeDays` of today, or already
past with no newer agreed `terms`, and who are not at Dropped. Paid, gifting and affiliate deals
have no term to renew; the user may rebook any of them.

`renewalDueAt` is `termEnd` minus `renewalNoticeDays`.

The agent never prices a renewal and never picks one. The user's K2 answer (`raise`, `same`,
`lower`, or `end`) goes to `atlas-creator-negotiation` (`mode: renewal`), which prices next term
on the fee calculator and the program's terms and drafts the renewal.

**The `renewals` block.** A fenced JSON block in the output, one entry per renewal, filled in
with the user's decision before it goes to negotiation:

```json
{"program": "{slug}", "reviewedAt": "2026-10-07T15:02:11Z",
 "creators": [
  {"handle": "marco.makes", "network": "instagram", "entityId": "…", "type": "ambassador",
   "decision": "raise", "decidedBy": "Program manager", "yourCall": null,
   "facts": ["Posted 12 of 12 owed, none late", "Program posts at 1.6 times his own"],
   "termStart": "2026-05-01", "termEnd": "2026-10-31", "renewalDueAt": "2026-10-01",
   "currentTerms": {"version": 2, "monthly": "2 Reels + 4 Stories", "monthlyFee": 800,
                    "termMonths": 6, "productAllowance": 200, "currency": "USD"},
   "signals": {"quotaMet": 1.0, "trend": 1.6, "costPerEngagement": 0.09,
               "costBasis": "ledger", "revenue": null}}
 ]}
```

`decision` is `null` until the user answers K2; negotiation is launched only with entries that
hold one. Negotiation reads the newest `roster-health` finding for each renewal, so the hand-off
works best after K1 saved the review. With "Page only", the main thread passes this block to
negotiation instead.

## Drafts

Every note to a creator is a `draft` finding (**Influencer program**, **5**): shown ready to copy in chat,
named on the page without its text, created in the mailbox only after K4, never sent by the agent. A draft's
identity is the creator, the template, and the channel.

Voice and channel follow **Creator outreach** exactly: **Channels** (routes, word limits, a DM has no
subject and no link), **Voice**, and the manager rule. The channel is the creator's last reply
channel, else the first channel in `outreach.channels` with a route.

**Drafts follow the user's decision.** The `propose` pass drafts nothing. The `record` pass
drafts the note each K2 answer calls for: a thank-you and rebook invite for "Renew" or "Rebook",
a check-in for "Send a check-in note", a re-engagement note for a creator with no reply in
`dormantDays` days the user chose to write to. No decision, no draft.

**Never in a draft**: a score, a rank, a label, a trend figure, cost per engagement, revenue
against cost, another creator's name or numbers, the budget, the maximum, a team note, a safety
flag, or the approver's name. A draft names what the creator made and what comes next.

Every draft names one real post from Atlas: the program post with the most engagement in the
window for a thank-you, the newest program post for a check-in. No post qualifies: the bracketed blank
`[a recent post of theirs]`, listed under `blanks`. A draft with a blank is never sent.

**The specific note.** A check-in names the gap in the creator's terms, from the records: a
deliverable still to come ("the October Reel"), a post that needs a fix ("the disclosure on
your September Reel"), or what worked ("your Reels that open on the pan did best for us; more
like that would be great"). Never a number, never a label on the creator.

### Templates

Template names are what `detail.template` holds.

**`roster-thanks-rebook`** (after "Renew" or "Rebook"):

```
Subject: Thank you from {Brand}

Hi {first name},

{post line} {thanks line}

We'd love to keep working together. {rebook line}

{sender}
```

- The post line names the post as in **Creator outreach**, **Write the post line**.
- The thanks line is one sentence on what the post did for the brand in words, never a number:
  "It's one of the posts our team keeps sharing."
- The rebook line, by type: paid and gifting, "Would you be up for another round in
  {next month}?"; ambassador mid-term, "We'd like to talk about doing more together for the
  rest of your term."; affiliate, "Your code has been doing well, and we'd like to talk about
  a bigger partnership." No fee, no number, no terms.

**`roster-check-in`** (after "Send a check-in note"):

```
Subject: Checking in on {program}

Hi {first name},

{post line} {specific note}

Anything we can do to help, from product to timing? Just reply here.

{sender}
```

**`roster-reengage`** (after a check-in note to a creator with no reply in `dormantDays` days):

```
Subject: We miss you on {program}

Hi {first name},

It's been a while since we last heard from you, and we'd love to catch up. {open item line}

Is now still a good time for you? If things have changed, that's fine too, just let us know.

{sender}
```

The open item line names what is still owed, from the records ("The {month} posts are still
open on our side."), or is left out when nothing is owed.

**DMs**, per template: thanks-rebook "Hi {first name}! {post line in words}. Thank you. Up for
another round with {Brand}?"; check-in "Hi {first name}, checking in on {program}: {specific
note, in a few words}. Anything you need from us?"; re-engage "Hi {first name}, it's been a
while! Still keen on {program}? No worries either way."

## Lookalike seeds

Creators the user picks become seeds for the program's discovery campaign (`discoveryCampaign`
in the program object), in the form creator discovery picks its lookalike seeds (**Creator
discovery**, **Lookalike seeds**): up to five. K5 offers the creators who can be one, in the
page's order, and the user picks; the agent never picks or ranks them.

A creator can be a seed when they have two or more program posts, no red line post, and Atlas
holds their account. Their `roster-health` finding carries `seedEligible: true` and `creator`
(the handle), the same shape the weekly report's growth findings use; a seed the user picked
also carries `seedPicked: true`.

**The `lookalike-seeds` block**:

```json
{"program": "{slug}", "campaign": "{discoveryCampaign}",
 "seeds": [
  {"handle": "marco.makes", "network": "instagram", "entityId": "…", "followers": 48000,
   "band": {"min": 24000, "max": 96000},
   "bestPost": {"url": "…", "captionExcerpt": "first 160 characters"},
   "vocabulary": ["cast iron", "weeknight dinners"],
   "facts": "Program posts at 1.6 times his own; posted 12 of 12"}
 ]}
```

`band` is half to double the seed's followers. `vocabulary` is three to six words or short
phrases that recur in the seed's bio and captions. The agent offers the seeds (K5); it never
runs discovery. With no `discoveryCampaign` saved, the block still returns, and the offer is to
start a discovery shortlist for the program (**Creator discovery**, Setup).

## The decision packet

`propose` ends with a fenced JSON block labelled `roster-packet`. `record` needs nothing else.

```json
{"program": "{slug}", "proposedAt": "2026-10-07T15:02:11Z",
 "runKey": "program-{profile}-{slug}-2026-10-07", "pageUrl": "…",
 "window": {"from": "2026-07-10", "to": "2026-10-07"},
 "creators": [
  {"handle": "marco.makes", "network": "instagram", "entityId": "…", "type": "ambassador",
   "facts": ["…", "…"], "yourCall": null,
   "basedOn": {"roster": "<recordedAt>", "deliverable": "<newest recordedAt or null>",
               "reply": "<newest receivedAt or null>"},
   "health": {"…": "the full roster-health detail this review would write"},
   "drafts": [],
   "rosterChange": null}
 ]}
```

A your-call item carries `yourCall` `{question, options: [{label, stage}]}`, with no recommended
option, and `rosterChange` holds the full `roster` row for each option that changes the stage
(`{paused: row, dropped: row}`), for the main thread to write the one the user picks after K2.
`drafts` stays empty until `record` drafts what the user's decisions call for.

## The questions (main thread)

After `propose`, the main thread asks. Up to four fit in one `AskUserQuestion` call; ask K1 and
the K2 items first, then K3 to K5.

| # | Header | Question | Options |
| - | ------ | -------- | ------- |
| K1 | Review | "Save the roster review for {program}? {n} creators reviewed, {r} renewals due, {k} with something to decide. The facts go on the creators' rows." | Save the review (Recommended); Change something (type it); Page only |
| K2 | Your call | One per item, worded as in **Your call** | The moves in the fixed order **Your call** sets, none Recommended, then Decide later |
| K3 | Renewals | "Work out the renewals you decided for {creators}? (each as you answered: @a raise, @b same terms, @c let it end)" | Start the renewals (Recommended); Not now |
| K4 | Mailbox | "Create the {n} notes your decisions call for in your {mailbox}? Nothing is sent." Only when `outreach.mail` names a live mailbox that can draft | Create the drafts (Recommended); I'll copy them myself |
| K5 | Lookalikes | "Seed {campaign} discovery with any of these creators? {creators who can be a seed}" (multiSelect) | One option per creator who can be a seed, in the page's order; Not now |

- K1 approves the `roster-health` findings, the `draft` findings, and the `page` finding.
  "Change something" relaunches `propose` with the change as an override (a creator to leave
  out, a different order). "Page only" writes nothing.
- K2 answers are written by the **Roster review** section from `rosterChange` (or, for
  "Decide later", the newest row with `yourCall` and `yourCallDeferredAt`), one `roster`
  finding each, in the same confirmation. The agent never writes a `roster` finding.
- K3 "Start the renewals" launches `atlas-creator-negotiation` with `mode: renewal`, `pass:
  propose`, and the `renewals` block, after the `record` pass when K1 saved.
- K4 creates mailbox drafts in the `record` pass, for exactly the notes the K2 answers call for.
- K5 launches `atlas-creator-discovery` for the campaign with the `lookalike-seeds` block of the
  creators the user picked and `recipient` `growth`. With no campaign saved, it offers **Creator discovery** Setup instead.

### Running the review (main thread)

Moved here from the **Roster review** section of SKILL.md, which points at it.

1. Read the program's setup records and working state as the **Program manager** does. The
   review needs the program, terms, and outreach records (`-program`, `-terms`, `-outreach`);
   missing or unparseable: run **Program setup** first. A program with no creator at Agreed or
   later: say so in one line and offer the next step from the dispatch instead.
2. Launch `atlas-roster-manager` with: tool prefix, `profile_id`, `profile_slug`, brand handles
   and networks, the program slug, `mode: review`, `pass: propose`, `connections`, and
   `recipient` (`team` by default; `growth` when the ask is about where to spend). Pass
   `creators` or `types` when the user named them. No confirmation is needed: `propose` writes
   nothing.
3. Relay the page link, the counts reviewed, and one line of facts per creator. Then ask K1
   and K2, at most four questions per call (**Guardrails**, Pickers). K2 is asked exactly as the
   agent worded it, the moves in their fixed order with none marked Recommended. Example:
   "@marco has posted 1 of 4 owed since July, and his last reply was 40 days ago. What would you
   like to do?" Options: "Send a check-in note", "Pause him", "Drop him from {program}", "Decide
   later". More than three K2 items: ask the K2 items in
   their own calls of up to four, then K1.
4. "Change something" relaunches `pass: propose` with the change as an override. Otherwise,
   in a second `AskUserQuestion` call, skipping any with nothing to ask, K3 to K5:
   - K3 only when the `renewals` block has entries.
   - K4 only when K1 saved, there are email drafts, and the program's mail setting names a live
     mailbox that can draft.
   - K5 only when the `lookalike-seeds` block has creators who can be a seed. With no discovery
     campaign saved for the program, K5 asks instead: "Start a discovery shortlist for
     {program}, seeded with the creators you pick?" Options: "Set up discovery (Recommended)",
     "Not now".
5. On K1 "Save the review", launch the agent again with `pass: record`, the `roster-packet`, and
   the K1, K2, and K4 answers. K1 is the write confirmation; K4 is the mailbox confirmation.
6. For each K2 answer of pause or drop, write the matching `rosterChange` row from the packet with
   `append_insights` as a new `roster` finding (stage Paused or Dropped, `yourCall` cleared,
   `detail.by` "Program manager"). The K2 answer is that write's confirmation. "Keep" writes
   nothing. "Decide later" writes the creator's newest `roster` row again with `yourCall` set to
   the question and `yourCallDeferredAt` (**Influencer program**, Decide later).
7. On K3 "Start the renewals", launch `atlas-creator-negotiation` with `mode: renewal`, `pass:
   propose`, the renewal creators, and the `renewals` block, after step 5 has written the review
   (or straight away when K1 was "Page only"). Then follow **Creator negotiation**.
8. On K5, run **Creator discovery** Run for the campaign with `recipient` `growth` and the
   `lookalike-seeds` block of the creators the user picked; with no campaign, run
   its Setup for the program's discovery campaign first and save the slug to the program per
   the Phase 5 supersede rule.
9. Sending follows **Influencer program**, Drafts: only when the user asks in this session,
   after the picker that names every recipient. "Sent them" marks drafts sent with one picker.

If `AskUserQuestion` is unavailable, say in one line that the review needs a person to approve
it, and stop.

## Records written

All on the program's working state (**Influencer program**, **Working state**): `append_insights`, role
`account_review`, runKey `program-{profile}-{slug}-{YYYY-MM-DD}`, `schema` the network,
`entityKind` `account`, `entityId` the network's own account id. Each finding carries
`detail.recordType`, `detail.program`, `detail.recordedAt` (the shell clock, the same on every
finding of one write), `detail.by` `atlas-roster-manager`, and `detail.recipient`. Batches of up
to 25 findings per call.

| Record | Kind | idempotencyKey |
| ------ | ---- | -------------- |
| `roster-health` | `action_item` `low` | `rm-health-{slug}-{net}-{handle}-{YYYY-MM-DD}` |
| `draft`, unsent | `action_item` `low` | `rm-draft-{slug}-{net}-{handle}-{template}-{channel}-{recordedAt}` |
| `page` | `went_well` | `rm-page-{slug}-roster` |

`{net}` is `ig` or `tt`.

**`roster-health` detail.** **Influencer program**'s fields (`handle`, `seedEligible`, `quotaMet`,
`trend`, `costPerEngagement`, `revenue`, `renewalDueAt`), plus the fields this reference adds:
`network`, `type`, `window` `{from, to}`, `signals` (each of quota, trend, cost, revenue,
sentiment, responsiveness as `{value, source}`), `costBasis` (`ledger` or `deal`), `cost`,
`currency`, `facts` (two lines), `evidence` (lines with links), `redLinePosts` (each with the post
or record), `renewal` `{termEnd, decision, currentVersion}` when one is due, `decision` (the
user's K2 answer, with `decidedBy` and `decidedAt`, when there is one), `yourCall` (the open
question, when there is one), `creator` (the handle, when `seedEligible`), `seedPicked`, and
`drafts` (the template names written). Nothing in it labels or ranks the creator; an older
record's `segment`, `previousSegment`, and `recommendation` are never shown. `quotaMet` is the posted share (0 to 1) or null; `trend` is the
ratio or null.

**`draft` detail** follows **Influencer program** and **Creator outreach**: `handle`, `channel`, `template`,
`subject`, `body`, `to`, `postUrl`, `blanks`, and `mailDraftId` after K4.

**The `page` finding.** The first `record` write with K1 adds it when no `page` finding with key
`roster` exists: `key` `roster`, `url`, `title`, anchored to the brand's own account on its
first linked network.

**Freshness in `record`.** Before writing, read the newest `roster`, `deliverable`, and `reply`
for each creator. When any is newer than the packet's `basedOn`, write nothing for that creator
and report "changed since the review; run it again".

**Mailbox drafts.** After K4, create one draft per approved creator in the connected mailbox,
addressed to the roster contact (the manager when there is one). Write the draft id to
`mailDraftId` on the same `draft` finding. A failed draft stays copy-ready and is reported.
Never send.

The agent never writes `roster`, `terms`, `deliverable`, `fulfillment`, `affiliate`, `ledger`,
`asset`, `rights`, `snapshot`, or a calibration.

## The page

One page per program, the roster health page, republished to the same link (its `page` finding,
key `roster`; read that artifact with the Artifact tool first). Title "{Brand} {Program}: Roster
Health". The page is the Dashboard template, filled from data and rendered with the fill script,
per **Influencer program**, **7**, **Pages on the Dashboard template**; the agent writes no HTML.
Put a saved `theme:brand-{profileId}` or `theme:brand` as **Theme** **Reading** picks in the data's `theme`, and embed each creator's picture per
**Creator card**, **Images**.

### Who sees what

The page is for the brand's team, never for creators. Costs in money, revenue, commission and
the budget live in page data under `team`, readable by Editors only, and show through
`live.team`. The fields everyone sees give each cost and revenue signal as "in the team view",
never as an amount and never as a call.

| Document | What it holds |
| -------- | ------------- |
| `team/spend` | `cost` (roster cost in the window), `budget` (the user's budget, when one is set), `basis` ("from the ledger" or "from agreed deals"). `types`, one row per program type: `type`, `cost`, `creators` |
| `team/roster/creators/{net}-{handle}` | One document per reviewed creator: `creator`, `cost`, `basis`, `commission`, `revenue` (revenue against cost), `costPerEngagement` |

`live.team` reads them: one tile, "Roster cost in the window" (`team/spend`, `cost`, comparison
"against your budget", `vsField` `budget`; with no budget, comparison "what the roster cost in
the review window" and no `vsField`), and two tables: "Cost by type" (`team/spend`, `types`:
Type, Cost, Creators) and "Cost and revenue by creator" (the collection `team/roster/creators`:
Creator, Cost, Basis, Commission, Revenue against cost, Cost per engagement). The second table
carries `rows`, one per reviewed creator in the cards' order with `{net}-{handle}` as its `id`,
and Creator is its one `shared` column: everyone sees who is on the table in the page's order,
and only Editors see the figures beside each name. Past 200 creators, keep the first 200 and
count the rest in one `evidence` line.

**Done marks.** `live.done` names `decisions` and `actions`, each only when one of its items
carries an id (**Influencer program**, **7**). Each decision
carries the `id` `call-{net}-{handle}`, or `renew-{net}-{handle}` for a renewal question, and each renewal action `renewal-{net}-{handle}`, a dot
in the handle written as `_`. Recording the decisions, the lookalike seeds and an item that
counts the rest carry none: they are on most runs, so a mark would outlast what it was for. A mark is the viewer's own note and never an answer:
only a K2 answer in the session decides anything.

Each run sets every reviewed creator's document again and deletes the document of a
creator no longer reviewed. On first publish say once: "Share this page with your team as Editor
to see costs. Never share it with creators."

### The page data

- `title`: "Where does each {program} creator stand against their terms?".
  `answer`: what is due and what the user is asked to decide, in one sentence ("8 creators
  reviewed; 2 renewals due by Dec 1 and 3 creators with missed posts, for your decision"),
  against the last review when one exists. `takeaway`: the review window.
- `scope`: the reader, the brand, the review window as `range`, the brand's handles and every
  reviewed creator's account, and the program posts per platform. The page has no post cards, so
  it carries no question code unless the launch block gives one.
- `figures`: creators reviewed, renewals due, and deliverables missed, each against the last
  review ("was 1 in the Oct 30 review") or, with no earlier review, against what was owed.
- `sections.kpis`: the roster's median share of quota posted, creators with a red line post,
  creators whose facts moved since the last review, and creators not reviewed, each against the
  creators reviewed. No count of creators by any label.
- `insights`: up to three, about the program and its content, never about who is better: what the
  program posts with the most engagement have in common, where the quota is falling short (as
  counts of deliverables), what the renewals rest on. The first may chart quota delivered: one bar
  per creator with owed deliverables, in the page's order, up to six, segments Posted, Late and
  Missing, as counts. The other creators' quota is in their cards.
- `decisions`: the K2 items (**Your call**), each the question in one line with its facts, the
  team role as `approver`, the moves with none recommended, what the section writes in `then`,
  and the cost kind `team` when a move changes what the brand pays. Past six, the sixth counts the
  rest, and all of them go back in the packet.
- `actions`: record the decisions (`job` `roster-manager`); each renewal due, for the user's
  decision ("Decide on @a's renewal: term ends Dec 15", `job` `creator-negotiation`, `due` the
  renewal date); and the lookalike seeds the user may pick (`job` `creator-discovery`). Past
  twelve, the twelfth counts the rest.
- `sections.steps`: renewals by `renewalDueAt` then term end, soonest first, and the next roster
  review. Under the last step: "Negotiation prices next term once you decide."
- `sections.creators`: every reviewed creator, in the order the user chose (renewal date by
  default), said in the page's method notes.
  - `group`: the deal type. No label on the creator.
  - `summary`: the two main facts in plain words ("Posted 5 of 6 owed since August; the
    September Reel is missing"), then what moved since the last review.
  - `decision`: the user's recorded K2 answer, with who and when; none until they answer.
  - `stats`: one per signal with its number where it is not money ("Quota" "3 of 4 posted, 1
    late"; "Trend" "1.4x own posts"; "Cost per engagement" "in the team view"), each with its
    source. Gifting with no owed posts: "Quota" "expected, not owed".
  - `details`: the evidence lines, each red line post with its link, the last post and last reply
    dates, and the renewal date. Past twelve, the twelfth counts the rest.
- `evidence`: creators missing either cost per engagement or trend, in one line; and creators
  skipped for a draft, with the reason.
- `drafts`: one line per note the user's decisions call for, or per template when there are more
  than five ("Check-in notes to @a and @b"), waiting on K1, on K4 ("In your {mailbox}" once made),
  or on sending. Past five lines, the fifth counts the rest ("and 4 more drafts, in the chat
  summary").
- `gaps`: the signals missing for most of the roster, each with what would fill them.
- `method.notes`: how each signal is measured; "No creator is labelled, scored, or ranked: the
  page shows the facts against the program's terms, and the team decides"; "cost comes from the
  ledger or the agreed deal, never the fee calculator"; the order the cards are in.
- `footer`: `updated` from the shell clock, the freshness entries, the images-are-a-snapshot
  note when the page embeds pictures, and the source line with the team audience line
  (**Artifact standard**).

In `propose`, the page has no drafts and every decision is open. In `record`, the cards show the
decisions the user made.

## What the roster manager never does

- Move a creator's stage, write a `roster` finding, or drop, pause, or renew anyone on its own.
- Price a renewal or a rebook. Negotiation prices.
- Label, score, or rank a creator, recommend a decision about one, or call a number strong or weak.
- Put a score, a label, a cost, or another creator's numbers in a draft.
- Send a message, or create a mailbox draft without K4.
- Start discovery, or call `lookup_creators`, `lookup_posts`, `search_creator_marketplace`, or
  `start_business_discovery`.
- Change a setup record or any calibration. A pattern that keeps coming up ("every mid-tier
  ambassador misses month three") goes to the main thread as a suggested change to the terms.
- Touch a creator ad campaign's records.
