# Content sourcing reference

Used by the `atlas-content-sourcing` agent and the **Content sourcing** section of SKILL.md.
The job: get the rights to the creator content the brand wants, and commission the content it
is missing. Holds the modes, the questions the main thread asks, how terms are proposed, fees,
the drafts, recording replies, the records, the ledger hand-off, and the sourcing page.

Read **Influencer program** first: the state model, connected tools (**4**), drafts and sending (**5**),
and pages (**7**) apply as written. The library is this flow's input and reads its output:

| What | Defined in |
| ---- | ---------- |
| Worth requesting, expiring rights, the rights join, "from the deal" | **Content library**, **Rights**, **Expiring rights**, **Worth requesting** |
| Ad readiness score, hook patterns | **Ad reuse**, **Hook score**, **Hook patterns**, via the library's `asset` findings |
| Channels, voice, the manager rule, follow-up timing | **Creator outreach**, **Channels**, **Follow-up timing** |
| A creator's deal | **Influencer program**, **Who owns a deal** |
| Fees on the calculator | **Fee calculator**, **How a fee is calculated**, **Applying the rates** |

The main thread's part of this flow, moved from `SKILL.md` (only pointers changed). A bold section name
in it (**Readouts**, **Guardrails**, Phase 5) is found through `SKILL.md`'s **Sections** index.

## Contents

