---
name: page-standard
description: >
  Shared skill for Aspire Atlas agents: the skeleton every published page follows (who it is
  for and what it covers, the answer first, up to three insights, ranked next steps, decisions
  kept apart, real evidence, how it was worked out, what is missing, what Atlas can draft next),
  the reader and evidence rules, the metrics each kind of question requires and where each is
  missing per network, the one data freshness rule for every page and chat reply, the four
  like-for-like checks on every comparison, the self-check against the reader standard (R1 to
  R15), and the English read and the rendered UX review every page gets before it is published. Agents load it before they build a page. It is not a command.
user-invocable: false
metadata:
  author: Aspire
---

# Page standard: the skeleton and the self-check

Every page an Atlas agent publishes holds the nine parts below, carries the metrics its kind of
question requires (section 8), says how fresh its data is (section 9), and is checked against R1
to R15 before it goes out. The checks are defined once, in
`${CLAUDE_PLUGIN_ROOT}/skills/aspire/references/reader-standard.md`; the quality review runs the
same ones on a finished page. Read that file with this one. The parts are fixed. The look is not:
a creator profile and a rights log should look different. Decide what
this question and this reader need first, then fit the nine parts to it.

This skill sets what a page says. `skills/aspire/references/artifact-standard.md` sets the mark
and the source line, `skills/aspire/references/recipient-lens.md` sets the reader, and
`skills/aspire/references/theme.md` sets the colors and type, `blocks.md` in this folder holds
the parts pages are built from, `templates.md` the six page templates a flow may fill from, `page-check.md` the self-check
script, `rubric.md` what each scripted check means and how to fix a failure, `glossary.md` the words every page uses and the phrases none does, `comparisons.md` the four checks on every comparison, `recommendations.md` what every recommendation costs and the trend to watch, `explanations.md` the evidence behind every explanation and how outside evidence is saved, `page-file.md` the page saved as a file, `english-read.md` and `ux-review.md` the two reviews before publishing, `follow-up.md` what a repeat run's page leads with, `packet.md` what each field of the result packet holds, and `examples.md` lists the evidence each
approved example sets, by question code. **The flow's own reference wins**
wherever it sets a rule: its layout, what its page leaves out, who sees money, and the form its
evidence takes. This skill fills in what the reference leaves open. One exception: a reference
may ask Atlas for more metrics than section 8's row, never fewer.

## Contents

