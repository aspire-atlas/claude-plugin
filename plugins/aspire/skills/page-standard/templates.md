# Page templates

An agent that renders through a template writes no HTML. It returns its page as data in one
shape, names one of six templates, and the fill script (`page-fill.md` in this folder) checks the
data and prints the page. Every page made this way has the same order, the same blocks
(`blocks.md`), the mark, and the source line.

Read this file only when the flow's reference says its page uses a template. It sets the shape
and the order. What each part says, the reader rules, and the R1 to R15 checks still come from
`SKILL.md`.

## Contents

- [1. Making a page from data](#1-making-a-page-from-data)
- [2. The page data](#2-the-page-data)
- [3. Rules beyond the shape](#3-rules-beyond-the-shape)
- [4. The six templates](#4-the-six-templates)
- [5. Length budgets](#5-length-budgets)
- [6. Which agent uses which template](#6-which-agent-uses-which-template)
- [7. Fitting a flow's page into the data](#7-fitting-a-flows-page-into-the-data)
- [8. Live parts](#8-live-parts)

## 1. Making a page from data

1. Do the build loop in `SKILL.md`, section 4, up to the draft. Instead of drafting HTML, write the
   page data (section 2) to a file named `page.json` in a new temporary folder.
2. Run the fill script with the command in `page-fill.md`. Fix every problem it prints and run it
   again.
3. Run the page check (`SKILL.md`, section 5) on the page it printed, and the English read and the
   UX review on the same page. A fix goes in the data, never in the printed HTML.
4. Publish the printed page as `SKILL.md`, section 4, step 5 says. A page with live parts
   (section 8) is published with the declaration the fill script prints with `--capabilities`.

`page-data.schema.json` is the shape as JSON Schema. `page-templates.json` holds the templates,
the page order, and the length budgets. The fill script reads both, and the page check measures
each page against its length budget (R10).

## 2. The page data

One JSON object. Text fields are plain words, never HTML. The field names and limits match the
brand snapshot report where the two overlap: `title`, `answer`, `figures` with a `comparison`,
`actions` with a `rank` and a `job`, `gaps`, and `sources`.

| Field | What it holds |
| ----- | ------------- |
| `version` | `1` |
| `template` | `readout`, `shortlist`, `verdict`, `profile`, `plan`, or `dashboard` |
| `length` | A Readout's length budget: `daily` or `weekly`. No other template sets it |
| `example` | `true` on a page of invented brands and numbers. The page then carries an Example label |
| `title` | The question the page answers, up to 90 characters. It heads the page above the answer |
| `answer` | The answer in one sentence, up to 280 characters. It is the page's only `h1` |
| `takeaway` | Optional. The one number or reason behind the answer, against a comparison |
| `scope` | The reader, the brand, the date range, the question code, every subject account, each platform with its post count, `preparedBy` for a VP or budget owner, the checks that are N/A (`na`), and the connected `tools` the figures came from |
| `figures` | Up to three headline figures, each a `label`, a `value`, a `comparison`, and optionally a `status` and a `source`. They show as KPI tiles under the answer. Every number in the data is finite and under 10<sup>15</sup> |
| `insights` | Up to three, each a claim (`text`), its `evidence`, its `comparison`, the `so` line, and its `source`. Only the first may carry a `chart`, which is a stacked bar with bar labels of up to 16 characters and up to six segment labels |
| `actions` | The ranked next steps. Each has a `rank`, a `verb` and an `object` ("Send" "first messages to the 3"), an `owner`, a `due` date, the `effect` it should have, the `job` that does it, its `cost`, and its `source` |
| `decisions` | What the reader must approve, kept apart from the actions. Each has its `text`, the `approver`, a `by` date when there is a deadline, what happens `then`, and its `cost`. Empty when nothing needs approval |
| `evidence` | Other evidence lines, each with its `source` and a link when there is one. Posts and creators go in `sections` |
| `gaps` | Up to three lines of what is missing, each "{gap}: {what connecting it would add}". Empty on a page shared outside the team |
| `confidence` | How sure the page is: `level` (`high`, `medium`, or `low`) and `why`, in one line |
| `sources` | The numbered sources the method lists |
| `method` | Optional. The scoring `weights`, adding up to 100, and short `notes` on how it was worked out |
| `drafts` | Optional. What Atlas can draft next, each with what it `waitsOn` |
| `sections` | The typed sections a template adds (below) |
| `order` | A Shortlist of creators only, and then required. The neutral key its cards are in, as the person chose it: name, follower count, date added, or the order the list came in ("Follower count, high to low"). Never a fit, match, or any computed score |
| `theme` | Optional. A saved brand theme's token rules (`css`) and its fonts link (`fontsHref`), from `theme.md` |
| `live` | Optional, Dashboard and Plan only. The page's live parts and the capability declaration they need (section 8) |
| `footer` | When the numbers were read (`updated`), one `freshness` entry per cited account, any `notes`, and the `source` line word for word as `artifact-standard.md` sets it for this page |

**Source labels.** Every figure, insight, action, and evidence line names where it came from:
`Atlas`, `Brand memory`, `Web`, `You` (what the person said in this session), `Our read` (a
judgment the page makes from the evidence), or a connected tool by the name the reader knows, which
must also be in `scope.tools`.

**Costs.** A cost has a `kind` (`money`, `none`, `unpriced`, `team`, or `reader`) and the `line`
the page shows, written as `recommendations.md` sets it. A monthly cost adds `period: "month"`. A
cost that cannot be priced adds the `missing` figure and its `holder`, both shown in the line.

**Jobs.** `job` names the /aspire job that does the step: one of the brand snapshot report's jobs
(`connect-channels`, `account-review`, `creator-discovery`, `creator-vetting`, `creator-brief`,
`creator-outreach`, `content-sourcing`, `ad-reuse`, `brand-safety`, `weekly-report`), or an agent
by its name without the `atlas-` prefix. The page shows it in plain words.

**Typed sections.** Each template needs some and allows others (section 4).

| Section | What it holds | Block |
| ------- | ------------- | ----- |
| `kpis` | Up to twelve more KPI tiles, shape as `figures` | 3.24 |
| `creators` | Each creator's account, profile link, a `summary` of what the evidence shows (facts, no call), the brand's saved `criteria` (each a `label` in the brand's words, `status` `met`, `not-met`, or `no-data`, the `value` Atlas holds, and its `source`), the `redLines` its own posts hit (each the red `line`, the post's `href`, and a `note` of what the post shows), up to twelve `stats`, an optional neutral `group` the person chose (shown as a chip), the `decision` a person recorded (`text`, `by`, `at`; never filled by the agent), and its filter values (`tags`, section 8). The creator card's own parts are optional: the profile picture (`image`, embedded per `creator-card.md`, **Images**), up to twelve labelled `details` (notes, contact route, fee), and up to three post `thumbs`. No field scores, ranks, or calls the creator | 3.7 |
| `posts` | Each post's link, account, time, `metrics` it shows, `missing` metrics with the reason, its views against the usual, a `why` line, an optional quote, and its filter values (`tags`, section 8). A ranked post adds its `badge` (F1), its `score` out of 100, its `group` (shown as a heading over the posts in it), and up to three `checks`, one per insight in their order: `ok` where it meets it, `warn` with the fix where it misses | 3.8 |
| `verdict` | The `call`, its `status`, the `reason`, and the `checks` behind it | 3.25 |
| `steps` | Dated plan steps: `when`, `what`, and `who` | 3.17 |
| `storyboards` | One `cut` per ad: its `title`, the post it is cut from (`account`, `href`, one of `posts`), its `badge`, its `length` in seconds, whether a frame scan confirmed the timecodes (`scanned`), a `meta` line, its `beats` (each a `name`, `time`, `seconds`, one line of `text`, and a real frame `image` with its `alt`, an `insert` naming where the footage comes from, or neither for "No frame at this time"; the last may be the `end` card), and its edit `notes`. Optionally the beat `structure` every cut shares and the `specs` they share, shown once above the cuts | 3.9 |
| `tests` | The test plan: how long each test `runs`, one row per test (its `name`, the one `variable`, the `cuts` in it, the `measure`, the `hypothesis`, and the `scale`, `fix`, and `stop` rules), and each measure defined once in `measures` | 3.15 |

The repository keeps one complete example data file per template in
`scripts/fixtures/page-templates/`.

## 3. Rules beyond the shape

The fill script checks these after the shape. Each problem it prints names its rule.

- `template-sections`: the typed sections the template needs are there, and none it does not allow.
- `length`: a Readout sets `length`; no other template does.
- `order`: a Shortlist of creators states its `order`, and no other page does.
- `order-neutral`: the order names none of the judged words in `glossary.md`, section 3 (a score, fit, match, rank, rating, grade, tier, a band other than a follower band, alignment, priority, a pick, "best" or "top", "outperforms", "book" first or now, a recommendation, or a call).
- `person-verdict`: no reader text uses a pattern in `glossary.md`, section 3 (a score, rank, tier, or call on a person), a creator's `group`, `summary`, `tags`, and stat values use none of its judged words, a stat's label none of its stat names (a stat is never named a score, fit, match, rank, rating, tier, alignment, or priority), and a criterion's label, the brand's own saved words, is read by the patterns only, nor does any sentence of the `takeaway`, an insight, or a decision that names a creator's @handle (a handle that owns the content judged, "@a's build video", names the content, not the creator). A creator's `decision` holds only what the person who decided said.
- `creator-evidence`: every creator on a Shortlist carries its evidence: the brand's `criteria`, or, for a read with no criteria (a camera screen), its measured `stats`.
- `creator-weights`: a page with creators carries no scoring `weights`.
- `action-ranks`: ranks are unique and ascending.
- `source-label`: every source is one of the labels above, and a creator's `stats` never cite `Our read`: a stat is a figure Atlas, the Web, or a tool measured, and a read of a person is a verdict (a fee estimate goes in `details`).
- `dates`: every date is a real date, `footer.updated` a real date and time.
- `post-metrics`: a metric is shown or missing, never both.
- `storyboard`: a cut's beats add up to its length; the post it is cut from is one of `sections.posts`, whose card shows its metrics, and the cut names that post's account; a beat holds a frame or an insert, never both; a frame has its `alt`; only the last beat is the end card.
- `post-checks`: a ranked post (one with a `badge` or a `score`) and any post that carries `checks` has one check per insight, in the insights' order.
- `test-measures`: every test's measure is defined in `sections.tests.measures`.
- `one-chart`: only the first insight carries a chart.
- `chart-series`: a chart has at most six segment labels, so each keeps its own color.
- `method-weights`: the weights add up to 100.
- `scope-accounts`: every creator and post account is in `scope.accounts`.
- `question`: a page that cites posts gives its question code, which sets the metrics each post needs (`SKILL.md`, section 8).
- `cost`: a cost that cannot be priced names the missing figure and who has it, both in its line.
- `freshness`: one entry for every cited account and none for any other, each with a fetch or a change date.
- `shared-page`: a page whose source line says "Shared with" lists no gaps and no freshness notes. It still shows its confidence.
- `banned-phrase`: no phrase on the banned-phrase list (`glossary.md`, section 2) in any field the reader sees.
- `no-internal-names`: no Atlas tool name (the page check's list, alone or inside a prefixed name) or record id in any field the reader sees, `scope.tools` included.
- `page-size`: the page's images are at most 8,000,000 characters of data URIs and the printed page at most
  10,000,000, the budgets in `creator-card.md`, **Images**, **Budgets**; the message gives that section's cut order.
- `theme`: the theme holds token rules only: custom-property declarations in plain or `@media` rules, with no `<`, backslash, `url(` or `image-set(`.
- `live-parts`: `live` holds at least one part, and only parts the template allows (section 8).
- `live-capabilities`: `live.capabilities` declares what each part needs. For a `team` part, the `db` rules let only Editors read and write `team`, and no rule under it opens either wider. For an `approvals` part, the `{collection}` rule lets Editors read (`read` at `admin` or below, so each reads their own decision back and the owner reads them all) and only the owner (or nobody, `self`) write, and `{collection}/{self}` lets each Editor (`admin`) write their own. A form with a private field keeps `{collection}` from every viewer: read at `interact` or above.
- `live-team`: the team part has a tile or a table. A tile reads a document under `team` (an even number of segments); a table reads a document's list field or a collection under `team` (an odd number). No path has more than 16 segments, and none of its words shows an amount written with a currency.
- `live-form`: field keys and row ids are unique, no key is `updatedAt` or `updatedBy`, a select field has options and its values are among them, a date is a real day (`YYYY-MM-DD`), and a private field starts with no value.
- `live-collection`: the form and approvals each use their own collection, and neither uses `team` or `data`.
- `live-filters`: only the filtered cards carry `tags`, each on a facet the filters name, no facet is keyed `q`, and the page has those cards.
- `live-approvals`: item ids are unique, question ids are unique within an item, and a held item asks no questions.

## 4. The six templates

Every template keeps one order: the question and the answer, the insights, the actions, the
decisions, the evidence, how it was worked out, the gaps and confidence, and what Atlas can draft
next, then the source line. The mark sits at the top right, as `artifact-standard.md`, section 1,
sets it. A typed section takes its place in that order: KPI tiles and the verdict badge go under the
answer, plan steps follow the actions, and creators and posts are the evidence.

| Template | For | Needs | Also allows | Live parts |
| -------- | --- | ----- | ----------- | ---------- |
| Readout | What happened in a period and what to do about it | Nothing beyond the parts | `kpis`, `posts` | None |
| Shortlist | Creators, each with the evidence against the brand's saved criteria for a person to decide on; or ranked posts, each with a verdict on the post | `creators` or `posts` | `kpis`, `storyboards`, `tests` | None |
| Verdict | One piece of work or one post, judged; never a person | `verdict` | `posts` | None |
| Profile | One creator in full | Exactly one of `creators` | `kpis`, `posts` | None |
| Plan | Dated steps toward one goal | `steps` | `creators`, `kpis` | `team` |
| Dashboard | A standing page that tracks a program, its money, or its content | `kpis` | `creators`, `posts`, `steps` | `team`, `form`, `filters`, `approvals` |

A Shortlist of creators shows every creator reviewed as a card, in the `order` the person chose,
said above the cards. It never scores, ranks, tiers, or calls a creator, flags one, or groups
them by a call: the plugin directory refuses a page that scores, ranks, or flags a named person
for a decision about them. Each card shows the evidence instead: each of the brand's saved
criteria as Met, Not met, or No data, with what Atlas holds and its source; each of the brand's red lines
one of the creator's own posts hits, with the post; and the decision a person recorded, if any.
The decision is the person's: the page names it in `decisions`, and the agent never fills a
creator's `decision`. The same holds for every page about people: applicants, roster members,
affiliates. Posts are content, so a post may be ranked and judged against its brief, and ranked
posts show under their own `group` headings, in the order the groups first appear. A Shortlist of posts to run as ads (ad reuse, P1) adds a storyboard
per recommended ad and the test plan after the posts, so the reader sees the picks, how to cut
them, and how to test them in that order.

## 5. Length budgets

A screen is 1280 by 800 pixels. `page-templates.json` holds each budget as data. A budget covers
the argument: the page from the top to the end of its decisions. The evidence and everything after
it sit below and are not counted. The page check estimates the height and fails a page over its
budget (R10; `rubric.md`, section 4). The budget caps the page; it does not loosen R10's first
screen. A page or section for a VP or budget owner, and a flow whose reference sets one screen (the
Readout's Leadership lens, the competitive brief), still fits its argument on the first screen.

| Template | Budget |
| -------- | ------ |
| Readout | Two screens, daily or weekly. The head, the scope and the first insight take most of a screen, so a daily readout cannot fit one |
| Profile | Two screens |
| Verdict | Two screens |
| Shortlist | As long as its creators and posts |
| Plan | As long as its actions and steps |
| Dashboard | As long as its tiles, creators, posts, and steps |

## 6. Which agent uses which template

| Template | Agents |
| -------- | ------ |
| Readout | daily-insights-report, weekly-insights-report, market-signal, quarterly-signal, profile-analyst |
| Shortlist | creator-discovery, creator-vetting, ad-reuse, camera-screen |
| Verdict | content-review, post-analysis, quality-review |
| Profile | creator-profile |
| Plan | creator-brief, shops, creator-outreach, creator-negotiation, cas-creative-review |
| Dashboard | program-dashboard, program-ledger, deliverable-tracker, roster-manager, affiliate-manager, campaign-orchestrator, content-library, content-sourcing, product-fulfillment |

The PPA pitch uses no template: its page is a deck with a fixed set of eleven slides
(`ppa-pitch.md`). An agent's own reference still wins where it sets a layout the template does not
cover, as `SKILL.md`, section 1, says.

Product truth uses no template either: it publishes no page, and the CAS pitch shows its result
on the pitch's claims slide.
The CAS pitch uses no template either: its plan pass publishes nothing, and its page is a deck.

## 7. Fitting a flow's page into the data

A flow that renders through a template keeps its own rules for what to read, what to compute, and
what each part says. Its reference maps those onto the fields in section 2 and sets no layout: the
template sets the order, the blocks, the mark, and the source line. Where a flow has more than the
fields hold, it fits the content in this way and never adds HTML to the printed page.

- **The answer states the finding.** `answer` is the conclusion with its number and its
  comparison ("Engagement rate was 4.1%, up 38% on the 28-day median"), never a topic title.
  `title` is the reader's question. A banner a flow used to draw (a repeat window, a sample, a
  stale read) is the first `footer.notes` line and, when it changes the answer, `takeaway`.
- **The question code.** `scope.question` is the launch block's `question`, or the code the flow
  answers for this reader (`orchestration.md`, **3**). A page that cites posts must carry one.
- **Every number has a comparison and a source.** A figure, KPI tile, or stat with no baseline,
  prior period, peer, goal, or own usual to set against it stays off the page. Each insight,
  action, figure, and evidence line carries one of the source labels in section 2.
- **Rank, then cut.** The three strongest findings for the reader are the `insights`. A finding
  that ranks fourth or lower becomes an evidence line, a KPI tile, or a post's `why`, or it goes;
  it is never a fourth insight.
- **One chart.** Only the first insight carries a chart, a stacked bar. A line, scatter,
  timeline, or second chart a flow used to draw becomes that insight's evidence in words ("9
  weeks, the last the highest") or a KPI tile with its comparison.
- **Tables become tiles or lines.** A short table of figures (share of voice per brand, rates per
  metric, verdict counts) becomes `sections.kpis` where the template allows them, or `figures`.
  A table of items (open action items, reviews, competitors, findings) becomes evidence lines,
  one per row, each up to 200 characters with its link. Past ten rows, show nine and count the rest
  in the tenth line.
- **Lenses.** The page renders for the primary lens (`recipient-lens.md`): it picks the answer,
  the insights, and their order. Each other saved lens gets at most one evidence line on the page
  and its bullets in the chat summary and the delivery message. A lens that needs a page of its
  own gets one from its own run.
- **At least one action.** `actions` is never empty. When nothing else is due, the one action is
  the flow's standing next step (the next run, the next review, or publishing the approved work),
  with its owner and date.
- **Red-line hits** (a post that hits one of the brand's red lines, named with the post) that need someone to act are actions, ranked first. Ones that need
  approval are decisions. The rest are evidence lines.
- **Posts and media.** A post the page cites goes in `sections.posts` where the template allows
  it (up to 20), with its metrics, the missing ones and their reason, its `usual`, a one-line
  `why`, and an exact `quote` when the flow quotes it. Embed its image with the **Images** snippet
  in `creator-card.md`, page profile, kind `thumb@96x171` (the post card's box), into `image`. A
  frame still, timeline, or strip a flow used to draw goes, except a storyboard; name the
  timestamps it showed in the post's `why` or an evidence line. On a template that allows no
  posts, link the post from an evidence line.
- **Storyboards and the test plan.** A cut-down a flow recommends is a `sections.storyboards`
  cut, with a real frame for every beat (embedded as the post's image is, kind `thumb@132x235`), an
  insert tile where the post has no footage, and `scanned` false until a 1-second frame scan
  confirms every timecode. A page that recommends paid spend carries `sections.tests` where the
  template allows it. A cut list goes in evidence lines, one cut each, and rights in evidence lines,
  one candidate each with its expiry.
- **Paid label wording.** Follow `post-kinds.md`. The template has no `data-own` mark, so on a
  page its check reads (O1, O2, O3, I6, or with mention evidence) no field says "organic" or
  "unpaid" of posts beside a handle, the brand's own included: say "{brand}'s own posts", and
  "paid label" or "no paid label" for anyone else's.
- **Gaps.** The three that most change what the reader can conclude go in `gaps`, each "{gap}:
  {what connecting it would add}". The rest go in the chat summary.
- **Lists past their limit.** The fill refuses a list over its cap, so a flow never relies on
  spilling into another list:
  - `actions` (12): past twelve, the twelfth counts the rest ("Fix the other 6 findings, listed in
    the chat summary").
  - `sections.verdict.checks` (12): past twelve, keep the eleven worst rows and count the rest
    by status in the twelfth ("8 more: 5 pass, 3 not checked").
  - `method.notes` (6): the method's own notes come first; anything past six is counted in the
    sixth ("and 7 more brands on screen, listed in the chat summary").
  - Long text: `effect`, `decision.text`, and `then` hold 140 characters. A list (a cut list, a set
    of tiers) goes in evidence lines, one item each, and the field keeps a short summary.
- **Theme.** A saved theme goes in `theme`: the `:root` and `@media` token rules from `theme.md`,
  **Page tokens**, without the `<style>` tags, as `css`, and `fonts.href` as `fontsHref`.
- **The footer.** `updated` is the shell clock's UTC time; one `freshness` entry per cited
  account; `notes` holds the images-are-a-snapshot line when the page embeds images; `source` is
  the source line word for word.

**In chat,** each insight in the summary ends with "Based on: {its source labels}", the same
labels its page data carries ("Based on: Atlas, Brand memory").

## 8. Live parts

A standing page sometimes does more than show: it keeps amounts from everyone but Editors, takes
the team's entries, filters its cards, takes an Editor's approval, saves a file, or keeps each
viewer's own done marks. Those are live parts. The
fill script prints each one with a fallback that reads right with no runtime, plus one script that
lights the parts up when the page's capabilities answer (`artifact-capabilities`). The agent writes
no script and no HTML for them.

`live` holds the parts and `capabilities`, the declaration the page is published with, exactly as
passed to the Artifact tool. The fill checks that each part's needs are declared, and
`--capabilities` prints the declaration back. Write the page data documents the parts read right
after the publish, in one batch, as the flow's reference says.

| Part | What it does | Needs | Placed | Fallback |
| ---- | ------------ | ----- | ------ | -------- |
| `team` | Values only Editors read: `tiles` (a `label`, the `doc` under `team` and the `field` in it, a `comparison` in words, optionally a `vsField` shown after it, and a `source`) and `tables` (a `title`; the `doc` and the `field` holding a list of rows, or a `collection` with one row per document; and up to six `columns`, each a `label` and a `field`). A table can also take a `sort`, `filter` columns, and `rows` everyone sees with `shared` columns: see the notes under this table | `db`, with a rule that lets only Editors (`admin` or `owner`) read and write `team` | Under the answer | "Team view", or `team.fallback`, in place of each value |
| `form` | A form the team fills in: `fields` (`text`, `select` with `options`, or `date`; `private` for a value the printed page must not hold) and one row per item (`id`, `label`, and the `values` it starts with). Each change saves to `{collection}/{row id}` with `updatedBy` and `updatedAt`, one write at a time per row. Who may type is the collection's write level in the declaration: the owner, Editors, or Contributors and up, never `self` | `db` and `user` | After the decisions | The values as labels. Viewers who cannot write keep the labels |
| `filters` | Filters over the `creators` or `posts` cards (`target`): one select per facet, and a text box when `search` is true. Each card's values are its `tags`. The address hash keeps the filters | Nothing: it runs on the page's own data | Above the cards | Every card shows |
| `approvals` | Items an Editor decides: Approve, Not now, Do this in a session, or Ask for changes (with the typed changes), with the item's `questions` answered. Each decision saves to `{collection}/{their id}/actions/{item id}` with `verdict`, `fingerprint`, `answers`, `changes` for Ask for changes, and `updatedAt`. A `held` item shows why it needs a session and has no controls | `db` and `user` | After the decisions | The items, their questions and controls switched off |
| `download` | A button that saves a CSV file built in the browser from rows only Editors read: a `label`, a `filename` ending in `.csv`, the rows (a `collection`, or a `doc` and its `field`, under `team`, with an optional `sort`), and up to 20 `columns`, each a `header` and the `field` it reads. The file is never part of the page. On the Dashboard template only | `db` with the `team` rule, `user`, and `"downloads": true` | Under the team part | The button switched off, with a line saying Editors save the file once the page has loaded. Hidden for every viewer the page does not know to be an Editor |
| `done` | A "Done" box on each item of the `lists` it names (`actions`, `decisions`) that carries an `id`. A mark is the viewer's own, saved to `data/users/{their id}/done` as `items.{id}`, and nobody else sees it. On the Dashboard template only | `db` and `user`, with the rule `{"path": "data/users/{self}", "write": "interact"}` | On the items themselves | The lists with no boxes |

- **Amounts stay in page data.** Every viewer sees a team part's words, so a label, comparison or
  column carries no amount; the fill refuses one written with a currency (`live-team`), and a bare figure is the agent's to keep out. The amounts go in the `team`
  documents.
- **A table everyone sees, with cells only Editors read.** Give the table `rows` (up to 200, each
  an `id` and the `values` of its shared columns) and mark those columns `shared`. The rows print in
  the page in the order written. The other columns show the fallback until an Editor's read fills
  them from `{collection}/{row id}`, the document with the same id as the row. A table with `rows`
  needs a `collection`, at least one shared column and one that is not. A shared cell is page text
  every viewer reads, so it holds no money: the fill refuses a shared column on a money field
  (`amount`, `cost`, `paid` and the like), a shared value with a currency, and a shared value that
  is only a figure ("1,200"). A count says what it counts ("3 posts"); a date is fine.
- **Sort and filters on a team table.** `sort` (a `field` and `dir`, `asc` or `desc`) orders a
  collection's documents by one top-level field, so store a sortable copy (an ISO date, a number)
  beside the words the page shows. Documents without the field come last. A list in a `doc` and a table's own `rows` keep the order they
  were written in, and the fill refuses a `sort` on them. Up to three columns take `filter: true`:
  each gets a select of the values on the page, shown when the column holds two or more, with a
  count of the rows showing. A filter on a shared column works for every viewer; one on an
  Editor-only column appears once an Editor's values load.
- **The download's file.** The file holds exactly the `columns`, in order, with the `header`s as
  its first line: an import format, so the fill does not check its words as page text. A number is
  written as stored, so keep the file's rows apart from the words the page shows: a number for the
  amount (`1200`, with its currency in a column of its own) where the page's document holds
  "USD 1,200". Text a spreadsheet could run as a formula is written with
  a leading `'`. The download needs the same Editor-only `team` rule as the team part, the button's
  label carries no amount, and the runtime asks the viewer before it saves.
- **Done marks are private and change nothing.** An `id` is a stable name for the thing to do (a
  line id, a creator and a reason), the same on every run for as long as the item stays, so a mark
  survives a republish. It has no dot (write a handle's dot as `_`), ids are unique across both
  lists, and only items in a named list carry one. An item that is on every run, such as "the
  next update", carries none: its mark would never clear.
  A mark hides nothing and tells no run anything: the item leaves the list when a later run finds
  it handled. The viewer's document holds only the marks of items on the page, so a mark is
  dropped when its viewer opens the page without the item, and an item that comes back later
  starts unmarked. Contributors and Editors can keep marks; a Viewer's box switches off on the first
  try, with a line that says why. The platform keeps each viewer's `data/users` subtree from everyone else, the owner included,
  whatever the root rule says; only a rule at `data` or `data/users` would open it, so the fill
  refuses both.
- **Paths.** A document path has an even number of segments (`team/spend`) and a collection path
  an odd number (`team/ledger/lines`). Amounts in `team` documents are stored as the words the page
  shows, with their currency ("USD 21,400"); a bare number shows with digit grouping and no unit.
- **Form values are page text.** A row's `values` print into the page, and every viewer can read
  them. An address or contact detail is a `private` field: the fill refuses a starting value for it,
  and it shows only from the row's document to viewers the rules let read it.
- **A decision's place says who made it.** Approvals save under the deciding Editor's own id, so
  the declaration gives each Editor write access only to their own `{collection}/{self}` (as
  `orchestrator.md` does), and a later run reads who decided from the path.
- **What the parts do not cover.** One value per form cell (no nested address object, no picker
  that differs per row), exact-match filters (no ranges, multi-value presets or text search on a
  table), no chart or meter drawn from team values (they are stored as the words the page shows;
  say the pace in a table's words instead), one download per page and CSV only, done marks on next
  steps and decisions only, no
  required questions (an unanswered question saves empty), and approvals that show the viewer's own
  decision only. A flow that needs one of these keeps its page
  out of the template until a part carries it, or does without it and says in its reference
  what the page does instead.
- **A page with no runtime still reads.** Opened outside Claude, signed out, or by a viewer the
  rules refuse, the page shows the fallbacks and says how to make changes. Values from page data
  are set as text, never as markup.