- [Content sourcing (rights to creator content, and new content from program creators)](#content-sourcing-rights-to-creator-content-and-new-content-from-program-creators)
- [Why content sourcing exists](#why-content-sourcing-exists)
- [Modes](#modes)
- [The questions (main thread)](#the-questions-main-thread)
- [Inputs, per post or creator](#inputs-per-post-or-creator)
- [Who gets a request](#who-gets-a-request)
- [Proposing rights terms](#proposing-rights-terms)
- [Fees](#fees)
- [Renewal](#renewal)
- [UGC: commissioning what the library is missing](#ugc-commissioning-what-the-library-is-missing)
- [Recording replies](#recording-replies)
- [Fees owed: the ledger hand-off](#fees-owed-the-ledger-hand-off)
- [Drafts](#drafts)
- [Your call](#your-call)
- [The decision packet](#the-decision-packet)
- [Records written](#records-written)
- [The sourcing page](#the-sourcing-page)
- [What content sourcing never does](#what-content-sourcing-never-does)

## Content sourcing (rights to creator content, and new content from program creators)

Trigger: "request rights", "get the rights to these posts", "can we run @handle's video as an
ad", "renew the rights", "which rights should we renew", "we need more videos of {product}",
"commission UGC", "@handle said yes to the usage", "record the rights reply"; also the **Content
library** hand-off, a reply classed rights in outreach triage, and the **Program manager**
dispatch's "Request rights". Requires a saved program (**Influencer program**, Program setup).
Interactive only: never schedule it; the library's scheduled refresh posts the expiring-rights
alert. Without `AskUserQuestion`, say in one line that rights requests need a person to approve
them, and stop.

Before step 1, read this file (**The questions (main thread)** and
**Running content sourcing (main thread)**) and follow it. Launch `atlas-content-sourcing` with
`mode` `rights`, `renewal`, `ugc`, or `replies` (`pass: propose`, then `pass: record` with the
`sourcing-packet`; inputs: tool prefix, `profile_id`, `profile_slug`, handles and networks,
program slug, `connections`, `recipient`, the posts, horizon, UGC focus, or replies). S0 picks
the horizon, S1 and S3 confirm the writes, S2 each your-call item, S4 the mailbox; ask them
exactly as worded there, at most four per call (**Guardrails**, Pickers). Fees owed go to
`atlas-program-ledger`. Sending follows **Influencer program**, Drafts.

## Why content sourcing exists

A strong creator post is worth little to an ad team until the brand may use it. Asking late,
asking for the wrong usage, or running a post after its rights end all cost money or trust.
Sourcing turns the library's lists into clear, fair requests, keeps every grant on record with
its proof, warns before rights run out, and asks program creators for the assets the library
is missing. People send. Sourcing drafts, records, and proposes.

## Modes

| Mode | What it does | Writes (with approval) |
| ---- | ------------ | ---------------------- |
| `rights` | Proposes terms and drafts a request for existing posts: the library's worth-requesting list, or links the user names | `rights` (wanted or requested), `draft`, the `page` finding |
| `renewal` | Grants and deal usage ending within 30, 60, or 90 days: renew or let lapse, with renewal drafts | `rights` (renewal requested), `draft`, the `page` finding |
| `ugc` | Finds gaps in the library, shows the evidence for each program creator per gap for the user to pick from, and drafts short asset requests | `rights` (`requestKind` `new-ugc`, requested), `draft`, the `page` finding |
| `replies` | Records a creator's answer to a rights, renewal, or asset request: granted, declined, or countered | `rights`, `reply` (when pasted straight in), `roster` (only `waitingOn` and `yourCall`), `draft`, the `page` finding |
| `sample` | The page from invented data (**Sample artifacts**, the agent brief) | Nothing |

Every mode runs in two passes. **`propose`** reads, works out terms, drafts, publishes the page
with every item marked "Proposed", writes nothing, and returns the `sourcing-packet`. The main
thread asks S1 to S4 and launches **`record`** with the packet and the answers; `record` writes
only what was approved. `sample` is one pass. `mode: record` is the older name for `replies`;
`pass: record` is unchanged.

Sourcing is interactive. Unattended runs are not part of it: the library's scheduled refresh
posts the expiring-rights alert. A launch marked unattended writes nothing, publishes nothing,
and returns "Content sourcing needs a person to approve each request."

## The questions (main thread)

The agent never shows a picker. The main thread asks these with `AskUserQuestion` and passes
the answers in.

| # | When | Question | Options |
| - | ---- | -------- | ------- |
| S0 | Before a `renewal` launch, unless the user named the window | header "Horizon": "Which rights should we look at for {program}?" | "Ending in the next 30 days (Recommended)", "Next 60 days", "Next 90 days" |
| S1 | After `propose` in `rights` or `renewal`; in `ugc`, after the per-gap S2 picks | header "Requests": "Save these {rights requests, renewals, or asset requests} for {program}? {n} drafts go on the creators' rows." Then one line per creator: "@a: 2 Reels, paid usage on Meta ads for 90 days, $300" or "@b: let lapse, pull from ads by Nov 3" | "Save the requests (Recommended)", "Change something", "Page only" |
| S2 | One per your-call item | Worded as in **Your call** | The recommended answer (Recommended), the alternatives, "Decide later"; who to ask for a gap lists the creators with none marked Recommended |
| S3 | After `propose` in `replies` | header "Record": "Record these {n} replies for {program}?", adding "and pass {k} fees owed to the ledger" when a grant carries a fee. Then one line per reply: "@a: granted paid usage on Meta ads for 90 days from Oct 7, $250, proof: email reply Oct 7" | "Record them (Recommended)", "Change something" |
| S4 | When drafts go by email, `connections.mail.canDraft` is true, and `outreach.mail` names that mailbox | header "Mailbox": "Create {n} drafts in your {Gmail or Outlook} for @a, @b and {n-2} more? Nothing is sent." | "Create the drafts (Recommended)", "I'll copy them myself" |

Rules:

- Up to four questions fit in one call. More: ask the S2 items first, then S1 or S3 and S4.
- "Change something" relaunches `propose` with the user's words as overrides. An override that
  lands on a your-call item is still asked as S2.
- S1 and S3 are the Atlas write confirmations, and they cover the sourcing page's `page`
  finding on its first publish. S4 is the mailbox confirmation. "Page only" writes nothing.
- Sending follows **Influencer program** **5**: only when the user asks in this session, after the picker
  that names every recipient. Marking sent uses the main thread's picker. A rights draft marked
  sent leaves its `rights` finding at requested; nothing more is written.

### Running content sourcing (main thread)

Moved here from the **Content sourcing** section of SKILL.md, which points at it.

Rights records live on a program. When the library ran for the whole brand and more than one
program is active, ask which program the requests belong to. If `AskUserQuestion` is
unavailable, say in one line that rights requests need a person to approve them, and stop.

1. Read the program's setup records as the **Program manager** does. Missing or unparseable:
   run **Program setup** first. Pick the mode: `rights` for posts the user or the library named,
   `renewal` for what is expiring, `ugc` for new content, `replies` for a creator's answer.
2. `renewal` only, unless the user named the window: ask S0. Ask too, in the same call, header
   "In ads": "Are any of these running in ads right now? Name them, or skip." Options: "None
   that I know of (Recommended)", "Yes (type the creators or links)".
3. Launch `atlas-content-sourcing` with: tool prefix, `profile_id`, `profile_slug`, brand
   handles and networks, the program slug, `mode`, `pass: propose`, the posts (the library's
   worth-requesting rows or the user's links), the horizon and posts in ads, the UGC focus, or
   each reply's text, sender, channel, date and source, plus `connections` and `recipient`
   (`team` by default; `performance` or `creative` for "what can we run"), ending with the
   decision-audit line. No confirmation is needed: `propose` writes nothing.
4. Relay the page link, the headline, one line per creator, what was left out as covered by a
   deal, and the drafts. Show the `visual-data` cards per **Visual output**. Then ask S1 to S4 in
   one `AskUserQuestion` call, skipping any with nothing to ask (S4 only when the program's mail
   setting names a live mailbox that can draft and some drafts go by email), at most four per
   call (**Guardrails**, Pickers).
5. "Change something" relaunches `pass: propose` with the change as an override. Otherwise
   launch again with `pass: record`, the `sourcing-packet`, and the answers.
6. Relay what was written. Say plainly for every grant given only by DM or comment: "Get this
   in writing before paid use." When the agent returns a `ledger-lines` block, pass it to
   `atlas-program-ledger` as its next step (**Fees owed: the ledger hand-off**). Sourcing never
   writes the ledger itself.
7. Sending follows **Influencer program**, Drafts. Grants recorded after this point show on the
   next content library run.

On the first publish, say once: "Share this page with your team as Editor to see the budget.
Never share it with creators."

## Inputs, per post or creator

Read with the agent's own calls, every pass:

- **Setup**: `program:{slug}-program`, `-terms`, `-catalog`, `-outreach`, `-routing`;
  `brand:summary`, `brand:business-context`, `competitor`, brand red lines (**Atlas tools**, Calibration kinds), `theme:brand-{profileId}` or `theme:brand` as **Theme** **Reading** picks,
  `fees:rate-card` (only for a USD reference on the team data), and `creator:*` notes. Drop every other flow's keys.
- **Working state** on the prefix `program-{profile}-{slug}`, newest per identity: `roster`,
  `terms`, `deliverable`, `asset`, `rights`, `draft`, `reply`, and the `page` findings with keys
  `sourcing` and `library`.
- **The library's catalog**: the `asset` findings (on the program prefix, and on
  `content-library-{profile}` for posts the brand-wide library cataloged). They give each post's
  format, products, themes, hook pattern, ad readiness and its basis, people on screen, reuse
  needs, and safety. Sourcing never re-scores a post.
- **Posts the user names**: `search_posts` on the link (the `url` field), projecting the author,
  `postedAt`, `mediaKind`, `instagram.mediaProductType`, and the metrics. A post Atlas does not
  hold is listed under "Needs the main thread" ("Atlas doesn't hold this post: run the content
  library or a post analysis on it first"). Sourcing never fetches a post.
- **Creators**: `search_creators` once per creator for the account id, followers, profile
  picture, and a business email (`instagram.email`).

## Who gets a request

A post or creator is skipped, and listed with the reason, when:

- the author is the brand, or a saved `competitor`;
- a `creator:*` calibration has stance `reject`;
- the asset's safety is `block`, or a brand red line names the creator;
- a `rights` finding for the same post and usage is requested and under 14 days old (show it
  again, never draft a second request), or was declined in the last 90 days. From 14 days with
  no answer, the new draft is a follow-up: the same template and terms, opening "Following up
  on my note from {date}";
- the roster row has `yourCall` open;
- there is no channel with a route (**Drafts**, Channels).

**Creators off the roster.** The library catalogs posts that tag or mention the brand from
creators who are not on any roster. A rights request to them is the one message any program flow
drafts to a creator off the roster (**Influencer program**, **State model**, Creators off the roster):
never an asset request, an offer, or a program invitation. Their findings are anchored to their
own account like any other, and they are never added to the roster.

## Proposing rights terms

Per post, four things: usage, channels, duration, and fee. Each comes from the records first;
anything the records do not hold is a proposal the user approves in S1, or a blank.

**1. What the deal already grants.** Work out the deal's usage per post with the library's
rule (**Content library**, **Rights**, "From the deal"): the creator's newest agreed `terms`,
else the program's terms for their type, applied only to posts matched to their deliverables.
Gifting deals grant no usage. Never request what the deal already grants:

- A usage the deal covers, on its channels, inside its window, is left out of the request and
  shown as "from the deal, until {date}".
- When the deal's window ends sooner than the proposed duration, the request is for the extra
  time only, starting the day after the deal's end. Say so in the draft.
- A deal that covers the usage on fewer channels asks only for the missing channels.
- A roster creator's post the tracker has not matched ("May be covered by the deal") is your
  call (**Your call**), never assumed either way.

**2. Usage.** One of organic repost (the brand's own feeds), paid usage (the brand runs it as
an ad from the brand's accounts), or whitelisting (the brand runs ads from the creator's
handle: Meta partnership ads, TikTok Spark Ads). Propose by what the asset is for:

| The asset | Propose |
| --------- | ------- |
| Ad readiness 60 or more, from the library's worth-requesting list | Paid usage. Add whitelisting when the program's terms use it (`whitelisting` true) or the user asked for partnership ads |
| Ad readiness under 60, or an image or carousel | Organic repost |
| Organic repost already granted, ad readiness 60 or more | Paid usage, as an upgrade |
| The user named the usage | What the user named |

**3. Channels.** From the program's `usageChannels` for organic repost. For paid usage and
whitelisting, the ad channels on the brand's networks ("Meta ads", "TikTok ads"); the user's
words win. Never a channel the user or the records did not name beyond those two defaults.

**4. Duration.** The program's `usageDays` (or `whitelistingDays` for whitelisting) when set;
otherwise 90 days, shown as a proposal in S1. Counted from the date the creator grants it.
"In perpetuity" is only ever the user's own word.

**One request per creator.** Several posts by the same creator go in one draft, with the posts
listed. Different usages for the same posts go in the same draft.

## Fees

A rights or asset fee comes from one of these, in order, and nowhere else:

1. **The program's usage fees**, when `program:{slug}-terms` carries the optional `rights`
   block (`{organicRepost30, paidUsage30, whitelisting30}`, the brand's own fee per post per 30
   days, typed in P5). Fee = the usage's rate × (duration ÷ 30), per post, rounded to the
   nearest 10 in the budget's currency, labelled "your usage fees". A usage the block leaves
   out has no fee from it.
2. **The user's number**, typed at launch or in "Change something". Labelled "your number".
3. **Nothing**: for paid usage, whitelisting, and asset requests, a bracketed blank `[fee]` in
   the draft, and the fee becomes an S2 your call.

Rules:

- Without the `rights` block every rights or UGC fee is the user's number (**Influencer program**, **State
  model**). Never estimate a usage fee any other way: never from the fee calculator's CPM, a
  benchmark, a follower count, or memory.
- The fee calculator prices posts, not usage. Its figure for a post may show only as a reference
  on the page's team data, in USD, never in a draft.
- Organic repost asks for no fee by default ("credit and a tag"), unless the user sets one.
- An asset request (UGC) has no calculator fee: it is not a post on the creator's handle
  (**Fee calculator**, work the calculator does not price). Its fee is the user's number, product from
  the catalog, or both; the `rights` block prices only the usage it grants. Never a number the user did not give.
- No fee, budget, or maximum of another creator ever appears in a draft (**Influencer program** **5**).

## Renewal

**Who is up.** From the library's join (**Content library**, **Expiring rights**): every grant
and every deal usage whose end date falls within the S0 horizon, plus those that ended in the
last 30 days. Per item: the asset, the creator, the usage and channels, the end date, days left,
the ad readiness score and its basis, and whether it is cleared for ads.

**The call**, per item:

| When | Recommend |
| ---- | --------- |
| Paid usage or whitelisting, and ad readiness 60 or more, or in the library's top quarter | Renew, same usage and channels, same duration |
| The user said the post is running in ads | Renew, and flag "running in ads: renew before {end date}" |
| Organic repost only, ad readiness under 60 | Let lapse |
| Everything else | Let lapse |

Atlas does not hold which ads use which post. "Running in ads" is only what the user said, or a
whitelisting grant or deal; otherwise it is listed as a gap.

**Let lapse** writes nothing. The page and the summary show "Pull from ads by {end date}" for
paid usage and whitelisting, and "Remove from {channels} by {end date}" for organic repost when
the grant asked for removal at expiry.

**Renew** drafts the renewal (template `rights-renewal`) and, on S1, writes a `rights` finding
with `requestKind` `renewal`, status `renewal requested`, `renews` (the grant's identity, or
`deal` with the `terms` version), and the proposed new end date. Deal usage stays "from the
deal" and is never written as a grant (**Influencer program**, **Deal usage**); an agreed renewal of it
is, and the library then shows the grant.

A renewal fee follows **Fees**. A creator whose deal included the usage at no extra fee is
still asked for a fee only when the user sets one.

## UGC: commissioning what the library is missing

**1. Find the gaps.** From the library's `asset` findings in scope, count cleared assets
(current paid usage, whitelisting, or organic repost, from a grant or the deal) in each cell:

| Dimension | Values |
| --------- | ------ |
| Product | Every product in `program:{slug}-catalog`, in catalog order |
| Format | Reel or TikTok video, image or carousel |
| Theme | The library's theme list |
| Hook pattern | The patterns with the best median ad readiness in the library |
| Persona | The audiences `brand:summary` names. Checked only when the library or the creators' Atlas data tags an audience; otherwise "not checked" |

A gap is a product with fewer than two cleared videos, or a product and theme or hook pattern
the brand's own best posts use with none cleared. Rank gaps by catalog order, then by how much
better that pattern does in the library. At most five gaps per run; the user's focus wins.

**2. Show the creators for each gap.** Program creators only: roster stage Agreed or later, not
Dropped, Declined, or Paused, not a `creator:*` reject. Per gap, list each of them by handle A to
Z with the evidence, and no ranking, score, or pick:

1. **A post in the gap**: `search_posts` filtered to the creator, `queryText` the product and
   theme, last 180 days. A post in the gap's format and theme is cited with its link; with none,
   say "no post in this format and theme in 180 days".
2. **Delivery**: from `deliverable` findings in the last 90 days, the counts posted on time,
   posted late, and missing.
3. **In the library**: how many of their assets are cleared, and for what usage.

The user picks who gets an asset request: one S2 your-call item per gap, "Who should we ask for
{gap}?", multiSelect, one option per creator (the first four by handle A to Z; the page lists
every eligible creator with the evidence, and the user can type any other handle in the free
text) with the evidence in its description, and no option marked Recommended. The question says
at most two per gap; when the user picks more, ask once which two, and record nothing for that
gap until they answer. `propose` drafts a request only for the creators the user picked in S2
(the per-gap S2 comes before S1 in `ugc`), so S1 lists and saves only those; `record` writes
them, at most two per gap and one asset request per creator per run. An ambassador whose monthly
deliverables could include the asset gets the "Ambassador UGC" your call: ask inside the deal,
or as a paid extra.

**3. Write the asset request.** Per creator, in `assetSpec`:

| Field | Holds |
| ----- | ----- |
| `what` | One line: "One 20 to 30 second vertical video unboxing the trail shoe" |
| `shotList` | Three to five shots, the hook first: "Open on the box in hand, say the problem it solves in the first 3 seconds" |
| `specs` | Aspect ratio (9:16 by default for video), length, raw files plus the edit, no licensed music (original audio or none), no text burned in unless asked, captions as a separate file when they have them |
| `due` | The user's date, else 14 days from the send, proposed in S1 |
| `comp` | The fee (**Fees**) and, or, the product from the catalog |
| `usage` | Usage, channels, and duration per **Proposing rights terms**, for the delivered assets |
| `gap` | The gap it fills |
| `hookPattern` | The pattern to use, from the library's best-performing posts |

Shot lists and hooks draw on the library's best posts in the gap (their hook patterns and
openings), never on a competitor's post. Never ask for a claim the brand has not made
(`brand:summary`), a before-and-after a brand red line rules out, or a minor on screen.

## Recording replies

**Where replies come from.** Pasted by the user, or handed over by outreach triage (a `reply`
finding classed `rights`). Triage keeps only a one-line summary, so the launch carries the reply
text when the main thread has it. Otherwise, with `outreach.watchReplies` on and
`connections.mail.canReadThreads` true, read only that creator's thread since the request's
`sentAt`. Without either, list the creator under "Needs the main thread": "Paste @a's reply to
record it."

**Match** each reply to the open `rights` findings for that creator (requested, renewal
requested, countered). A reply that does not say which posts it covers applies to every post
in the request it answers; say so in the proposal.

**Class**, the first that applies:

| Outcome | What the reply says | Proposed record |
| ------- | ------------------- | --------------- |
| Granted | Yes to the usage, channels, and duration asked, or a clear subset | `rights` status `granted` per post and usage, with `startsAt`, `expiresAt`, `usage`, `channels`, `fee`, and `proof`. A subset grants only what was said yes to |
| Agreed (UGC) | Will make the asset on the terms asked | `rights` status `granted`, `requestKind` `new-ugc`, `assetSpec` with the agreed due date |
| Countered | Asks a different fee, shorter time, fewer channels, or no paid use | `rights` status `countered`, their ask in `counter`. A fee counter, or any ask outside what was requested, is an S2 your call; never decided by the agent |
| Declined | No | `rights` status `declined` |
| Question | Asks something before deciding | No `rights` change; a draft answer only when the records hold the answer, else your call |

**Proof.** Every grant carries `proof`: where and when the creator said yes, in one line
("email reply 2026-10-07", "Instagram DM 2026-10-06", "comment on the post 2026-10-05"), and
`inWriting` (true for email or an Aspire message, false for a DM or a comment).

- A grant given only by DM or comment is recorded with that proof line, `inWriting` false, and
  the advice "Get this in writing before paid use" on the page and in the summary. Propose the
  `rights-in-writing` draft by email when an email route exists.
- **Never invent a grant.** No proof, no grant. A vague "sure, go for it" with no usage named
  grants only what the request asked for, and the summary says so. A reply that is unclear is a
  question, not a grant.
- Dates: `startsAt` is the date of the yes, unless the creator named another. `expiresAt` is
  `startsAt` plus the duration asked, or what the creator stated. Never longer than they said.

**Roster.** For a roster creator, the `record` pass writes the `roster` row only to set `waitingOn` (brand
while a sourcing draft is unsent; `none` when nothing more is owed on the rights) and `yourCall`
(on "Decide later", with the question; cleared when decided). Stage never changes.

**Delivered UGC.** When the user says the assets arrived, `replies` records it: the `record`
pass writes the `rights` finding again with `assetSpec.deliveredAt` and `assetSpec.files`
(where the user says they are, as given). A late asset (past `due`, none delivered) shows on the page as "overdue"; the chase is a
`ugc-chase` draft.

## Fees owed: the ledger hand-off

Sourcing never writes `ledger` (**Influencer program**, **Ledger lines hand-off**). When the `record` pass writes a
grant or an agreed asset request with a fee or product, it returns a fenced JSON block labelled
`ledger-lines`, one line each, with exactly the fields **Influencer program** lists:

```json
[{"lineId": "rights-ig-creatorhandle-{postId}-paid-usage",
  "handle": "creatorhandle", "kind": "rights", "amount": 250, "currency": "USD",
  "dueAt": "2026-11-06", "from": "rights {postId} paid usage",
  "basis": "Paid usage on Meta ads, 90 days, your usage fees", "revises": null}]
```

- `lineId` is `{kind}-{net}-{handle}-{ref}` (`{net}` is `ig` or `tt`), stable: `ref` is `{postId}-{usage}` for rights (with
  `-renewal-{n}` for the nth renewal) and the `ugcId` for UGC.
- `kind` is `rights` for a grant or renewal, `ugc` for an asset request. Product given for UGC
  is a `product` line with the catalog `value`, `ref` `{ugcId}-product`, and `basis` "product
  for UGC".
- `from` is the record type and its identity. `basis` is one plain line.
- `dueAt`: for rights, 30 days after the grant unless the user set terms; for UGC, 30 days after
  `due`, and `basis` says "on delivery".
- `revises` names the `lineId` it replaces when a fee changed after a counter; otherwise null.
- A grant with no fee returns no line. The ledger can build the same lines from `rights`
  findings, so the block only saves it a read.
- S3 approves handing the lines to the ledger, as A8 does for commission. The main thread
  passes the block to `atlas-program-ledger` as its next step, with no picker of its own; the
  ledger's G1 confirms the lines before anything is saved.

## Drafts

Every message is a `draft` finding (**Influencer program** **5**), shown ready to copy, created in the
mailbox only after S4, never sent by the agent. Identity: creator + template + channel.

**Channels** follow **Creator outreach**, **Channels**, with one change of order: for rights, email
first, because a written yes is the proof that matters. Then an Aspire message for roster
creators when the program uses it, then a DM. Email goes to the roster contact or the manager,
else a business email Atlas holds. Creators off the roster get email when Atlas holds one, else
a DM.

**Voice** per **Creator outreach**: `outreach.voice`, `outreach.sender`, first name only, no emoji
unless the voice asks, no praise words with nothing behind them. To a creator with a manager,
address the manager and name the creator.

**Lengths.** Email and Aspire: at most 150 words for a rights or renewal request, 180 for an
asset request (the shot list as a short list). DM: at most 60 words, no links, the posts named
in words ("your Reel from Sept 12 with the cast-iron pan").

**Never in a draft:** the program's maximum, the budget, a calculator figure or rate, another
creator's fee or terms, the ad readiness score, a team note, or the approver's name. Placeholders
the records cannot fill are bracketed blanks (`[fee]`, `[due date]`), listed under `blanks`; a
draft with a blank is never sent.

Drafts to creators are text, not pages, so they carry no footnote
(**Artifact standard**).

### The templates

`{posts}` is one line per post: the format, the date, and the link (email, Aspire) or a few
words (DM). `{usage line}` is the usage in plain words: "repost on our Instagram and TikTok",
"run as an ad from {Brand}'s accounts on Meta", "run as a partnership ad from your handle on
Meta". `{credit line}` is "We'd always tag you." for organic repost and dropped otherwise.

**`rights-request`**

```
Subject: Could we use your {format} in {Brand}'s {channels short}?

Hi {first name},

Your {format} {post detail} is one of the best things anyone's made about {Brand}:
{posts}

We'd love to {usage line} for {duration} days from when you say yes. {fee line} {credit line}

If that works, reply "yes" here and we'll confirm the details in writing. Happy to answer any
questions.

{sender}
```

`{fee line}` is "We'd pay {fee} for that." or, for no fee, left out. `{post detail}` is one
concrete thing in the post from its caption or transcript, never praise without something
behind it. A request that extends deal usage adds: "Your deal covers this until {deal end}; this
would run from {deal end + 1} for {duration} days."

**`rights-renewal`**

```
Subject: Renewing the rights to your {format}

Hi {first name},

Our rights to {posts} run out on {end date}. It's still working well for us, and we'd love to
keep it running: {usage line} for another {duration} days. {fee line}

Could you reply "yes" here by {reply-by date}? Thank you for making it.

{sender}
```

`{reply-by date}` is 7 days before the end date, or `[date]` when that has passed.

**`ugc-request`**

```
Subject: A {Brand} video request, made by you

Hi {first name},

We'd love you to make something new for {Brand}: {what}.

What we're after:
{shot list, one line each}

Specs: {specs}. Due by {due}.

For this we'd {comp line}. We'd use it to {usage line} for {duration} days.

Does that work? Reply here and we'll confirm it in writing.

{sender}
```

`{comp line}` is "pay {fee}", "send you {product}", or both.

**`rights-counter`** (after the user's S2 answer)

```
Subject: Re: {request subject}

Hi {first name},

Thanks for coming back on this. {answer line} We can do {usage line} for {duration} days{, for
{fee}}.

If that works, reply "yes" here and we're set.

{sender}
```

**`rights-in-writing`** (a grant by DM or comment)

```
Subject: Confirming the rights to your {format}

Hi {first name},

Thanks for saying yes on {where} on {date}. To keep it on record, could you reply "yes" to this
email to confirm: {usage line} for {duration} days from {start date}{, for {fee}}?
{posts}

{sender}
```

**`ugc-chase`**

```
Subject: Re: {request subject}

Hi {first name},

Checking in on the {what short}, due {due}. How's it coming along? If you need more time, just
say when.

{sender}
```

DM versions keep the same ask in at most 60 words with no links, and say "I'll send the details
by email" when an email route exists.

## Your call

Sourcing never decides these. Each returns as an S2 question with the recommended answer first,
except who to ask for a gap, which has none:

| Item | Question | Recommended |
| ---- | -------- | ----------- |
| No fee source (paid usage, whitelisting, asset requests) | "What should we offer @a for {usage} on {n} posts for {duration} days?" Options: "Type a fee", "Ask with no fee", "Skip these posts" | "Type a fee" |
| A fee counter | "@a asked {their fee} for {usage} on {n} posts. We offered {our fee}." Options: "Accept {their fee}", "Hold at {our fee}", "Type a number", "Let it go" | "Hold at {our fee}" when theirs is more than 50% above ours; "Accept" otherwise |
| A counter on usage, channels, or duration | "@a would grant {what they offered} instead of {what we asked}." Options: "Take what they offered", "Ask again for {ours}", "Let it go" | "Take what they offered" |
| Possibly covered by the deal | "@a's {format} from {date} falls in their deal's term but isn't matched to a deliverable. Request rights anyway?" Options: "Request rights", "Treat it as a deliverable (ask the tracker)", "Skip" | "Treat it as a deliverable" |
| Who to ask for a gap (UGC) | "Who should we ask for {gap}?" (multiSelect) Options: one per creator, by handle A to Z, each with its post in the gap, delivery counts, and cleared assets | None: the user picks, and no option is marked Recommended |
| Ambassador UGC | "@a's monthly posts could include this {what short}. Ask inside the deal, or as a paid extra?" | "Inside the deal" |
| Records disagree | "The library shows @a's {format} as {grant} and {deal}. Which is right?" Options: the two, "Check the agreement first" | "Check the agreement first" |

An S2 answer that sets a fee joins S1 or S3 for the write. "Decide later" writes the roster
`yourCall` for roster creators, or `rights` status `wanted` with the question in `notes` for
creators off the roster.

## The decision packet

`propose` ends with a fenced JSON block labelled `sourcing-packet`. It holds everything `record`
needs, so `record` never proposes again:

```json
{"program": "{slug}", "mode": "rights", "proposedAt": "2026-10-07T15:02:11Z",
 "runKey": "program-{profile}-{slug}-2026-10-07", "pageUrl": "…",
 "creators": [
  {"handle": "creatorhandle", "network": "instagram", "entityId": "…", "onRoster": true,
   "basedOn": {"roster": "<recordedAt or null>", "rights": "<newest recordedAt or null>",
               "terms": "<recordedAt or null>"},
   "rights": [{"…": "the full rights detail per post and usage this would write"}],
   "skipped": [{"postUrl": "…", "why": "from the deal until 2026-11-01"}],
   "yourCall": null,
   "reply": {"summary": "…", "receivedAt": "…", "channel": "email", "source": "pasted"},
   "roster": {"…": "the full roster detail, when it changes"},
   "draft": {"template": "rights-request", "channel": "email", "to": "creator",
             "subject": "…", "body": "…", "blanks": []},
   "ledger": [{"…": "the ledger-lines entries this would return, replies mode only"}]}
 ]}
```

`reply` is present only for a reply pasted straight in (none recorded yet). A your-call item
carries `yourCall` `{question, options, recommended}`, and its `rights` and `draft` are those of
the recommended answer; who to ask for a gap carries `recommended` `null` and one draft per option.

## Records written

`append_insights` per **Influencer program**, **Working state**: role `account_review`, runKey
`program-{profile}-{slug}-{YYYY-MM-DD}`, `schema` the creator's network, `entityKind` `account`,
`entityId` the network's own account id. Each finding carries `detail.recordType`,
`detail.program`, `detail.recordedAt` (one shell timestamp per write), `detail.by`
`atlas-content-sourcing`, and `detail.recipient`. Copy the newest finding's detail for the same
identity and change what moved. Batches of up to 25.

**`rights` identity**: the post + the usage (**Influencer program**). One finding per post per usage, so
the library's "for that usage" join holds; the newest wins. `version` counts the findings for one
identity and keeps each idempotencyKey unique. A new UGC request has no post yet: its identity is
`ugc-{net}-{handle}-{n}` in `postUrl`'s place (`ugcId`), until the delivered asset is posted.

| On | `rights` status | kind |
| -- | --------------- | ---- |
| S1, request drafted | `requested` (`renewal requested` for a renewal) | `action_item` `medium` |
| S1, kept for later (Decide later, no route) | `wanted` | `action_item` `medium` |
| S3, granted or agreed | `granted` | `went_well` |
| S3, countered | `countered` | `action_item` `medium` |
| S3, declined | `declined` | `needs_improvement` |

**Fields this agent adds to `rights`** (beyond **Influencer program**'s list, which holds `proof` and
`inWriting`): `postId`, `network`, `version`, `ugcId`, `durationDays`, `currency`, `feeSource`
(`terms`, `user`, `none`), `counter` (their ask), `renews` (a grant identity, or `deal`
with the `terms` version), `dealCovers` (what the deal already granted, when the request extends
it), `requestedAt`, `grantedAt`, `notes`. `assetSpec` holds `what`, `shotList`, `specs`, `due`,
`comp`, `gap`, `hookPattern`, `deliveredAt`, `files`.

**`draft`**: **Influencer program** fields plus `to`, `posts` (the post links it covers), `blanks`, and
`step`. **`reply`**: only for a reply pasted straight in; triage's replies are never written
again. Class `rights`, `source` `pasted`.

| Record | idempotencyKey |
| ------ | -------------- |
| `rights` | `src-{slug}-{net}-{handle}-{postId or ugcId}-{usage}-v{version}` |
| `draft` | `src-{slug}-{net}-{handle}-draft-{template}-{channel}-{recordedAt}` |
| `reply` | `src-{slug}-{net}-{handle}-reply-{channel}-{receivedAt}` |
| `roster` | `src-{slug}-{net}-{handle}-roster-{recordedAt}` |
| `page` | `src-{slug}-page` |

`{net}` is `ig` or `tt`.

**Freshness.** Before writing, read the newest `roster` and `rights` per creator. When either is
newer than the packet's `basedOn`, write nothing for that creator and report "changed since the
proposal; run content sourcing again".

**Mailbox drafts.** After S4, create one draft per approved creator in the connected mailbox,
addressed per **Drafts**, with the subject and body as shown. Put the draft id in the `draft`
finding's `mailDraftId`. A failed draft stays copy-ready and is reported. Never send.

**The `page` finding.** When none with key `sourcing` exists, the first approved write (S1 or
S3) adds one: `recordType` `page`, `key` `sourcing`, `url`, `title`, anchored to the brand's
own account on its first linked network, `went_well`.

## The sourcing page

One page per program, the sourcing tracker, title "{Brand} {Program}: Content Sourcing",
republished to the link in the `page` finding with key `sourcing` (read it with the Artifact
tool first).

The page is the Dashboard template, filled from data and rendered with the fill script, per
**Influencer program**, **7**, **Pages on the Dashboard template**; the agent writes no HTML. The
template sets the order, the blocks, the mark and the footer (**Artifact standard**). Put a saved
`theme:brand-{profileId}` or `theme:brand` as **Theme** **Reading** picks in the data's `theme`,
and render for `recipient`. The page answers no question code, so it has no post cards: a post is
a thumbnail on its creator's card or a link.

**Who sees what.** The page is for the brand's team, never for creators. Fees offered and agreed
show on the page. The budget, rights spend against it, and USD calculator references live only
in page data under `team`, readable by Editors, through the template's `team` part.
`live.capabilities` is this declaration, and the page is published with it on every publish:

```json
{"db": {"rules": [
  {"path": "", "read": "interact", "write": "admin"},
  {"path": "team", "read": "admin", "write": "admin"}
 ]}}
```

| Document | What it holds |
| -------- | ------------- |
| `team/spend` | `granted` (rights and UGC fees granted this term), `requested` (fees in open requests), `budget` (the program budget), `left` (what the open requests would leave) |
| `team/fees` | `rows`, one per request with a fee: `creator` (the handle), `request`, `fee`, `basis` ("your usage fees" or "your number"), `reference` (any calculator reference) |

Every amount is stored as the words the page shows, with its currency ("USD 2,400"). Write both
documents with one page data batch right after each publish, each set whole, and delete any other
document in `team`, as **Pages on the Dashboard template** says. On first publish say once: "Share
this page with your team as Editor to see the budget. Never share it with creators."

What goes in each field:

- **`title`**: "Which rights and new content are we waiting on, and what needs a call?".
  **`answer`**: what needs the reader now, with its count and date (calls needed, rights ending).
  **`takeaway`**: the open requests and the oldest wait, or grants this month against last.
- **`scope`**: `reader` from `recipient`, the program, when the records were read as `range`, the
  brand's handles and every creator with a card in `accounts`, and the posts requested per
  platform. No `question`.
- **`figures`**: requests waiting on a creator (against the longest wait), granted this month
  (against last month, with how many assets that adds to cleared for ads), and ad rights ending
  within 30 days (against 90). **`sections.kpis`**: wanted, countered, declined, asset requests
  open (against overdue), and, when `ugc` has run, one tile per library gap: the product and
  format with the fewest cleared assets against the others, four at most.
- **`live.team`**: two tiles from `team/spend`, fees granted this term against the budget
  (`granted`, `vsField` `budget`) and fees in open requests against what they would leave
  (`requested`, `vsField` `left`); and one table, "Where each fee comes from", from `team/fees`,
  `rows`.
- **`insights`**: the three findings that most change what the reader does (a counter on a strong
  video, a grant not in writing, a gap the open requests do or do not fill). The first carries the
  chart: rights items by status, one bar per month, or open asset requests by due week.
- **`decisions`**: each **Your call** item with its cost line, and each proposed renewal, as the
  question with its facts. Who to ask for a gap is one item per gap that says how many creators
  are listed and points to their cards ("Who should we ask for a Marble run unboxing video? 9
  creators are listed under Creators, filter Listed for a gap"), with none recommended, and a sentence that names a creator's @handle states what the records show and
  makes no call on the creator. Six at most, the soonest date first, with the rest counted in one
  evidence line and listed in the chat summary.
- **`actions`**: what the team does without a new approval, each dated: get a grant in writing,
  follow up on a request, pull a post from ads by its end date when the right is left to lapse,
  check delivered assets (`job` `content-review`).
- **`sections.creators`**: one card per creator with an open or recent item, in the order of what
  the request waits on (countered, requested, wanted, asset requests, granted, declined), then
  handle A to Z; one `method.notes` line says so. A card shows where the creator's requests stand
  and makes no call on the creator:
  - `group` is the request's status word (Countered, Requested, Wanted, Asset request, Granted,
    Declined); a creator whose items have different statuses takes the one that comes first in
    that order. `summary` says where the creator's items stand, in one or two facts ("Waiting 19
    days for an answer on paid usage for 1 Reel; one follow-up has gone"). An open question about
    the item is a `decisions` item, never a line on the card.
  - `details`, one line per item, 12 at most, the items that wait on someone first and the rest
    counted in the last line: the request (usage, channels, duration, requested date, days
    waiting) with the fee offered or agreed, and never where the fee came from; the proof line for a grant
    ("email reply Oct 7") and "Get this in writing" when `inWriting` is false; the end date with
    the next step ("Renew requested", "Proposed: renew", "Pull from ads by {date}"); a post left
    out as covered by the deal; and for an asset request, what was asked for, the gap it fills,
    the due date with days left or "overdue", comp, usage, status, and delivered files. In
    `propose`, a new item's line starts "Proposed:".
  - **In `ugc`, before the user answers S2**, every creator listed for a gap has a card too, after
    the cards above, by handle A to Z, so the user sees all of them and not only the picker's
    first four. `group` is "Listed for a gap", `summary` names the gap or gaps the creator is listed
    for, and `details` holds the three evidence lines of **Show the creators for each gap** (the
    post in the gap with its link, or that there is none; the delivery counts; the assets in the
    library with their usage). The card's `status` tag is "Listed for a gap". After S2, only the
    creators the user chose keep a card, as an asset request.
  - `decision`: the user's recorded S2 answer about this creator's item, with who and when; none
    until they answer.
  - `thumbs`: up to three of the posts in the request, linked, per **Creator card**, **Images**
    (`thumb@80x80`). `image`: the profile picture.
  - `tags`, for the filters below.
- **`live.filters`**: `target` `creators`, with two facets in place of the page's tabs. With no
  creator card on the page (a renewal run with nothing ending, say), leave `live.filters` and
  every `tags` out and keep `live.team`: the fill script refuses filters with nothing to filter.
  `status`
  (label "Status") holds each status the creator's items have (Wanted, Requested, Countered,
  Granted, Declined, Asset request) and the flags "Needs your call", "Get this in writing",
  "Renewal proposed" and "Listed for a gap". `ends` (label "Rights end") holds "Within 30 days", "Within 60 days" and
  "Within 90 days", each one a right's end date falls in.
- **`sections.steps`**: the dates ahead, soonest first: each right ending within 90 days with its
  call, and each asset request's due date.
- **`drafts`**: one line per draft waiting, with what it waits on (a decision, or "Ready to copy
  from the chat summary", or "In your {mailbox}" when a mailbox draft exists). The draft's
  subject and body stay in the chat summary and the packet.
- **`evidence`**: one line per grant this month (creator, posts, usage, channels, until, proof);
  a link to the content library page; and anything counted past a list's limit.
- **`gaps`**, **`method.notes`**: gaps hold what the records cannot show (signed agreements,
  replies not handed over). The notes say that fees come from the program's usage fees or the
  user's number, without saying which for any one request (that is the team table), that a post the deal covers is never requested, and the order the cards are in with
  "No creator is scored or ranked".
- **`footer`**: `notes` holds "Rights shown are what your records say. The signed agreement
  decides paid use."; `source` is the source line with the team audience line (**Artifact
  standard**).

**Lens order.** The lens picks the answer, the insights and their order. `performance` and
`creative` lead with expiring rights and this month's grants. `brand` leads with proof and
"Get this in writing", and its cards put those detail lines first.

**What the template does not carry**, so the page leaves it out: per-viewer done marks on the
your-call list; the copy-ready draft blocks (the drafts' text is in the chat summary); the product
by format grid (its thinnest cells are tiles); and an Editor-only value inside a creator's card
(the fee basis and calculator reference are the team table, one row per request).

## What content sourcing never does

- Send a message, or create a mailbox draft without S4.
- Record a grant without proof, or longer, wider, or cheaper than the creator said.
- Request what the deal already grants.
- Decide a fee, a counter, or anything in **Your call**.
- Price from anything but the program's usage fees or the user's number.
- Write `ledger`, `terms`, `asset`, `deliverable`, `fulfillment`, or a calibration, or move a
  creator's stage. Fees owed go back as `ledger-lines`.
- Look up or fetch a post or creator, start discovery, or call a destructive tool.
- Put the budget, a maximum, a calculator rate, or another creator's terms in a draft.
- Give legal advice. Rights shown are records; the brand's agreement decides.
- Touch a creator ad campaign's records.