- [1. The skeleton](#1-the-skeleton)
- [2. Reader rules](#2-reader-rules)
- [3. Evidence standards](#3-evidence-standards)
- [4. Build loop](#4-build-loop)
- [5. Markup and the scripted checks (R1 to R7, R10, R11, R13 to R15)](#5-markup-and-the-scripted-checks-r1-to-r7-r10-r11-r13-to-r15)
- [6. How each check is judged](#6-how-each-check-is-judged)
- [7. The page check in the result](#7-the-page-check-in-the-result)
- [8. Required metrics, by kind of question](#8-required-metrics-by-kind-of-question)
- [9. Data freshness](#9-data-freshness)

## 1. The skeleton

| # | Part | What it holds | Check |
| - | ---- | ------------- | ----- |
| 1 | Who it is for and what it covers | The reader, the brand, the date range, and each platform with its post count. On a team page, a platform with no data is named as not covered. The method section repeats the platform counts. | R1, R2 |
| 2 | Lead with the answer | The headline is the conclusion, written last, from the decision. Never a topic title ("Creator performance overview" fails; "49 creators reviewed against your 4 criteria; your decision is due Nov 4." passes). | R3 |
| 3 | Up to three insights | Each is a claim, the evidence, the comparison (last period, peers, a goal, the account's own baseline), then a "So:" line with the action. Hedges go in the "So:" line, never in the claim. The headline insight gets one chart; a flow's reference may give each insight its own. Every comparison passes the four like-for-like checks (`comparisons.md`). A finding that could help or hurt the brand is a trend to watch, with both readings (`recommendations.md`). | R4, R5, R15 |
| 4 | Ranked next steps | Each says what to do, who does it, by when, what it should change, and what it costs (`recommendations.md`). | R5 |
| 5 | Decisions kept apart | What the reader must approve, in its own section, each with its deadline when it has one and its cost. When nothing does, the section says "Nothing needs approval." | R6, R5 |
| 6 | Real evidence | Real posts and creators from this run, linked, with thumbnails or timestamps, below the argument. | R7 |
| 7 | How it was worked out | The scoring weights for content and the reasoning behind every recommendation, and the platform counts again. | R8, R2 |
| 8 | What is missing | Team pages only. Missing data and what connecting it would add ("Paid results need a connected Meta ad account"). | R9 |
| 9 | What Atlas can draft next | The drafts Atlas can make next, for example outreach to the creators the reader picked, offers, discount codes. Nothing is sent without approval. | Judged (`draftNext`) |

**Every page reports its open items, and a repeat run leads with what changed.** On every run, first runs included, the result's `openItems` (`orchestration.md`, **6**) lists every decision in part 5 and every next step in part 4 as the page words them, each with `kind`, `owner`, `due`, `cost` (`recommendations.md`), `status` `open`, and `opened` (today's date for a new item); the main thread keeps them so the next run can follow up. When the launch block's `since` is not `null`, the page repeats a question asked before: part 2 leads with what changed since that run, and the items carried over sit first in parts 5 and 4. Follow `follow-up.md` in this folder.

A part that applies but has nothing to show says so in one line ("Nothing needs approval", "No
insights this run: 3 posts is too few to compare"). A part does not apply, and is reported `n/a` with its reason, when:

- **The reader standard or the quality review marks its check N/A for this kind of page**
  (`reader-standard.md`; `quality-review.md`, section 3). For example: R2 on a page about one
  post, one creator, or one account on one network, or with no social data at all; R3 and R4's
  three-insight cap on a tracker with no single question.
- **The page is shared outside the team.** A page that carries the shared audience line
  (`artifact-standard.md`, section 2: a client, a creator, or the public) says nothing about what
  Atlas could not read. Leave part 8 out, list only the platforms the page has data for, and name
  no platform as not covered. Put those gaps in the page check's `gaps` for the main thread to tell the requester.
- **The flow's reference fixes the layout or leaves the section out.** The PPA deck's slide order,
  the org dashboard's header, the order form, and the creator profile's rule against empty
  sections all stand. Place a part where the reference allows; where it has no place, the part is
  `n/a` with the reason "the {flow} layout".

**Money stays where the flow keeps it.** A flow that keeps amounts out of the page's own HTML (the
program ledger, the program dashboard, negotiation) keeps them there. The headline and insights
state the point without the figure, or point to the team view.

Two checks cover the whole page:

- **Plain language (R11).** No tool, agent, or system names, and none of the words
  `reader-standard.md` lists for R11. Say what was done ("Atlas compared 412 Instagram posts"), never who or what did it.
- **Built for this question (R12).** The sections and visuals come from what this question and
  this reader need. A launch timeline on a one-creator profile fails.

## 2. Reader rules

- **A VP or budget owner reads it** (the primary `recipient` is `leadership`, or the page is
  addressed to a VP or budget owner): split the page. The answer, the decisions, and the next
  steps sit on the first screen. The method, all the evidence, and the options left out go below,
  so the person who prepared it can back it up if asked. "Prepared by {preparedBy}" sits at the
  top, with the `preparedBy` the main thread passed, or "{organization} team" when it passed none;
  the person who sends it on can edit the line. A VP page that opens with the method fails R10.
- **A client reads it** (the page carries the shared audience line and its audience is the brand
  as a client of the team that prepared it): build the client version. No revision history, no
  "was 5, now 12", no named rejects, and the brand's own colors and type from `theme.md`. The
  `brand` lens in `recipient-lens.md` (the brand's own safety and approval team) is not a client
  reader. A flow that sets its own client view (the CAS campaign page) keeps it.
- **Any other reader:** the "Prepared for" chip from `recipient-lens.md` and the order the lens sets.

## 3. Evidence standards

Where the flow's reference sets the form of its evidence (ad reuse's cut lengths and timing,
creator vetting's criteria and check order), follow the reference. Otherwise:

- **Ad cut-downs.** A storyboard per ad: a real still for every beat, timecodes, a one-line
  description, a duration strip, and edit notes. When the flow sets no cut length, use five beats:
  hook 0 to 3s, brand 3 to 6s, build 6 to 9s, reveal 9 to 12s, end card +3s. Every timecode the
  page shows is a draft until a 1-second frame scan confirms it (`quality-review.md`, 4.15).
- **Any page that recommends paid spend.** A test plan: one variable per test, a hypothesis, and
  the Scale, Fix, or Stop rule for each.
- **Pages about people** (creators, applicants, members, affiliates): evidence, no verdicts. No
  score, rank, tier, call, or flag on a named person. Show each saved criterion as Met, Not met,
  or No data with its source, each brand red line their posts hit, and any decision
  a person recorded; the decision is the reader's. Order by a key the reader chose (name, follower
  count, date added). Say when the list comes up short; never pad it.

## 4. Build loop

0. **Name the metrics the page will be judged on.** The run's first message to the person names
   the required metrics from the question's row in section 8 and asks whether anything else
   matters ("I'll judge each post on views, likes, comments, shares, saves, and engagement per
   1,000 views. Anything else that matters?"). The main thread asks it in the setup reply
   (`${CLAUDE_PLUGIN_ROOT}/skills/aspire/references/orchestration.md`, **2**); an agent that asks
   its own questions asks it first. An extra metric the person names joins the row for this run.
   An unattended run asks nothing and lists the metrics in the method. **0b. The storyline:** do
   what the launch block's `storyline.pass` asks (`orchestration.md`, **5**), per `storyline.md` here.
1. **List the evidence the approved example sets** for the launch block's `question`, from
   `${CLAUDE_PLUGIN_ROOT}/skills/page-standard/examples.md` (storyboards, test plan, cards with
   thumbnails), when this flow is the one that file's row names as building the page. A flow that
   only feeds another (discovery feeding vetting for I1) skips this step. Read every example the
   launch block's `examples` lists and list the evidence, per `examples.md` steps 1 and 2. Match the
   evidence, never copy the sections or the layout. A code with no example, or a launch with no
   `question`, skips this step.
2. **Check freshness, then refresh** (section 9). Read the freshness of every account the page
   will cite, work out which are behind their pace, and refresh as section 9.5 says. When the page
   shows creators' posts or figures derived from them (latest posts, median views, engagement),
   also refresh the final shortlist, unless the flow's reference rules out lookups (the content
   library reads only what Atlas holds, in every mode). Include only the final shortlist the page
   will show, never a search result or a candidate pool, and only creators the run already
   confirmed Atlas holds (a `found` item from `lookup_creators`, or an account `search_creators`
   returned), so the call starts no discovery. Refresh the way section 9.6 says, then re-run the
   flow's own searches. Compute every post-derived figure over the flow's own window (its days or
   post count), never over only the 10 recent posts a `lookup_creators` re-read carries. Skip any
   creator already refreshed in this run, and any whose 9.5 offer was declined or is still waiting
   for an answer (`${CLAUDE_PLUGIN_ROOT}/skills/aspire/references/account-resolution.md`). Scheduled
   runs make this refresh too, except in a flow that rules out lookups.

   **2a. Count the metrics before building**, after any refresh in step 2, since a refresh can fill
   a gap. Take the posts the page will cite and count how many carry each required metric of the row
   (section 8), leaving out a gap the network table (`network-metrics.md`) marks as one the network
   never fills for this kind of post (an Instagram image's views, YouTube saves, shares and saves on
   a creator's account that is not connected). When under half the cited posts carry a metric, stop
   before drafting and check in: name the metric, the count, and why it is missing, with the reason
   picked as the network table says. For an account that is not connected: "Saves: 3 of 24 posts. Instagram
   shows saves only for accounts connected to Atlas, and @brightsidetoys is not connected." For a
   connected one: "Saves: 2 of 9 posts. @brightsidetoys is connected, but Atlas has no save count
   for the other 7." Ask with `AskUserQuestion` when the run asks its own questions; otherwise
   return it in the result's `questions` (`orchestration.md`, **6**) and build nothing. Options:
   "Build with the gaps noted (Recommended)", the fix when there is one ("Connect the account
   first" only when it is not connected, "Refresh the posts first"), and "Change the scope". An
   unattended run builds with the gaps noted and lists the metric in the page's "what is missing" part.
3. **Draft the page** for this question and this reader, from the blocks in
   `${CLAUDE_PLUGIN_ROOT}/skills/page-standard/blocks.md`. They already carry the markup in
   section 5. The blocks set what each part holds and the order of its evidence; the flow's
   reference and this reader set the layout. Add the print block with the page's title as
   `${CLAUDE_PLUGIN_ROOT}/skills/aspire/references/artifact-standard.md`, section 6, sets, so the page saves to PDF
   in the light theme with a footer on every page.
   **3a. Like for like.** As you write each comparison (two groups, two periods, or two brands side by side, or a share), run the four checks in `comparisons.md` in this folder (same kind, every mention counted, enough posts, share against size). One that fails a check and stays says which, in one line.
   **3b. Explanations.** Before you write why something happened (a sales spike, a top seller, a drop), run the wider search in `explanations.md` and save outside evidence that can disappear as it is read.
   **3c. Recommendations.** As you write each decision, next step, and recommendation, end it with its cost line; write a finding that could help or hurt the brand as a trend to watch. Both rules are in `recommendations.md`.
4. **Self-check R1 to R15.** Run the script in section 5 for what it covers, and judge the rest against `reader-standard.md`, including the parts of R3, R4, R5, R7 and R10 the script leaves to judgment (`rubric.md`, section 1). Fix every fail you can and check again. **4b.** The English read by a separate reviewer: follow `english-read.md` in this folder. **4c.** The rendered UX review, on the same draft: follow `ux-review.md`.
5. **Publish** in the publish pass (steps 4b and 4c), and only once the page check, run again on the final page, fails nothing. Fix a `fail` as `rubric.md` says and run it again. In an interactive run, one you cannot fix holds the page: save it as a file (`page-file.md`), hold the Atlas writes and deliveries as the draft pass does, and set the page check's `held` to `true` with the fails in `stillFailing` (section 7). The main thread asks whether to fix it first or publish it as it is, and relaunches with `pageCheck.personFix` (apply it, then check again) or `pageCheck.publishFailing` `true` (publish and report the fails). A scheduled run publishes and runs its writes and deliveries, names each failing check in `stillFailing` and `gaps`, and says so in one line of its delivery message, as for an open UX Must. An open UX Must also holds an interactive publish (`ux-review.md`).
   With no Artifact tool, save the page as a file (`page-file.md`). Never skip the page.

Write the headline last. Draft every other part, then write the headline from the decision the page supports.

## 5. Markup and the scripted checks (R1 to R7, R10, R11, R13 to R15)

Mark the parts the script reads. The attributes carry no styling; style the page as the flow and
`theme.md` say.

```html
<!-- Part 1, before the first h2. data-range is the range as the page shows it. data-question is
     the question code the page answers (section 8). -->
<div data-page="scope" data-question="I1" data-reader="the influencer manager" data-brand="Brightside Toys"
     data-range="Aug 1 to Oct 28, 2026" data-accounts="instagram:brightsidetoys tiktok:brightsidetoys">
  For the influencer manager | Brightside Toys | Aug 1 to Oct 28, 2026 |
  <span data-platform="instagram" data-posts="412">Instagram 412 posts</span>,
  <span data-platform="tiktok" data-posts="96">TikTok 96 posts</span>,
  <span data-platform="youtube" data-posts="0">YouTube not covered</span>
</div>

<!-- Part 5: one item per decision; data-by only when the decision has a deadline. Every decision
     and next step is a recommendation with its cost line (recommendations.md). -->
<section data-page="decisions">
  <h2>Decisions for you</h2>
  <p data-decision data-by="2026-11-04" data-recommend data-cost="money">Decide which of the 49 creators to contact, by Nov 4.
    <span data-cost-line>Cost: the fee calculator's fee for each creator you pick, shown on their card.</span></p>
</section>
<!-- ...or: <section data-page="decisions"><h2>Decisions</h2><p>Nothing needs approval.</p></section> -->

<!-- Part 4, never inside the decisions section and never around it. -->
<section data-page="next-steps"><ol><li data-recommend data-cost="none" data-owner="Influencer manager">Influencer manager: send first messages to the creators you picked, by Nov 5. <span data-cost-line>Cost: no spend, time only.</span></li></ol></section>

<!-- Part 7 repeats every data-platform element from the scope, with the same counts. -->
<section data-page="method">...</section>

<!-- Part 6: every cited post carries data-post, the account it is from as data-account, each
     required metric of the page's row as a data-metric, and every one it cannot show in
     data-missing, with the reason shown beside it. -->
<article data-post="https://www.instagram.com/p/EXAMPLE/" data-account="instagram:brightsidetoys"
         data-missing="views: image posts have no view count; engagement: image posts have no view count">
  <a href="https://www.instagram.com/p/EXAMPLE/">@brightsidetoys on Instagram, Oct 24</a>
  <span>Views not available: image posts have no view count</span>
  <span data-metric="likes">Likes 1,920</span> <span data-metric="comments">Comments 88</span>
</article>

<!-- The source line (artifact-standard.md, section 2) opens with one data-fresh entry per account. -->
<footer class="atlas-footnote" data-updated="2026-10-28T14:05Z">
  <p data-freshness>Data freshness: <span data-fresh="instagram:brightsidetoys" data-newest="2026-10-24" data-fetched="2026-10-28">@brightsidetoys on Instagram: newest post Oct 24, last fetched Oct 28</span>;
     <span data-fresh="tiktok:brightsidetoys" data-newest="2026-10-27" data-fetched="2026-10-28">@brightsidetoys on TikTok: newest post Oct 27, last fetched Oct 28</span>.</p>
  <p>Source: ...</p>
</footer>
```

- On a team page, list Instagram, TikTok, and YouTube in the scope every time; one with 0 posts
  says "not covered" with no linked account, else as section 9.3 says ("no posts", or "Atlas has no
  data for {period}"), so a day with no posts still shows three zeros. A shared page (the script
  knows it by an `atlas-footnote` saying "Shared with") lists only the platforms with posts. Show
  the exact count ("1,412 posts"), never a rounded one ("1.4K").
- A check that is N/A for this page (section 1) goes in `data-na` on the scope, for example
  `data-na="R2"` on a ledger or a one-creator profile; the script reports it `n/a`. Only R2, R6,
  and R15 (on a page that compares nothing and states no share) can be N/A; R1 and R11 apply to
  every page, and naming them fails the check. R13 and R14 are `n/a` on their own terms (no
  `data-question` and no cited post; no cited account), never through `data-na`.
- A decisions section with no decision says "Nothing needs approval" (or "No decision needs
  approval"). A `data-by` date is a real date the page also shows. Every decision, every next step, and every other recommendation carries `data-recommend`, `data-cost`, and a `data-cost-line`; a trend to watch carries `data-trend` (`recommendations.md`).
- Mark anything in someone else's words with `blockquote`, `q`, or `data-quoted`: a creator's
  caption or name, and on a review page, the words of the work under review. The plain-language
  check skips it, and it skips handles, hashtags, emails, and links. Never change a creator's real
  name or handle to pass a check.
- A page that draws its sections in script from embedded data (the org dashboard) has nothing the
  script can read. Judge R1 to R7, R10, R11, and R13 to R15 from the data and what the page draws, and
  report `scripted` as `read`.
- Every post the page cites as evidence (a post card, a storyboard, a row in a post table) carries
  `data-post` with its link, and each required metric of the page's row (section 8) on the element
  that shows its number, as `data-metric="views"`. A metric the post cannot show goes in the
  post's `data-missing` as `{metric}: {reason}`, entries joined by `;`, and the same reason is
  shown on the post beside where the number would sit ("Views not available: image posts have no
  view count"). Never show a missing metric as 0; a 0 Atlas read is a real 0. A page that cites
  no post, or answers no code, has no `data-question` and gets R13 `n/a`.
- Every cited post links to itself: the element with `data-post` holds an `<a href>` to the post.
  An explanation carries `data-explain`, its evidence `data-evidence="atlas|site|outside"` (each a
  link, or a link to a saved capture by its `#id`), or a `data-unexplained` line with
  `data-searched`; saved outside evidence carries `data-saved` (`explanations.md`; blocks 3.21 and
  3.22). A page that cites no post and marks no explanation gets R7 `unmarked`: read it for one.
- Every account the page cites carries `data-account="{network}:{handle}"`: each cited post, and
  each creator or account card. A post cited only as mention evidence carries `data-mention`
  instead, and the source line then holds one `data-fresh="mentions"` entry. The scope's
  `data-accounts` lists every subject account whose figures the page shows, totals included, and
  at least the brand's own handles when the scope reports a platform (posts, "no posts" or "no
  data"); a reported platform with no named account fails R14 unless mention evidence on that platform covers it (`blocks.md`, 3.19).
  The source line holds one `data-fresh` entry per account, same value (`blocks.md`, 3.19):
  `data-newest` the newest post's date or `none`, and `data-fetched` the last fetch's date, `none`,
  or `unknown`, or, with no `freshness` on record, `data-changed` ("last changed"). The entry shows
  each date and the platform. A page that cites and reports on no account gets `n/a`.
- A page with no `data-page` markup yet (a flow whose reference does not add it) gets `unmarked` for every check but R11, and a page that marks no comparison (`comparisons.md`) gets it for R15. Judge those by reading.
- A page from a template carries every mark R3, R4, R5's owners, R7's source labels and R10 read. A hand-written page marks each KPI tile's and insight's comparison `data-vs`, each insight's source `data-source` (the label shown), and a step's owner `data-owner` (shown); `rubric.md` lists them.

Run the check on every page before you publish it. Copy the page into a new temporary folder,
extract the script there from `page-check.md` in this folder (never retype it), and run it:

```bash
d=$(mktemp -d) && cp {page.html} "${CLAUDE_PLUGIN_ROOT}/skills/page-standard/glossary.md" "$d/" && awk '/^<!-- page-check -->$/{f=1;next} /^<!-- \/page-check -->$/{f=0} f' "${CLAUDE_PLUGIN_ROOT}/skills/page-standard/page-check.md" | sed '1d;$d' > "$d/page_check.py" && python3 -I "$d/page_check.py" "$d/{page file name}"
```

It reads only the pages named, writes nothing, and prints one JSON line per check and page:
`pass`, `fail`, `n/a`, or `unmarked`. It exits 0 when nothing failed, 1 when a check failed, and 2
when it could not read a page. When Python is not installed, judge the scripted checks by reading and report
`scripted` as `read`.

## 6. How each check is judged

What each check asks is in `${CLAUDE_PLUGIN_ROOT}/skills/aspire/references/reader-standard.md`.
`rubric.md` in this folder says which checks the script runs and which are judged, what each
scripted check fails on and how to fix it, and how sample pages and review pages are checked.

## 7. The page check in the result

Return one `page-check` block per page published, at the end of your output, just before the
audit trail block, which stays last. The audit block's `outputs` line names the same result in
words ("page check: 9 pass, 2 fixed, 1 n/a").

```page-check
{"page": "{link, or the file's path}", "reader": "{primary reader}",
 "checks": {"R1": "pass", "R2": "pass", "R3": "fixed", "R4": "pass", "R5": "fixed", "R6": "pass",
            "R7": "pass", "R8": "pass", "R9": "n/a", "R10": "pass", "R11": "pass", "R12": "pass",
            "R13": "pass", "R14": "pass", "R15": "pass"},
 "comparisons": [{"compare": "kinds", "sides": [{"label": "TikTok Shop posts", "kind": "shop", "posts": 18, "mentions": false}, {"label": "Posts with no paid label", "kind": "no-paid-label", "posts": 212, "mentions": false}], "fails": []}], "explanations": [{"claim": "Top seller @makerjune", "evidence": 2, "searched": ["Instagram, TikTok and YouTube posts, all dates: captions, transcripts, descriptions", "the brand's site"], "saved": 1}], "draftNext": "pass", "stillFailing": [], "gaps": [], "scripted": "ran", "englishRead": {"status": "ran", "must": 1, "should": 0, "nice": 0, "musts": [{"id": "EN1", "applied": true}]}, "uxReview": {"status": "ran", "rendered": true, "...": "as ux-review.md sets it"}}
```

- `checks`: `pass` (passed the first time), `fixed` (failed, fixed before publishing), `fail`
  (still failing at publish), or `n/a` (does not apply to this page, section 1).
- `draftNext`: part 9, judged the same way.
- `held`: `true` when a failing check held the page from publishing (section 4, step 5); left out otherwise.
- `stillFailing`: one entry per `fail`, as "R5 Clear next steps: {why it could not be fixed}".
  Every `n/a` has its reason here too, as "R2 n/a: {reason}".
- `gaps`: on a page shared outside the team, what Atlas could not read, for the main thread to
  tell the requester; on any page a scheduled run published with a failing check, each such check
  (section 4, step 5). Otherwise empty on a team page, whose gaps are on the page.
- `comparisons`: every comparison on the page, as the script's R15 line lists them (`comparisons.md`); written by hand in the same shape when the script did not run; `[]` when the page compares nothing. `explanations`: as the script's R7 line lists them (`explanations.md`, section 5); `[]` when the page explains nothing. `scripted`: `ran`, `read` (no Python, or a page drawn in script), or `unmarked`. `englishRead`: as `english-read.md` sets it. `uxReview`: as `ux-review.md` sets it.

## 8. Required metrics, by kind of question

Views alone cannot show what landed: a post with millions of views and almost no likes, comments,
shares, or saves did not land. So every page carries the metrics its kind of question requires,
every flow asks Atlas for the same fields for the same kind of question, and a missing metric
reads the same way on every page. Find the row by the page's question code
(`${CLAUDE_PLUGIN_ROOT}/skills/aspire/references/orchestration.md`, **3**), the same code the
scope's `data-question` carries. A launch with no `question` takes the code its flow answers for
this reader in that table. A flow's reference may add metrics to its row, never drop one.

The rows set what every cited post carries. Which figure headlines and ranks the page is the
reader's result (`${CLAUDE_PLUGIN_ROOT}/skills/aspire/references/recipient-lens.md`, **Rendering
for a lens**); a page that cannot rank by it says in one line which metric it used and why.

<!-- required-metrics -->
| Kind of question | Codes | On every cited post (R13) | On the page | Ask Atlas for |
| ---------------- | ----- | ------------------------- | ----------- | ------------- |
| What landed and why | O1, O4, O5, O6 | `views` `likes` `comments` `shares` `saves` `engagement` | Each post against the account's own usual; posts per platform in the window | `search_posts` on the account's handles, `fields`: `viewCount`, `likeCount`, `commentCount`, `shareCount`, `saveCount`, `tiktok.totalShareCount`, `mediaKind`, `instagram.mediaProductType`, `postedAt`, `url`, `media`. The same query over the 28 days before the window gives the usual |
| Competitive read | O2, O3 | `views` `likes` `comments` `engagement` | Share of voice in posts and views per brand; each brand's median engagement per 1,000 views, counting likes and comments only so every side counts the same parts; on any page that carries the market signal's **Where {brand} wins** section, the reach threshold and the brand's own share of posts at or above it, then per topic its posts, its posts at or above the threshold, and its creators, over the same period | `search_posts` per brand and competitor handle, and on posts that mention them, `fields`: `viewCount`, `likeCount`, `commentCount`, `author.username`, `author.followersCount`, `mediaKind`, `postedAt`, `url`, `media` |
| Creator picks or vetting | I1, I2, I3, I4 | `views` `likes` `comments` `engagement` | Per creator: followers, median views, and median engagement per 1,000 views over the flow's window, against creators of the same size; a fee only from the fee calculator | `search_creators`, `fields`: `username`, `network`, `followersCount`, `instagram.medianViews`, `instagram.medianViewsWindowDays`, `instagram.reelsInteractionRate`, `tiktok.medianViews`, `tiktok.engagementRate`. Then `search_posts` on the creators' handles with the competitive read's post fields |
| Ads and cut-downs | P1, P2, P4, P5, P6 | `views` `likes` `comments` `shares` `saves` `engagement` | Hook and hold where Atlas holds them; paid results only from a connected Meta ad account, by currency and never added to organic | `search_posts` with the first row's post fields plus `instagram.organicIgReelsAvgWatchTime`, `tiktok.twoSecondViewRate`, `tiktok.sixSecondViewRate`, `tiktok.videoCompletionRate`, `tiktok.averageViewTimeSeconds`; `search_creators` with `instagram.reelsHookRate`, `instagram.reelsInteractionRate`; `search_ads` for paid results |
| Program tracking | I5, I6, I11, P3, A1 | `views` `likes` `comments` | Posts owed against posts made per creator; each creator's program posts against their own usual; amounts only where the flow shows money | `search_posts` on the program's posts, `fields`: `viewCount`, `likeCount`, `commentCount`, `author.username`, `mediaKind`, `postedAt`, `url`, `media`; `search_insights` for the program's saved records |
| Affiliate sales | I12 | `views` `likes` `comments` `engagement` | Sales, orders, and commission per creator from the store or an export, each labelled with its source and currency and never converted; each timeline post beside the orders in the 4 days after it, shown as a correlation and never as a cause | `search_posts` on the handles of the program's affiliate and hybrid creators, `fields`: `viewCount`, `likeCount`, `commentCount`, `author.username`, `mediaKind`, `postedAt`, `url`, `media`; `search_insights` for the program's saved records |
| Creator ad pitch | P7 | `views` | Per creator option: followers, talks to camera out of 100 (the camera screen row below), Reels hook rate and paid history, with the date Atlas was read; a missing figure reads "—" and the creator stays in | `search_creators`, `fields`: `username`, `network`, `followersCount`, `instagram.reelsHookRate`, `instagram.pastBrandPartnershipPartners`; the camera screen read below; `search_posts` on the brand's own handles for its top posts, with the first row's post fields |
| Camera screen | I13 | None | Per creator: the talks to camera score out of 100 beside its speech, to-camera and explainer shares and the number of the newest analysed videos read; under the minimum, "not enough analysed posts" and no score | `search_posts` per handle, post by post, newest first: `author.username`, `analysis.analyzedAt` present, `mediaKind` video, `fields` `analysis.productionAnalysis.audioStyle`, `analysis.productionAnalysis.cameraTechniques`, `analysis.emotionalAnalysis.tone`, paged to `maxPosts`, never `aggs`; the first `totalHits` counts all analysed videos |
| Creative packet | P8 | None | None: a packet is a document for the client and the creators, not a readout | Nothing |
| Campaign start | P9 | None | Set with the campaign intake and kickoff flow | Set with the campaign intake and kickoff flow |
| Creative review before spend | P10, P11 | None | Per variant: hook, product and claim seconds, CTA, edit treatments; every fix with its timestamp; no paid result | `get_cas_campaign`; `search_creators` with `instagram.reelsHookRate` |
<!-- /required-metrics -->

Take field paths from `${CLAUDE_PLUGIN_ROOT}/skills/aspire/references/atlas-search.md`, and call a
`list_*_search_fields` census only for a path it does not list; request only the fields the page
shows. A field above that neither Atlas search nor the census lists is a gap, named on the page like any other
missing metric. Add the flow's own fields (captions, analysis) to the same call.

**How each figure is worked out:**

- **Engagement per 1,000 views** (`engagement`) is likes, plus comments, plus shares, plus saves,
  divided by views, times 1,000. When a post has no shares or saves, count the parts it has and
  say which in the method ("Engagement counts likes and comments where shares and saves are not
  shown"). With no views there is no engagement figure; it is missing with the views reason. The
  competitive read and creator picks count likes and comments only, on every post, so brands and
  creators compare on the same parts.
- **The account's own usual** is the median of the same metric over the account's posts in the 28
  days before the window, the baseline the daily insights report uses. For a creator it is
  `instagram.medianViews` over `instagram.medianViewsWindowDays`, or `tiktok.medianViews`, which
  Atlas has already worked out. TikTok's `tiktok.engagementRate` is engagement over followers, so
  label it as that and never call it engagement per 1,000 views.

**Where each metric comes from, and the reason a page shows when one is missing, per network,**
are in `network-metrics.md` in this folder. Read it before step 2a counts and before the page names a gap.

**Paid label or none.** A post by someone other than the brand has a "paid label" or "no paid label", never "organic" or "unpaid". The rule, and the `data-own` mark its R11 check reads, are in `post-kinds.md` in this folder; read it before a page, a chat reply, or a delivery message describes another account's posts.

**A missing metric is never 0.** On the page it reads "not available: {reason}" beside where the
number would sit, and the post carries it in `data-missing` (section 5). A 0 that Atlas read is a
real 0 and shows as 0. A score component with no data still scores zero in the flow's scoring,
but the page shows the component as "not available: {reason}" and never as a 0 the reader could
take for a measured result. Every metric missing on any cited post is listed in the page's "what
is missing" part with its count and reason ("Saves: missing on 21 of 24 posts, shown only for
accounts connected to Atlas"), or, on a page shared outside the team, in the page check's `gaps`.

## 9. Data freshness

Atlas answers from what it already holds, so a figure is only as current as Atlas's last fetch of
the account. Every page, and every chat reply that cites an account's data, says how current that
data is, and an account that has fallen behind its own pace gets a refresh. This section is the one
freshness rule. A flow's reference points here and never sets an age rule of its own.

**Which accounts it covers.** Each **subject account** gets its own entry: the brand's own handles,
saved competitors, a handle the user named, and creators on cards or a shortlist. Authors cited
only as mention evidence (a mention post, a quote) or counted only in totals share one entry,
"posts by 42 other creators: newest post Nov 7", with no fetch time and no refresh. The rest of
this section is about subject accounts.

**9.1 What to read.** For each subject account and platform cited, read the channel's
`freshness { lastFetchedAt, newestPostAt, postsHeld, postsHeld30d }`
(`${CLAUDE_PLUGIN_ROOT}/skills/aspire/references/atlas-tools.md`, **Data freshness**): from
`lookup_creators`, `search_creators` with no wildcard `exclude`, `get_creator`, or `list_channels`.
Also make one **freshness read** per account and network, whatever the flow's window: `search_posts`
on `author.username` and the network, `postedAt` desc, `limit: 10`, projecting `postedAt` only.
The newest post is `newestPostAt`, and the last fetch is `lastFetchedAt`. When `lastFetchedAt` is
null, the account is "not fetched by Atlas yet". When `freshness` is absent, the newest post is the
freshness read's first hit, and the time is the account's `snapshotAt`, labelled "last changed",
never "last fetched"; with no `snapshotAt` either, the line says "freshness unknown". Only a
freshness read that returns nothing reads "Atlas holds no posts". Never show `indexedAt` as either
time. All ages are measured against the shell clock (`date -u`), never an assumed "today".

**9.2 The freshness line.**

- **On a page**, one entry per account and platform, in the source line before the source sentence
  (`blocks.md`, 3.19): "@brightsidetoys on Instagram: newest post Nov 7, last fetched Nov 8", with
  the year on a date outside the page's year. With more than ten entries, the brand's own and
  any behind their pace stay in view and the rest sit in a `details` element inside the source
  line ("Freshness for the other {n} accounts"). R14 checks it.
- **In chat**, every reply that cites an account's data carries one line after its points and before
  the next step: "Atlas data: @brightsidetoys on Instagram, newest post Nov 7, last fetched Nov 8."
  With more than three accounts, name the brand's own and any behind its pace, then "freshness for
  the other {n} is on the page".
- **In a deck**, the line sits with the source line on the last slide (`artifact-standard.md`,
  section 3).
- **On a page shared outside the team** the line stays, as the as-of time does. Behind-pace notes,
  skipped and failed refreshes, and periods with no data go in the page check's `gaps` instead
  (section 1), wherever 9.3 to 9.6 put them on a team page.

**9.3 No data is not no posts.** A period reads "no posts in {period}" only when Atlas fetched the
account after the period ended (`lastFetchedAt` later than its end) and holds no post in it. When
Atlas holds no post for the period and `lastFetchedAt` is older than the period's end, null, or
absent, a team page and the reply say "Atlas has no data for {period}" and name the refresh in the
"what is missing" part; a shared page leaves the period out (9.2). "No posts" is a claim about
the account; "no data" is a claim about Atlas.

**9.4 Behind pace.** An account's pace is the median gap between the consecutive posts of its
freshness read (9.1) that fall in the 28 days before the run, or between all of them when fewer
than 3 fall there. It is **behind** when its newest held post is older than twice that gap and
Atlas has not fetched it in the last 24 hours; with `lastFetchedAt` null or `freshness` absent,
treat it as not fetched. An account fetched in the last 24 hours is not behind: it has stopped
posting, and the page says so ("@x has not posted since Nov 2; it usually posts every 2 days"). An
account with fewer than 2 posts in its freshness read has no pace; it is behind unless fetched in 24 hours.

**9.5 When to refresh.** One refresh per account (one `{network}:{handle}`) per run, whichever row
asks for it. Atlas also refreshes on its own: a connected account about every 12 hours, and every
Instagram and TikTok account read, looked up or found by a search in the last 7 days every 1 to 3
days, so a run's own reads count toward it.

| Run | What is refreshed | Asked first? |
| --- | ----------------- | ------------ |
| The user named the handle (handle mode, the creator profile) | That handle when it is not current. It is current only when Atlas holds the account and `lastFetchedAt` is under 24 hours old; with `lastFetchedAt` null or `freshness` absent, when its newest post (`newestPostAt`, or the newest post the searches return) is. No account record, no posts, or an older time is stale, so an account that posts less than daily is refreshed, as intended. A handle with no account record is the flow's reference to resolve (account resolution), never a 9.6 refresh | No: naming the handle approved it |
| Interactive, any other subject account | Each account behind its pace, up to the refresh limit (below) | Yes |
| Unattended (a scheduled run) | Nothing. Atlas's own refresh (above) covers these accounts, and a refresh's new posts count against the customer's credits with nobody there to approve them. Every subject account gets the freshness line and behind-pace notes only. The final shortlist is the one exception (next row) | No, and it never asks |
| The page's final shortlist | As section 4, step 2, scheduled runs included: the page shows those creators' posts, and the shortlist is a small set Atlas already holds | No |
| A flow whose reference or agent file rules out lookups (the content library, the organization dashboard, and every agent whose file says to read only what Atlas holds and does not name the freshness refresh as its one exception) | Nothing; the freshness line and behind-pace notes only | Never |

**The refresh limit.** An interactive run refreshes at most **10** accounts from the second row,
counted across the run and its relaunch, the brand's own included. Only the first row's runs (handle
mode, the creator profile) and the final shortlist sit outside it: a handle named in any other run
is counted and asked like the rest. With more behind than the limit, offer the brand's own accounts
first, then one from each platform in turn, each group ranked by median views per post over the
posts the flow already read, then by followers, then handle order for accounts with neither. Each
account left out says on its freshness entry "not refreshed in this run: over the limit", adding ";
Atlas refreshes it on its own within 1 to 3 days" on Instagram and TikTok; a shared page puts the
note in `gaps` (9.2).

The offer names each account, its newest post, and its pace, then the time and the cost: "Atlas's
newest post for @x is Nov 2, and @x usually posts every 2 days. Refresh it first? About 2 minutes.
Public data: the refresh is not charged, and the new posts it collects count against your credits."
Over the limit it opens with the count: "{n} accounts look behind their pace. I can refresh {limit}
now: your own accounts first, then the most-viewed on each platform." Options: "Refresh first
(Recommended)" and "Use what Atlas holds". Ask with `AskUserQuestion` when the run asks its own
questions. Otherwise build with what Atlas holds, mark each behind account on the page, and return
the offer as a proposal in the result packet
(`${CLAUDE_PLUGIN_ROOT}/skills/aspire/references/orchestration.md`, **6** and **7**): level `read`,
gate `approve-refresh`, one `items` entry per account as `{network}:{handle}`, at most the limit's
top-ranked accounts (the rest go on the page as left out), and the offer above as `what`. That run
publishes its page but holds its Atlas writes and its delivery. The main thread asks the offer with
these options and launches the run again with the same `runId` and `approved.refresh` set: the
approved handles, or `[]` for "Use what Atlas holds". The relaunch makes no new offer: it refreshes
exactly those handles, never more than the limit, before reading, republishes the page, and only
then writes and delivers, so the first pass never trips a flow's duplicate-window guard.

**9.6 How to refresh.** As `refresh.md` in this folder says. Never `start_business_discovery`: every
call starts a new billable job.

**9.7 Examples.** Good: "Atlas has no data for Nov 3 to 9 for @{brand} on TikTok; last fetched
Nov 2." Bad: "No posts this week" for a week Atlas never fetched.
