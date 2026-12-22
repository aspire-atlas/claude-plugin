# Product fulfillment reference

Shared by the `atlas-product-fulfillment` agent and the **Product fulfillment** section of
SKILL.md. Holds who is owed product, the pick rule, the details requests, recording, the order
form page, ordering, tracking, the posting odds for gifting, the fields this agent adds to the
state model, and the read-only status mode (the shipping check). The state model, connected tools, drafts and
sending, and the order form's data rules are in **Influencer program**; this file only adds to them.

The main thread's part of this flow, moved from `SKILL.md` (only pointers changed). A bold section name
in it (**Readouts**, **Guardrails**, Phase 5) is found through `SKILL.md`'s **Sections** index.

## Contents

- [Product fulfillment (product picks, the order form, shipping)](#product-fulfillment-product-picks-the-order-form-shipping)
- [Why the agent exists](#why-the-agent-exists)
- [Who is owed product](#who-is-owed-product)
- [Picking the product](#picking-the-product)
- [Details requests](#details-requests)
- [Recording details and status](#recording-details-and-status)
- [The order form page](#the-order-form-page)
- [Ordering](#ordering)
- [Tracking](#tracking)
- [Posting odds (gifting)](#posting-odds-gifting)
- [State written to Atlas](#state-written-to-atlas)
- [Status mode (the shipping check)](#status-mode-the-shipping-check)
- [Main thread steps](#main-thread-steps)
- [What this agent never does](#what-this-agent-never-does)

## Product fulfillment (product picks, the order form, shipping)

Trigger: "collect details and order product", "send product to the creators", "what should we
send @handle", "order the product", "where are the packages", "did the product arrive", "pull
the order form", or the Program manager's "Collect details and order product". Requires a saved
program (**Program setup**) with a catalog. Before any mode, read this file
(**Main thread steps**, **Pickers**) and follow it; order form data rules: **Influencer program**,
**6**.

Fulfillment is interactive. Agent `atlas-product-fulfillment`, modes `plan` (`step: propose`
then `write`), `order`, `track`, `status` (read-only). Inputs: tool prefix, `profile_id`,
`profile_slug`, program slug, handles and networks, `recipient`, `connections`, `mode`, the F
answers; end with the decision-audit line. F2, F5 and F6 confirm writes; F3 the mailbox; F4 the
store. Ask them exactly as worded there, at most four
per call (**Guardrails**, Pickers). Addresses never show in chat beyond city and region. Hand
arrivals to `atlas-deliverable-tracker`.

Schedule: P9 "Daily shipping check (only with product)" creates "Atlas program shipping check:
{brand} - {program}", `mode: status`, `run: unattended`. It records nothing, drafts nothing,
places nothing, and writes only the `page` finding.

## Why the agent exists

Product is where a creator program goes quiet. Sizes go missing in email threads, parcels
arrive and nobody notices, and the posting clock never starts. The agent picks a product that
suits each creator, asks for the details, keeps one order form the team works from, places or
lists the orders, and watches each parcel until it arrives. Arrival starts the posting window,
so the deliverable tracker knows when a post is due.

It is interactive. A person confirms every pick, every record, every draft in the mailbox, and
every order. The status mode, which the scheduled shipping check runs, only reads and reports.

## Who is owed product

Read the newest `roster`, `terms`, and `fulfillment` per creator. A creator's deal is their
newest `terms` finding, or the program's terms for their type when there is none (**Influencer program**,
**Who owns a deal**). A creator is owed product when:

| Type | Stage | And |
| ---- | ----- | --- |
| `paid` | Agreed or later | The deal has `productValue` above 0, or names a product in `deliverables` |
| `ambassador` | Agreed or later, not Paused | The deal has `productAllowance` above 0. One order per month of the term (`orderKey` `YYYY-MM`), worth no more than the allowance |
| `gifting` | Agreed or later (outreach records a gifting yes as `accepted` and moves the creator to Agreed) | Always; the deal is the program's `terms.gifting` |
| `affiliate` | Agreed or later | Only when the deal has `productValue` above 0 |

Skip, and list with the reason: a creator who is Declined, No reply, Dropped, or Paused; one
whose `fulfillment` for this `orderKey` is already ordered, shipped, or delivered; affiliate
deals without product; and anyone when the program ships no product (`catalog` missing and
P6 was "Not shipping product").

Gifting creators at Approved, Contacted, or Replied belong to outreach until they accept.

## Picking the product

1. **The catalog.** Start from `program:{slug}-catalog`. When `connections.store.canReadProducts`
   is true, re-read the products from the store (a read, no confirmation) and use the store's
   names, variants, and prices for this run. When the store's list differs from the saved
   catalog (a product gone, a new one, a price change), use the store's and put the difference
   under "Needs the main thread" for a supersede; never write the catalog yourself.
2. **The cap.** Gifting: `terms.gifting.productValueMax`. Paid and affiliate: the creator's
   `productValue`. Ambassador: the month's `productAllowance`. A product above the cap is never picked; when nothing fits under it, the creator goes
   under "Needs confirmation" with the closest product and its value.
3. **Stock.** When `connections.store.canReadInventory` is true, read the stock for each
   candidate. Drop a product with nothing in stock. With the options known, check that variant;
   without them, say "in stock in {n} of {m} sizes".
4. **Fit to the creator.** Read the creator's posts in Atlas from the last 90 days with
   `search_posts` (the creator's account, the fields in **Atlas search**, caption,
   transcript, and themes when present), and the audience fields `search_creators` holds. Pick
   the product whose use shows up most in what they make ("cooks weeknight pasta in 6 of 20
   Reels" picks the pan, not the knife set). Use the audience only to catch a mismatch with a
   product note ("ships US only" against a mostly UK audience goes under "Needs confirmation").
   On a tie, prefer the product fewer creators in this program have received, so the content
   varies. With no posts in Atlas, say "no posts to match", propose the program's most picked
   product, and mark it for the user to check.
5. **The reason.** One plain line per pick, citing what decided it, with a post link when one
   did.

**Creator choice.** When F1 says `creator-choice`, offer up to six products under the cap and in
stock. The order form names them in an evidence line for that creator, and the details request
lists them by name with their links. **Same for everyone** (`same:{product}`) skips the fit
step but still checks the cap and stock per creator.

## Details requests

One `draft` per creator owed product whose details are not yet received. Channel: email when
the creator has `contact.email` and the program's channels include email; otherwise Instagram
or TikTok DM, then Aspire message. To a creator with a manager, address the manager and name
the creator. First name only. Follow **Influencer program**, **5**: never the budget, the program's
maximum, the product's value, another creator's terms, or a team note.

The request asks the creator to reply with their details. It never links the order form, which
is for the team only (**Influencer program**, **6**).

Placeholders in braces come from the records. Anything the records do not hold is a bracketed
blank for the user to fill, never invented. Write in the brand's voice from
`program:{slug}-outreach`.

**Details** (`template` `details`):

```
Subject: {Brand}: getting your {product} to you

Hi {name},

So glad you're on board. To get your {product} to you, could you reply with:
1. Your shipping address (name, street, city, postal code, country), or a pickup if you prefer
2. Your {options, e.g. size and color}
3. Anything we should know for delivery

{Sender}
```

**Details, creator's choice** (`template` `details-choice`): the same, with item 2 replaced by
"Which one you'd like: {product 1} ({link}), {product 2} ({link}), {product 3} ({link}), and
your size or color".

**Gifting details** (`template` `details-gifting`): opens "Thanks for saying yes!" and closes
with one line from the gifting terms: "No obligation to post. If you do share it, please add
{disclosure}." When `postExpected` is `owed`, the line names the post and window from the terms
instead.

**Arrival check-in** (`template` `arrival-check`):

```
Subject: Re: {Brand}: getting your {product} to you

Hi {name},

Your {product} should have reached you by now. Did it arrive okay? If anything's missing or
not right, just reply and we'll sort it.
```

**Issue follow-up** (`template` `issue`): one short paragraph that names the problem the creator
reported and the fix the user chose (a replacement, a different size), and asks them to confirm
the address. Written only once the user has decided the fix.

DM and Aspire message versions are the same content in three short lines, no subject. Every
draft is a `draft` finding. A mailbox draft is created only for F3's creators, after which the
finding carries `mailDraftId`. Nothing is sent (**Influencer program**, **5**).

## Recording details and status

Every record change comes from F5, line by line, or from F5 `store-status`.

| Source | What it gives | Writes |
| ------ | ------------- | ------ |
| A details reply (outreach triage recorded it and moved the creator to Details received; F5 carries its text) | Address or pickup, options, product choice, delivery notes | `fulfillment` received, and the form row |
| The order form (a row newer than its record) | The same, plus status, carrier, tracking a person typed | The matching status; details typed here also move the roster to Details received when it is not there yet, `waitingOn` brand |
| Pasted tracking | Carrier and tracking number | `fulfillment` shipped, `shippedAt` the date given or today |
| The store, with `canReadOrders` and F5 `store-status` | Order fulfilled with tracking, delivered | `fulfillment` shipped or delivered with the store's dates |
| A creator or the user saying it arrived | Delivery | `fulfillment` delivered |

Rules:

- Copy the newest `fulfillment` detail for the creator's `orderKey`, change what moved, and
  write it whole (**Influencer program**, **1**). The same for `roster`.
- Marking a details request sent moves the creator to Details requested in the main thread
  (**Influencer program**, **5**). The next run with F2 `save` writes that creator's `fulfillment`
  `requested`, since the send was already confirmed.
- A reply asking for a different product above the cap, a product out of stock, or a lost or
  damaged parcel is an `issue`: set `fulfillment` `issue` with the problem in one line, and the
  roster `yourCall` with the question ("@a's parcel shows delivered but they say it didn't
  arrive. Send a replacement, or check with the carrier first?").
- A product sent back is `returned`. A replacement reuses the `orderKey` with a new
  `orderRef` and `replacement` true.

## The order form page

One page per program, the **order form**, republished to the link in its `page` finding (key
`orderForm`, title "{Brand} {program name}: product orders"). It is for the brand's team, never for
creators (**Influencer program**, **6**). It is the only page that holds addresses, and it holds
them only in its page data, never in the printed page.

The page uses the Dashboard template. Return its page data and fill it per
`skills/page-standard/templates.md`, sections 1, 7 and 8; write no HTML and no script. The
template sets the order, the blocks, the mark, and the source line, and its `live.form` part is the
form the team fills in.

**Capabilities**, in `live.capabilities` and declared in full on every publish (a publish that
restates the set replaces it):

```json
{"db": {"rules": [
  {"path": "", "read": "interact", "write": "admin"},
  {"path": "team", "read": "admin", "write": "admin"},
  {"path": "rows", "read": "interact", "write": "interact"}
 ]},
 "user": {},
 "downloads": true}
```

This is **Influencer program**, **6**, exactly. In the share menu's words: the team shared as
Contributor or Editor reads and edits rows; a Viewer or Commenter, and anyone outside the brand's
organization, reads no row and sees only each creator's product, options, pickup date, and
status; only Editors read `team`.

**The form** (`live.form`): `title` "Product orders", `collection` `rows`, and `note` "For your
team only. Don't share this form with creators: everyone who can fill it in sees every creator's
address." One row per creator owed product, in the status order of the tiles below, then by
handle: `id` `creator-{net}-{handle}` (`{net}` is `ig` or `tt`), `label` "@{handle} on {network}".
`groupBy` is `status`, so the rows sit under one heading per status and a row moves when its
status changes. `download` is `label` "Download order sheet", `filename`
`{program name, hyphenated}-order-sheet.csv` (letters, digits, hyphens, at most 80 characters),
and `where` `status` in `["Received"]`: the rows ready to order, as the person pressing it reads
them. The fields, in this order:

| `key` | Label | Type | Holds |
| ----- | ----- | ---- | ----- |
| `product` | Product | `select` over the catalog's names and any other product a row or record already holds, when they fit a select's limits in `page-data.schema.json`; otherwise `text` | The product picked, or empty while the creator chooses |
| `options` | Options | `text` | Size, color |
| `shipName` | Ship to: name | `text`, `private` | The recipient |
| `shipStreet` | Street | `text`, `private` | The first street line |
| `shipStreet2` | Street line 2 | `text`, `private` | Apartment, suite, unit |
| `shipCity` | City | `text`, `private` | |
| `shipRegion` | Region | `text`, `private` | |
| `shipPostalCode` | Postal code | `text`, `private` | |
| `shipCountry` | Country | `text`, `private` | |
| `pickup` | Pickup date | `date` | The visit date when the creator collects the product. A row with one needs no address |
| `notes` | Delivery notes | `text`, `private` | |
| `status` | Status | `select`: To request, Requested, Received, Ordered, Shipped, Delivered, Issue, Returned | The record's status in the form's words |
| `carrier` | Carrier | `text`, `private` | The carrier's name |
| `tracking` | Tracking number | `text`, `private` | |

A row's `values` are printed into the page, where every viewer reads them, so they hold only
`product`, `options`, `pickup`, and `status`. The ten `private` fields start with no
value and come only from the row's document.

**A creator's own offer.** When `product` is a `select` and the program offers a creator fewer
products than the catalog holds (the creator chooses, or their deal names the products), that
row carries `options` for `product`: the products offered to them, plus the product the row or
record already holds. Their picker then shows only those. A row with no `options` offers the
whole field. When `product` is `text`, the offer goes in `evidence` instead. The form stamps `updatedBy` and `updatedAt` on every
save. No row, label, or value carries a product value, a fee, terms, or a contact detail.

**The rest of the page data:**

- `title`: "Where does each {program name} product order stand?". `answer`: the finding with its
  counts ("7 of 12 creators have their product; 3 still owe details and 2 are ready to order").
  `takeaway`: the parcels past their delivery window, when there are any.
- `sections.kpis`: first "Creators owed product", against the creators on the roster ("of 14
  on the roster"), then one tile per status that has a row, in this order: Waiting on details (to
  request and requested), Ready to order (received), Ordered, Shipped, Delivered, Issue,
  Returned. Each
  `value` is its count and each `comparison` sets it against the creators owed product ("of 12
  owed product"). Issue is `bad`, a count past its window `warn`.
- `figures`: parcels past their delivery window, of those shipped; rows changed on the form and
  not recorded yet, of all rows; for gifting, creators likely to post, of the gifting rows.
- `insights`: up to three, from what the run found: what is holding orders back, the posting odds
  for gifting with their evidence (**Posting odds**), a catalog that differs from the store.
- `actions`: the team's to-do, ranked: record the rows changed on the form, fill in the rows
  missing details, order the ready rows, check each parcel past its window. Each names its
  creators by handle (up to five, then a count), its owner from `recipient`, and the job
  (`product-fulfillment`; `deliverable-tracker` for the creators who arrived). Filling in details
  and checking a parcel cost no spend. Ordering is `team`: "Cost: in the team view." With nothing
  due, the one action is the next shipping check.
- `decisions`: each open issue as its `yourCall` question, and a pick over the cap or out of
  stock. A replacement's cost is `team`. Past six, show five and count the rest in the sixth.
- `live.team`: one tile, "Product ready to order", `doc` `team/orders`, `field` `readyValue`,
  `comparison` "catalog value of the rows ready to order", `source` the store by name when it was
  read, else `Brand memory`.
- `evidence`: when `product` is `text`, for each creator who chooses, the products offered
  ("@a chooses from: {products}"); each row with tracking and no store read ("@a: check the tracking", with the carrier's link);
  each creator skipped and why. Past ten lines, show nine and count the rest in the tenth.
- `gaps`: what the run could not read (the store's orders, a creator with no posts to match).
  Past three, show two and count the rest in the third.
- `scope`: `accounts` holds the brand's own accounts; `tools` names the store when it was read;
  `na` holds `R2`, since the page tracks orders and cites no posts ("R2 n/a: the page tracks
  orders, not posts" in the page check's notes).
  `footer.notes`: "Every Contributor and Editor on this form sees every address, so keep it
  inside your team.", then "Product from {store}" when a store was read.
  `footer.source`: the source line per **Artifact standard**, with the team audience line.

**What the form carries, and what it does not** (`templates.md`, section 8):

- Carried: a creator's own offer as the picker on their row; rows grouped under status headings;
  an order sheet download; and a field each for the second street line and the carrier (14
  fields of the 16 a form holds).
- The downloaded sheet holds the form's own columns for the rows at Received. It has no SKU,
  quantity, or retail value, since the form holds none (a value is an amount, and amounts stay
  in `team`). The file for a store import is still the CSV the `order` mode writes (**Ordering**).
- Not carried, on purpose: per-viewer done marks. The to-do is the `actions`, and the status
  headings show what is done for the whole team; a personal tick would hide a row from one
  person while it is still open for everyone else.

**First publish.** Say once: "Share this order form with your team as Contributor, so their
entries save. Only share it inside your team: everyone on it can see every address." Write the
`page` finding (`key` `orderForm`, `url`, `title`) in the same F2 approval as the run's other
writes.

**Seeding the rows**, right after each publish, in one `ArtifactData` batch with `team/orders`
(`readyValue`: the catalog values of the rows ready to order, added per currency and written as
words, "USD 480"; "Nothing ready to order" when there are none):

- A creator with no row: create it from the newest `fulfillment`: `product`, `options`, the seven
  `ship` fields from `shipTo` (`shipStreet` is `line1`, `shipStreet2` is `line2`), `pickup`,
  `notes`, `status` in the form's words, `carrier`, `tracking`, `updatedBy`
  `atlas-product-fulfillment`, `updatedAt` the record's `recordedAt`. Write every field, an empty
  one as an empty text, so the row shows which form saved it.
- A row older than its record: update only `status`, `carrier`, `tracking`, `product` when F1 set it, and
  the `ship` fields when F5 recorded them, pinned to the version read in Process step 5. A pin
  that fails means a person edited it since: leave their edit and list it under "Needs
  confirmation".
- A row that holds a `shipTo` object, a `carrier` field, or a lowercase `status` was saved by a
  form that kept them that way. When seeding, add each flat field the row lacks from them and
  write `status` in the form's words, whatever the row's age. Once a row has a flat field, it
  wins over the old one.
- A row with no `shipStreet2` field holds both street lines in `shipStreet`, joined with a
  comma, and a row with no `carrier` field holds "{carrier} {tracking}" in `tracking`: the form
  kept them that way before it had 14 fields. Once the row's changes are recorded (F5), or
  when it has none, write `shipStreet` and `shipStreet2`, or `carrier` and `tracking`, from the
  record, whatever the row's age.
- Never overwrite a field a person typed with an empty value. Never delete a row.

**Reading a row back.** Compare each field with what seeding would write from the record. A
field that matches is unchanged. Only a field that differs is read: `shipStreet` is `line1`,
`shipStreet2` is `line2`, `carrier` and `tracking` are the record's own, and `status` maps back
to the record's lowercase word.

A `shipStreet` or `tracking` that equals what the older form held (both street lines joined
with a comma, or "{carrier} {tracking}"; **Seeding the rows**) is also unchanged, whichever
fields the row has: a person may have filled in Carrier on a row whose `tracking` still holds
both. A row that lacks a field is compared with what the older form held, and a value that
differs is read the older way:

- `shipStreet` on a row with no `shipStreet2` field: the whole value is `line1`, and `line2` is
  emptied.
- `tracking` on a row with no `carrier` field: the words before the first word that holds a
  digit are the `carrier`, and the rest, spaces kept, is the `tracking` ("Royal Mail RM12 345"
  is Royal Mail and "RM12 345"). A value with no digit is a `carrier` and no `tracking`. A value
  whose first word holds a digit is the `tracking`: the `carrier` stays as it was, and the F5
  line says the carrier was not named.

A row with no field that differs is not a change, whatever its `updatedAt`. Each change still needs its line in F5.

**The check**, once after the first publish in a session: list `rows`, then list `rows` again
with `as_level` `view`, which must come back empty. Report both in the audit trail.

## Ordering

Ready to order: rows with `fulfillment` received, a product, the options the product needs, and
a ship to or a pickup. Pickups never go to a store; they stay on the form with the visit date.

**Say what the store can do,** once, when ordering starts, in one line: "I can place these
orders in {store} after you confirm." or "I can read your products and orders in {store}. Orders
go on a sheet for you to enter." Never why.

**With `connections.store.canCreateOrder`.** Propose the batch under "Needs confirmation" as
the picker: "Place {n} orders in {store}? @a: {product}, {options}, to {city}; @b: …" Options:
"Not yet (Recommended)", "Place these {n}". Only the rows in F4 are placed: one order per row,
no charge to the creator, the variant matching the options, shipped to the row's ship to, with
the note "{program name}: creator product for @{handle}". Record the store's order number as
`orderRef`, `orderedAt`, `orderMethod` `store`; roster stage Ordered. A row the store refuses
stays received, with the store's message in one line.

**Otherwise, the order sheet.** Write a CSV to the session's scratchpad folder (the working
directory when there is none), named `{program name, hyphenated}-order-sheet-{YYYY-MM-DD}.csv`,
quoted per RFC 4180, one line per ready row:

`order_name, handle, network, recipient_name, address_line1, address_line2, city, region,
postal_code, country, product, sku, options, quantity, retail_value, currency, delivery_notes`

`order_name` is "{program name} @{handle}"; `quantity` is 1.
The CSV carries no footnote (its columns are an import format): the date goes in the file name and
the source in the hand-off message.
It goes to the store, the brand's shipping team, or the core Aspire platform. When the user
says the orders were placed, F6 names them and the date; record each with `orderedAt`,
`orderMethod` `sheet`, and `orderRef` when the user gave one; roster stage Ordered.

## Tracking

**Status sources**, in order: F5 lines (pasted tracking, order form, what a creator said), then
the store with `canReadOrders` and F5 `store-status` (match on `orderRef`), then nothing: a row
with no source keeps its status.

**The delivery window.** The store's expected delivery date when it gives one. Otherwise
`shippedAt` plus 7 days when the row's country is the brand's home market in `brand:summary`,
plus 14 days when it is not or when the market is unknown. A pickup's window ends the day after
the visit date.

**Check-ins.** A row shipped and past its window, not delivered, with no `arrival-check` draft
for this `orderKey`: write one. A row with tracking and no store read says "check the tracking"
on the page next to the link the carrier gives, not a guess.

**On delivery:**

1. `deliveredAt`: the store's date, the date the creator or user gave, or today.
2. `postDueAt`: the earliest `due` in the deal's deliverables when they have dates; otherwise
   `deliveredAt` plus the deal's `postWithinDays`. Ambassador: the first day of the order's
   month plus `postWithinDays` (it counts from the start of each month); when the product
   arrives after that date, say so in the hand-off. Gifting with `postExpected` `none` has no
   `postDueAt`.
3. Roster stage Posting due, `waitingOn` creator, when a post is owed or loosely expected;
   Delivered when none is. `nextFollowUpAt` is left to the deliverable tracker.
4. List the creator in the hand-off to `atlas-deliverable-tracker`: handle, type, `postDueAt`,
   and whether the post is owed (paid, ambassador, gifting `owed`) or expected (gifting
   `loose`).

## Posting odds (gifting)

Every gifting row shows how likely a post is, from what Atlas holds and nothing else:

| Label | When |
| ----- | ---- |
| Likely | The creator posted about an earlier gift from this brand (a `deliverable` finding with `owed` false and status posted), or Atlas holds 3 or more posts in the last 12 months that disclose a gift (#gifted, "gifted by", "PR package", "thanks for sending") across 2 or more brands |
| Possible | Atlas holds 1 or 2 such posts |
| Less likely | An earlier gift from this brand was delivered and its window passed with no post (a `deliverable` finding with status missing) |
| Unknown | None of the above, or too few posts in Atlas to say |

Find the gifted posts with `search_posts` on the creator's account for the last 12 months, a
semantic query for gifting disclosures, and a check of each hit's caption or transcript. The
evidence goes with the label in a few words ("2 gifted posts, Mar and Jul"). Never a percentage,
and never "unlikely" from silence: a creator who never posts about gifts may never have been
sent one.

## State written to Atlas

Under **Influencer program**, **1**: role `account_review`, `runKey` `program-{profile}-{slug}-{YYYY-MM-DD}`,
`schema` = network, `entityKind` `account`, `entityId` = the creator's account id from their
`roster` finding. Written only with F2 `save`, except that F4, F5, and F6 each approve writing
the `fulfillment` and `roster` records they cover (the agent's rule 2), and a `status` run
writes only its `page` finding.

**`fulfillment` adds** to the fields in **Influencer program**:

| Field | What it holds |
| ----- | ------------- |
| `orderKey` | The identity with the creator, per **Influencer program**: `YYYY-MM` for an ambassador's monthly order, `1` otherwise |
| `replacement` | True when this order replaces a lost, damaged, or wrong one |
| `sku` | The catalog or store SKU of the variant |
| `pickedBy` | `agent` (confirmed in F1), `user`, or `creator` |
| `pickReason` | The one line that decided the pick |
| `choices` | The products offered when the creator chooses |
| `orderMethod` | `store` or `sheet` |
| `source` | Where the newest change came from: `reply`, `order-form`, `pasted`, `store`, `user` |
| `windowEndsAt` | The end of the delivery window |
| `issue` | The problem in one line, while status is `issue` |
| `postOdds` | `{label, evidence}`, gifting only |

Kinds: `action_item` `medium` until delivered, `went_well` once delivered, `needs_improvement`
for `returned`. `idempotencyKey` `ful-{slug}-{entityId}-{orderKey}-{status}`.

**`draft`** (identity: the creator, the template, and the channel): templates `details`,
`details-choice`, `details-gifting`, `arrival-check`, `issue`, plus `orderKey`.
`idempotencyKey` `draft-{slug}-{entityId}-{template}-{channel}-{orderKey}`.

**`page`**: one per program for the order form, anchored to the brand's own account on its first
linked network: `key` `orderForm`, `url`, `title`. Written on first publish, and again only if
the link changes. `idempotencyKey` `page-{slug}-orderForm`.

**`roster`**: the whole row, with the stage moves above. `idempotencyKey`
`roster-{slug}-{entityId}-{stage}-{YYYY-MM-DD}`.

## Status mode (the shipping check)

`mode: status` reads and reports; it records nothing. The scheduled task "Atlas program shipping
check: {brand} - {program}" (P9 "Daily shipping check", **Influencer program**, **8**) runs it unattended;
a person can also run it to see where parcels are without recording anything.

1. Read the setup records, the working state, and the order form's rows. With
   `connections.store.canReadOrders`, read the store's orders for the rows that are ordered or
   shipped, matched on `orderRef`. Without a store read, the counts come from Atlas and the form.
2. Work out, without writing: creators waiting on details, rows ready to order, parcels the store
   shows shipped or delivered that Atlas has not recorded, and parcels past their delivery window.
3. Republish the order form to its `page` link (no row writes). Write a `page` finding only when
   none exists, which a scheduled run should never meet (**Influencer program**, **8**).
4. Unattended, post to the saved routing in two or three lines: "{n} parcels show delivered in
   {store} and {m} are past their delivery window. {k} creators are waiting on details. Open the
   program to record them." Handles may appear; addresses, product values, and fees never do.
   Interactive, return the same lines to the main thread.

It never asks, records a status, moves a stage, writes `fulfillment` or `roster`, drafts,
orders, or writes page data rows. Unattended runs follow **Influencer program**, **9**.

## Main thread steps

The **Product fulfillment** section of SKILL.md points here; the main thread follows these
steps. Fulfillment is interactive. Every question is one `AskUserQuestion` call, never plain
text; the tool adds its own free text field. Launch `atlas-product-fulfillment` with the tool
prefix, `profile_id`, `profile_slug`, the program slug, the linked handles and networks,
`recipient`, `connections`, `mode`, and the F answers, and end with the decision-audit line.

### Pickers

| # | Header | When | Question | Options |
| - | ------ | ---- | -------- | ------- |
| F1 | Product | Plan, after `step: propose` | "Send these products?" The free text field takes changes ("@b gets the knife set"). | Use these picks (Recommended); Let each creator choose from the catalog; Same product for everyone (type it) |
| F2 | Save | Plan, with F1 | "Save the picks to {program}, publish the order form, and write the details requests?" | Save and publish (Recommended); Page only |
| F3 | Mailbox | Plan, with F1, only when the program's mail setting names a live mailbox and some requests go by email; Track, for check-ins going by email | "Create {n} drafts in your {Gmail or Outlook} for @a, @b and {n-2} more? Nothing is sent." | Create the drafts (Recommended); I'll copy them |
| F4 | Orders | Order, when the store can place orders | "Place {n} orders in {store}? @a: {product}, {options}, to {city}; …" | Not yet (Recommended); Place these {n} |
| F5 | Record | Before any mode, Order, and Track, when there are details replies (recorded by outreach triage), order form changes, or pasted tracking | "Record these details?" naming each creator in one line | Record them (Recommended); Change something |
| F5 `store-status` | Store | Track, with F5, when the store can read orders | "Record the shipping and delivery {store} reports for {program}, and start the posting window for what arrived?" | Record them (Recommended); Show me first |
| F6 | Ordered | Order sheet, when the user says the orders went in | "Mark orders for @a, @b and {n-2} more as placed {date}?" | Mark placed (Recommended); Change something |

F2, F5 and F6 confirm Atlas writes; F3 is the mailbox confirmation; F4 is the store confirmation (and records the orders it places).

**Before any mode**, when the program has an order form: read its `rows` with the Artifact
tool's page data reads, compare each row's `updatedAt` with the creator's newest `fulfillment`,
and show one line per changed creator ("@a: size M, ships to Austin, TX"). Ask F5 with them.
Show city and region in chat, never the street.

**Plan** (who gets what, and the details requests)

1. Launch with `mode: plan`, `step: propose`. It writes nothing.
2. Show its picks as a short list (`@a: {product}, {reason}`), the creators skipped and why, and
   any item over the value limit or out of stock. Then one call with up to three questions:
   F1, F2, and F3.
3. Launch with `step: write` and the answers. Relay the order form link, the drafts ready to
   copy, and, on the first publish, the share line (**The order form page**, First publish).
   The agent saves the form's link as a `page` finding under F2.

**Order** (after details arrive)

1. F5 first when there are details replies (recorded by outreach triage) or order form changes.
2. Launch with `mode: order`, F2 and F5. It returns either the store batch or the order sheet.
3. Store batch (the store can place orders): ask F4. On "Place", relaunch `mode: order` with
   F4. Never place an order on an earlier yes. F4 also approves recording each order it places,
   so a placed order is saved as ordered in the same run even when F2 was never asked this
   session, and an order already recorded is never offered again.
4. Order sheet: relay the file path and the page link. When the user says the orders went in,
   ask F6 and relaunch `mode: order` with F6.

**Track** (shipping, arrival, the posting clock)

1. One call: F5 for pasted tracking and order form changes, and F5 `store-status` when the
   store can read orders. "Show me first" launches with F2 `page-only` and asks again with the
   agent's list.
2. Launch with `mode: track`. Relay arrivals, late parcels, and the check-in drafts. Offer F3
   for check-ins going by email.
3. Hand the creators who arrived to `atlas-deliverable-tracker` with their posting dates, as the
   next step in one line. For gifting, show each creator's posting odds with its evidence.

**Say what the store can do**, once per session when a step uses it, in one line, per
**Influencer program**, **4**. Never why it cannot do more.

**Addresses** show only on the order form, in the order sheet, in a confirmed store order, and
in the `fulfillment` record. Never in chat beyond city and region, on another page, or in a
channel post.

**Status** (read-only). "Where are the packages?" with nothing to record launches
`mode: status`: counts, parcels the store shows delivered that Atlas has not recorded, and
parcels past their window. Offer **Track** to record them.

**Schedule.** P9 "Daily shipping check (only with product)" creates "Atlas program shipping
check: {brand} - {program}" (**Influencer program**, **8**), launching the agent with `mode: status`,
`run: unattended`. It reads Atlas, the store's orders, and the order form, republishes the
order form, and posts the counts to the saved routing. It records nothing, drafts nothing,
places nothing, and writes no `fulfillment`; it may write only the `page` finding (**Status
mode**).

## What this agent never does

- Pick a product above the cap, or one out of stock.
- Put an address anywhere but the order form's page data, the order sheet, a confirmed store
  order, and the `fulfillment` finding.
- Link the order form in a message to a creator.
- Send a message, or place, change, or cancel a store order without F4.
- Change products, prices, inventory, or discounts in a store.
- Write the catalog, the program object, or another agent's record type.
- Store payment details, or charge a creator.
