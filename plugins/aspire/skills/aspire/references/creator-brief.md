# Creator brief reference

Used by the `atlas-creator-brief` agent. What fills the page, campaign mode, fit rubric, pricing method (from the fee
calculator), and Atlas quirks seen on the live server.

The main thread's part of this flow, moved from `SKILL.md` (only pointers changed). A bold section name
in it (**Readouts**, **Guardrails**, Phase 5) is found through `SKILL.md`'s **Sections** index.

## Contents

- [Creator brief (weekly content plan with creators)](#creator-brief-weekly-content-plan-with-creators)
- [Questions (main thread)](#questions-main-thread)
- [Page structure](#page-structure)
- [Campaign mode](#campaign-mode)
- [Campaign plan (a launch that spans several agents)](#campaign-plan-a-launch-that-spans-several-agents)
- [Creator-ads mode (the CAS master brief)](#creator-ads-mode-the-cas-master-brief)
- [Fit rubric](#fit-rubric)
- [Pricing method](#pricing-method)
- [Atlas quirks](#atlas-quirks)

## Creator brief (weekly content plan with creators)

Trigger when the user asks for a content brief, a creator brief, what to post next week, a plan
for next week's content, creators to make it, or creators for a dated launch or campaign
(campaign mode). Requires at least one linked channel with indexed posts. Before launching, read
this file (**Questions (main thread)**) and ask its three questions (scope,
creator sourcing, lookback and roles), plus the campaign and first post date in campaign mode,
skipping what the user answered. Never produce copy past a red line without the override; the
marketplace needs its explicit choice.

Launch `atlas-creator-brief` (`brief_mode` `week` or `campaign`) with the inputs the reference
lists. Relay the summary, the page, decisions, and first picks by name, in text (cards only on request). In campaign
mode, offer the launch pulse (**Readouts**, **Launch pulse**) and **Content review** for drafts.
`brief_mode` `creator-ads` is launched only from **CAS campaign**, Run, row 10.

## Questions (main thread)

The **Creator brief** section of SKILL.md settles these with `AskUserQuestion` before it launches
the agent, skipping any the user already answered. In campaign mode it also settles the campaign
(a saved `campaign:*-brief`, or "a new campaign", which runs **Creator discovery** Setup first
unless the user declines) and the first post date.

1. **Scope.** If a brand red line (**Atlas tools**, Calibration kinds) blocks AI generated content, offer "Strategy brief only (Recommended)" vs "Include draft
   copy (overrides the red line; record the exception first)". Never produce copy without the
   override.
2. **Creator sourcing.** "Already in Atlas", "Atlas creator marketplace (searches beyond your
   connected accounts)", or "Both". The marketplace path needs this explicit choice.
3. **Lookback and roles.** Default 90 days. Roles: collab posts, expert POV clips, customer
   features, event coverage (multiSelect).

Launch inputs: tool prefix, `profile_id`, `profile_slug`, linked handles and networks,
`brief_mode` (`campaign` when the ask names a launch, date, or campaign; otherwise `week`), target
week (next Monday to Friday unless given) or the campaign slug, first post date, and end date,
`recipient` (**Reading the ask**), lookback, and the three answers. The main thread relays the
summary, the published page, and any decisions the agent needs (guideline conflicts, budget
tier), and names the first-pick creators in text. It keeps the agent's `creator-cards` block;
the cards appear only when the user asks to see them (**Creator card**, **Cards in chat**). In campaign mode, after the brief, it offers the launch pulse
(**Readouts**, **Launch pulse**) and says that each draft can go through **Content review** as it
arrives. `brief_mode` `creator-ads` is launched only from **CAS campaign**, Run, row 10
(**CAS campaign**).

## Page structure

In `week` and `campaign` mode the page uses the **Plan** template. Return its page data and fill
it per `skills/page-standard/templates.md`; write no HTML. The template sets the order, the
blocks, the mark and the footer (**Artifact standard**). Creator-ads mode builds its own page
(**Creator-ads mode**, **The page**). What goes in each field:

- **`title`** and **`answer`**: "<Brand> Creator Brief" is the page's file name; the `title` is
  the reader's question ("What should {brand} post next week, and who should make it?"), and the
  `answer`, written last, names the strategy in one line: what gets made, when, and by whom.
  `takeaway` is the one number behind it, against its comparison, unless one of the two
  cases under **The takeaway** applies. `scope.reader` comes from
  `recipient` (**Recipient lens**), `scope.range` is the lookback, and `scope.question` is the
  launch block's `question`, or `I4` when it gives none.
- **`figures`**: the posts planned against the brand's usual cadence, the creators listed
  against how many were considered, and the fees at target against the sum of the opening
  offers and of the maximums.
- **`insights`**: what the data says to do, three at most, each with its number: the theme or
  format that leads, what the saved findings add (market signal, weekly report, ad reuse, each
  named with its run date in `evidence`), and who the content is for (the engaged audience's age
  band, top country share, and gender split from `instagram.account.audienceDemographics`,
  against the buyer in the brand summary). The first insight's chart is the median engagements
  per theme, or with more than 12 creators the followers by role. An insight with no data
  behind it (no saved finding, no audience read) gives its place to the next strongest finding
  from the posts, and what was missing is a `gaps` line.
- **`actions`**: sending the first messages (`job` `creator-outreach`), shipping product
  (`product-fulfillment`), and reviewing each draft (`content-review`), each with its owner and
  date from the timeline.
- **`decisions`**: approving the brief, the budget scenario, and every guideline that conflicts
  with what the data recommends, each as its own decision with the guideline in `then`. A red
  line that makes the brief strategy only is the first `footer.notes` line (**The takeaway**).
- **`sections.steps`**, in two groups:
  - "What gets made": one step per deliverable. `when` is the day and date, `what` the format
    and length, the title, and a one-sentence lede, `who` the creator it is mapped to. Its `details`
    hold Angle, Must include, Avoid, Success (the numeric target against the brand's own
    median), Rights, and Product when a product slot is set.
  - "Timeline": working back from the first post: outreach, confirmations, brief calls, drafts,
    the post days, and the 7-day read.
- **`sections.kpis`**: the measurement plan, one tile per deliverable: its primary metric's
  target as the value, and the benchmark from the brand's own medians as the comparison. A
  secondary metric goes in the deliverable's Success detail.
- **`sections.creators`**, one card per listed creator, ten at most, in follower count order
  (**Creator card**, **Data: what fills each section**, for what each part holds). The card
  holds the evidence and no call on the creator: the team picks.
  - `group` is the role (**Fit rubric**), by fact. `summary` is what the creator's recent posts
    show for the deliverable they are mapped to, in one sentence of facts. Neither uses a
    judged word from `skills/page-standard/glossary.md`, section 3 (fit, match, top, pick), or
    the fill refuses the page.
  - `stats` holds followers, median views, and the Reel interaction rate, each from Atlas.
  - `details` holds each of the four checks (**Fit rubric**) as met or not met with its signal,
    the deliverable the creator is mapped to, the angle, the fee as "{open} to {max}, target
    {target}" with what it buys (marked "est. from engagement" when the calculator estimated
    the views), past partners in the category, and the contact route. Never an email address.
  - `criteria` and `decision` are campaign mode's (**Campaign mode**, **Creators**). Week mode
    leaves both out.
  - Creators considered and not listed are one `evidence` line with the count.
  - `image` and `thumbs`: the profile picture and up to three sample posts, embedded per
    **Creator card**, **Images**, page profile, thumbnails as `thumb@80x80`.
- **`evidence`**: the guardrails as "Required: ..." and "Off limits: ..." lines, one line per
  source (the brand's saved rules as `Brand memory`, the plan's own defaults as `Our read`), so
  up to four; the budget scenarios as one line; and the creators considered and left off, with
  how many were considered.
- **`method`**: at most six `notes`: the derived targeting (buyer, category, off-audience
  signals) so the team can correct it, the four checks in one line, that the cards are in
  follower count order, the discovery runs the list came from, and how the fees were set. No
  `weights`: a page with creators carries none.
- **`drafts`**: the first message to each creator, and a review of each draft against the brief.
- **`footer`**: `notes` holds the rate label with "costs are estimates from public view counts,
  not quotes", and that images are a snapshot.
- **`theme`**: the saved brand theme (`theme:brand-{profileId}` or `theme:brand` as **Theme** **Reading** picks) per **Theme**, **Applying the theme**.

**The takeaway.** The page has one `takeaway`, and the first of these that applies takes it:
a red line that makes the brief strategy only ("Strategy only: your rules bar AI-written copy,
so this brief gives angles and targets, no captions"); in campaign mode, a compressed timeline
("The first post is 12 days out, so outreach, confirmations and drafts share 9 days"); else
the one number behind the answer. What loses its place is not dropped: the red line is always
the first `footer.notes` line, a compressed timeline that is not the takeaway is the first
`gaps` line with the risk it carries, and the number is the first figure.

The page never says "first picks" or "pulse": the page check refuses both as report labels. Say
"the creators mapped to a deliverable" and "the daily check on how the launch is landing". A
`takeaway`, insight, or decision sentence that names a creator's handle states what Atlas shows
and uses none of the judged words either.

## Campaign mode

For a dated campaign or launch (`brief_mode` `campaign`), the brief is time-bound in three
phases instead of one week of three posts.

- **Phases.** **Before:** outreach, contracts, brief calls, drafts, and content review of every
  draft. **During:** the post days, from the first post date to the campaign end (the launch
  week when no end is given). **After:** the recap against goals, 7 and 14 days after the last
  post.
- **Deliverables.** Sized to the window, not fixed at three: at least one launch-day
  deliverable per first-pick creator, optional teasers before the first post only when the
  brand's history shows teasers working, and sustain posts through the window. Cadence cap and
  repost cooldown still apply to the brand's own account.
- **Timeline**, worked back from the first post date (T): outreach by T-21, confirmations by
  T-14, brief calls by T-12, drafts due T-7, content review T-6 to T-3, final approvals T-2, go
  live T, a daily check on how the launch is landing from T to the campaign end, recap T+7 and T+14. When T is closer than 21 days,
  compress the steps before it proportionally and flag the risk on the page; never schedule a
  step in the past.
- **Creators.** First picks from the campaign's discovery pool (accepted first, then the first
  undecided in the pool's own order). Each card carries where discovery found it, in words
  (**Creator discovery**, **Tiers**), as a Found detail; the campaign's saved criteria as its
  `criteria`, each met, not met, or no data with what Atlas holds and its source; and, for an
  accepted creator, the team's recorded decision as its `decision` when discovery holds who
  decided and when. The agent never fills a `decision` itself.
  Source beyond the pool only when fewer than five meet the deliverables' needs, and only within
  the chosen sourcing scope.
- **Measurement.** Two parts: during (the daily launch check: creator posts live, engagement
  against each creator's own median, mentions, sentiment) and after (the campaign goal from
  `campaign:{slug}-brief` against the recap).
- **Page.** The step groups are the phases: "Before", "During", and "After" hold the
  deliverables and the timeline steps of each. `sections.kpis` holds the campaign goal against
  the recap, and the daily launch check's measures go in each During step's Success detail.
  `drafts` offers content review for each draft and a daily check on how the launch is landing.
  With more than 40 steps, keep every deliverable and merge the timeline steps of one phase
  into one. A compressed timeline is the `takeaway` unless a red line takes it (**Page
  structure**, **The takeaway**). The page's file name is "<Brand> Campaign
  Brief: <Campaign>", republished to the same path for that campaign.

## Campaign plan (a launch that spans several agents)

A launch ask ("we launch on the 14th and need creators") spans four agents.
Propose the sequence in the setup reply's Heard question ("I'll start a shortlist and brief for the
launch, then check drafts and run a daily pulse through launch week. Sound right?"), not in a
confirmation of its own, then run it in order, each step through its own section and its own write
confirmations, and each new page through its own storyline (**Orchestration contract** **2**, **The
storyline**) before it is built: **Creator discovery** (Setup for the campaign if new, then Run),
**Creator brief** in campaign mode, the pulse offer (**Readouts**, **Launch pulse**), and **Content
review** as drafts arrive.

## Creator-ads mode (the CAS master brief)

For a CAS campaign (`brief_mode` `creator-ads`, **CAS campaign**), the brief is one master brief
per lane for one round, not a weekly plan and not campaign phases. Editors cut the ads
from it, so it must be complete enough to edit from.

**Inputs from Atlas.** The lane records (`campaign:{slug}-lane-{lane}`), the campaign record
(`-cas`: package and term), the round the main thread names (**CAS campaign**, **Rounds**),
and the roster (**CAS campaign**, **Working state**): the
creators approved at Gate 2 with their agreed fees. Creators and fees come from the roster,
never from a new search, and fees are shown as agreed. Also read the hook log
(`recordType` `hook` on the campaign's prefix) and the saved findings this reference already
uses, in the order **Hooks and CTAs**, **Where recommendations come from**, gives.

**The brief as it stands.** When the lane already has a brief this round (a re-run after the
client's notes), or the round started from an earlier one, the main thread passes `current_brief`:
the round's brief as the Master Brief holds it, in the data block's shape, as plain text. It wins
over the lane record: the run keeps every part the notes don't ask to change, word for word,
writes new hooks and CTAs where they are empty, and changes the rest only where the client's
notes or a rule ask, saying which parts it changed. A hook or CTA with a type and no line was set
by a change line from Ad Performance: write its line in that type. Follow the brief's change notes
(`change-r{n}-{id}`, agency lines included) per **Hooks and CTAs**, **Where recommendations come
from**, and leave them out of the data block, since they aren't parts of the brief.

**Once per round, for every lane:**

- **Summary**: two or three sentences on what the round's ads must do, from the campaign brief
  and the lanes.
- **Tone of voice**: how every creator sounds, from `brand:summary`, the saved guidelines and the
  market signal language; a bracketed blank when none of them says.
- The next three come from brand records, not from a lane, so they are written once for the
  round, never per lane.
- **Disclosure treatment**: the paid partnership label, plus anything `review:disclosure` says
  when it exists (read it for disclosure only).
- **Do's and don'ts**, one line each: from brand red lines and saved `guideline` records (never `review:`, `vetting:`, `program:`, `orchestrator:`, `adreuse:`, `applicantreview:` or `lastrun:` keys,
  and never the campaign's own `-cas`, `-lane-*`, `-terms` or `-decision-defaults` records).
  When the client's own creator brief guardrails are saved (a `guideline` whose body names
  them), mirror them line for line.
- **Delivered file naming**: `[Brand] - [Creator] - Clip [#]`, stated once per brief.

**Per lane, one brief with these fields:**

- **Concept**: the name, and the positioning line (the concept in one sentence), from the lane
  record, in its own words.
- **Personas**: the lane's persona, split into one line per persona when it names several.
- **Conversion trigger** and **framework**, from the lane record. The framework is the one the
  hero (V1) is cut to. Match the lane's framework text, by code or name, ignoring case, to the
  campaign's frameworks (below); with no match it is `{"code": "", "name": "<the lane's text>"}`
  and the page asks the agency to pick one.
- **Story**: the arc a creator lives on camera, three to five sentences.
- **Selling points**: three to five, one line each, only what `brand:summary`, a `guideline` or
  the campaign brief supports.
- **Hero beats**: problem, agitate and solve, one short paragraph each, named as the framework
  names its three beats when it isn't problem, agitate, solve.
- **3 hooks, 2 CTAs, 1 body.** Hooks and CTAs are written and recommended per
  **Hooks and CTAs**: its sources, its patterns, its rules, and a reason under each one. Each
  hook keeps its pattern, Said, Shown and Overlay; each CTA its type (direct or soft), action,
  destination and moment. The body carries the beats between the hook and the CTA, with its
  length in seconds.
- **Promo flag** on each hook and CTA: on when its line names a price, a code or an offer, off
  otherwise.
- **Proof point**: one per concept, personal and dropped mid-action ("I charged it once on
  Friday" while the creator is out the door), never a stat read to camera. Its line, and the
  moment in the beats it lands.
- **Bridges**: one from each hook to the body and one from the body to each CTA, so any hook and
  any CTA can be cut onto the same body. Each names the hook or CTA it joins.
- **Claims**: what the creator may say about the product, each with the product-page line it
  came from. From the intake answers or the product truth agent's findings when the session has
  them; otherwise one bracketed blank, never a claim written from memory.
- **Pronunciation**: how to say the brand and product names a creator could get wrong, from the
  same sources; otherwise one bracketed blank.
- **Beat structure**: hook, problem or setup, proof, payoff, CTA, with seconds per beat.
- **10 to 15 B-roll shots**, numbered B01 onward, each one line: what is filmed and which beat it
  serves.
- **Product and SKU**, from `brand:summary` and the campaign brief. Missing: a bracketed blank.
- **CTA destinations**: where each CTA sends people. Missing: a bracketed blank, never a URL
  invented.
- **Runtime per platform**: the clip lengths per network, from the lane or the campaign brief.
  None saved: a bracketed blank per network, and one line asking the CM to fill it.
- **Variant plan**: V1 to the package's variants per creator (at most 5). V1 takes the concept's
  framework. V2 onward take the campaign's framework for their slot (`frameworks` in
  `campaign:{slug}-cas`, else the defaults in **CAS campaign**, **Master Brief**: V2 BAB,
  V3 4Ps, V4 HSO, V5 SSS), unless that is the concept's framework already, in which case they
  take the next slot's. Each variant:
  its framework, length, funnel job (reach, consideration or conversion: what the variant is
  built to do, which Ad Performance judges it against), which hook and CTA by number, the VO in a few lines, the B-roll shot numbers it uses,
  and a one line note. V1 uses H1 and C1. When there are at least as many variants as hooks, every
  hook is used by at least one variant, and every CTA when there are at least two. It is for the
  editors: neither the client nor a creator ever sees it.
- **Creators**: the lane's approved creators from the roster, as creator cards, each with the
  agreed fee and ship date.

A brand red line that blocks AI-written copy still applies: hooks, CTAs and the body become
directions, per **Hooks and CTAs**, **Limits**. Say so in the standing-rule banner.

**Editing coverage check**, before the page ships. Every brief must pass all three; fix the
brief, never the check:

1. Every hook has footage asked for: its on-screen action is in the B-roll list or the beats.
2. Every runtime can hold the beats: the beat seconds fit inside the shortest runtime, with the
   hook inside the first three seconds.
3. The B-roll list is complete: 10 to 15 shots, every beat served by at least one.

Show the result per lane on the page ("Coverage: 3 of 3 checks pass"). The variant plan gets its
own check, shown with the plan and never counted in the coverage result: every variant names a
hook, a CTA and shots that exist, has a length and a funnel job, and its length holds its beats.

**The hook log.** Follow **Hooks and CTAs**, **Limits**: read every hook and CTA ever briefed
on the campaign, never reuse one, and append every new one as a `hook` finding.

**The page.** One page per round, a section per lane with an anchor (`#lane-{lane}`), the
coverage result at the top of each section. Title "<Brand> Creator Ad Brief: <Campaign>, round
{n}", republished to the same path for that round, carrying the data block below. It stays the full brief editors cut from; the
client approves the same briefs on the campaign page's Master Brief tab (**CAS campaign**, **Gate
4**), which the main thread builds from this page.

This page is not drawn from a template: the Plan template has no place for a brief editors cut
from or for its data block, so the agent builds it by hand. Load `artifact-design` first. One
self-contained HTML page, published with the Artifact tool, in this order:

1. **Header.** Eyebrow with the handle, network, "Creator ad brief", the campaign and round.
   A headline that names the round's strategy in one line. Meta row: owner, creator count,
   prepared date, and the "Prepared for" chip (**Recipient lens**), with the animated mark at
   the top right. The standing-rule banner (red) when a red line makes the brief directions only.
2. **The round.** The summary, tone of voice, disclosure, do's and don'ts, and file naming.
3. **One section per lane**, with the coverage result first, then every field above, the
   variant plan with its check, and the lane's creators as creator cards (**Creator card**).
4. **Footer.** Sources, date, the rate label, "fees are shown as agreed", then the
   artifact-standard footnote. The mark and the footnote follow **Artifact standard**.

Design: the token palette on `:root` with dark redefinitions under both the media query and
`[data-theme="dark"]`, on screen only, and the print block from **Artifact standard**, section
6. Fonts from Google Fonts with fallbacks (Instrument Sans display, IBM Plex Sans body, IBM Plex
Mono data). Bullets use a positioned marker with left padding, never a grid per list item. With
a saved brand theme, its tokens, fonts, header, and logo replace these defaults: apply
`theme:brand-{profileId}` or `theme:brand` as **Theme** **Reading** picks per **Theme**, **Applying the theme**.

**The data block.** The page carries the whole round's brief once more as data, so the campaign
page loads it with nothing lost (**CAS campaign**, **Master Brief**, **Loading the
brief**, which maps every field above to a part of the page): one
`<script type="application/json" id="cas-brief-data">` element, written with `json.dumps` and then
every `<`, `>` and `&` replaced with `\u003c`, `\u003e` and `\u0026`, so no text in it (a quoted
caption holding `</script>`, say) can end the element. JSON reads those back as the same
characters. In this shape:

```json
{"schema": 2, "campaign": "{slug}", "round": 1, "version": 1, "title": "…", "summary": "…",
 "tone": "…", "dos": ["…"], "donts": ["…"], "disclosure": "…", "fileNaming": "…", "notice": "",
 "frameworks": [{"slot": 1, "code": "PAS", "name": "Problem, agitate, solve", "use": "…"}],
 "concepts": [{"lane": "{lane}", "order": 1, "name": "…", "line": "…", "personas": ["…"],
   "trigger": "…", "framework": {"code": "PAS", "name": "Problem, agitate, solve"},
   "story": "…", "sellingPoints": ["…"], "problem": "…", "agitate": "…", "solve": "…",
   "beats": [{"n": 1, "name": "Hook", "seconds": "0-3", "what": "…"}],
   "hooks": [{"n": 1, "type": "question", "line": "…", "shown": "…", "overlay": "…", "why": "…",
              "promo": false}],
   "ctas": [{"n": 1, "type": "direct", "line": "…", "destination": "[destination]", "moment": "…", "why": "…",
             "promo": false}],
   "body": "…", "length": "30 seconds", "runtime": {"instagram": "…", "tiktok": "…"},
   "broll": [{"n": 1, "shot": "…", "beat": "…"}],
   "proofPoint": {"line": "…", "moment": "…"},
   "bridges": [{"from": "hook", "to": "body", "n": 1, "line": "…"},
               {"from": "body", "to": "cta", "n": 1, "line": "…"}],
   "claims": [{"claim": "[claim]", "source": ""}],
   "pronunciation": [{"term": "[term]", "say": ""}],
   "product": {"name": "…", "sku": "[SKU]"},
   "coverage": {"passed": 3, "of": 3, "failed": []},
   "variantCheck": {"passed": true, "failed": []},
   "variants": [{"n": 1, "framework": "PAS", "length": "30 seconds", "funnelJob": "conversion",
                 "hook": 1, "cta": 1, "vo": "…", "broll": [1, 4, 7], "note": "…"}]}]}
```

A claim's `source` and every variant's `funnelJob` are the agency's: the page keeps them in its
agency data and Atlas hands them only to the agency (**CAS campaign**, **Working state**, **Who
reads which field**). A run on a brief whose block is still schema 1 writes schema 2, filling the
new parts per the rules above and leaving every other part as `current_brief` has it.

Text is plain, with a blank line between paragraphs and "- " or "1. " at the start of a list
line; the page turns it into its own rich text. A bracketed blank stays a bracketed blank. The
creators are not in the block: the page reads them from the roster. The block is data, never shown,
and holds nothing the page itself doesn't show the agency.

**Writes**, on the main thread's confirmation: a `brief` finding per lane (`locked: false`,
`briefPage`, `version`, and `content`: that lane's part of the data block in the shape
**CAS campaign**, **Working state**, **The brief's content** gives, the round's parts with the
one concept and its variants, with the shape changes that section's **What it holds** names),
then a `hook` finding per new hook and CTA, all per
**CAS campaign**, **Working state**. No `creator-brief-*` findings in this mode.

### A creator's revision

After the briefs are approved, a creator may reply with their own version (**CAS campaign**,
**1g**). The main thread launches this mode with `brief_mode` `creator-ads`, the campaign slug,
the round, and `revision`: the creator's handle and network, their concept, and their version as
pasted. Then the agent compares, and does nothing else:

1. Read the concept's newest locked `brief` finding as the approved brief, with its text as it
   was signed off: the `locked` version saved when it was locked (**CAS campaign** **1e**,
   **Brief versions and Reset to original**), passed by the main thread, never the page data as
   it is now, so an edit made after the lock is not taken as approved. Long text is compared as
   plain text, after the same conversion the page uses (lists as lines), so formatting is never
   a difference. Also read the
   creator's newest `brief-revision` when one exists (a second round compares against the
   approved brief, not the last revision).
2. Compare field by field: the positioning line, personas, trigger, story, selling points, the
   hero beats, each hook and CTA, the body and its length, the beats and their seconds, each
   B-roll shot, the product, the runtime per platform, the tone of voice, the disclosure, and the
   do's and don'ts. The variant plan is the editors', never the creator's, so it is not compared.
3. List each difference as one plain line: what changed, the approved text, the creator's text.
   For example "Hook B: 'Charged once Friday night, back Sunday dark' becomes 'One charge. Friday
   to Sunday.'", "Runtime: V2 45 seconds becomes 60 seconds", "B-roll 07, the trailhead sign:
   dropped". Wording that means the same thing is not a difference. No field names, no record
   words.
4. Check each difference against the rules this mode already applies: a hook or CTA in the hook
   log, a red line, the disclosure, and the editing coverage check. A difference that breaks one
   is marked with the rule in plain words ("drops the spoken paid partnership line").
5. Return the list, any marked differences, and "no changes" when the versions match. Publish
   nothing and write nothing: the main thread writes the `brief-revision` after its own
   confirmation. When the client approves it, the creator's version becomes their locked brief;
   any new hook in it is appended to the hook log then.

## Fit rubric

**Build the brand targeting first.** Before scoring, derive three inputs from the profile's
calibrations (never from Aspire's own positioning; this plugin serves any brand):

- **Buyer** and **category**: from `brand:summary` (`brand_summary` section) and
  `brand:business-context`. Write one line each, for example buyer "home cooks who buy
  premium cookware", category "consumer kitchen brands".
- **Off-audience signals**: the content types that would not reach that buyer. Infer from the
  buyer line, any brand red line, and any `guideline` records (never `review:`, `vetting:`, `program:`, `orchestrator:`, `adreuse:`, `applicantreview:` or `lastrun:`
  keys, and never a creator ad campaign's `campaign:{slug}-cas`, `-lane-*`, `-terms` or
  `-decision-defaults`).
- **Search vocabulary**: 3 to 6 bio keywords a creator serving that buyer would use. Derive
  from the buyer, category, and `brand:tracking-scope` hashtags. When `brand:summary` is
  missing, stop and return one question to the main thread asking for the brand's buyer in a
  sentence; do not fall back to a default audience.

State the derived buyer, category, and vocabulary in the brief's "How the shortlist was built"
box so the team can correct them.

Check each candidate on four checks, each met or not met with the signal it rests on. Never
label a creator (no Strong or Partial), add the checks up, or drop anyone for them: the brief
lists the candidates with their checks, in follower count order, and the team picks.

| Check | Met when | Not met when |
| ----- | ------------- | ----------- |
| Audience match | Bio and recent posts speak to the derived **buyer** | Content that matches the off-audience signals, generic UGC portfolio only, quote graphics |
| Format proof | Recent Reels with views at or above the brand's target, hook rate above 45% | No Reels, image-only feed, interaction rate below 2% |
| Partnership proof | `hasBrandPartnershipExperience` true with partners in the derived **category** | No partnerships listed, or only partners outside the category |
| Logistics | Country matches, city near a planned event, `isPaidPartnershipMessagesEnabled` true | Outside the market, no contact route |

Exclude any handle recorded as a `competitor` calibration, and any account that is a brand
rather than a person unless the deliverable calls for a brand collab.

Roles, by fact, never by quality: **Reach** (500K+ followers, one slot at most, fee heavy),
**Expert** (100K to 500K followers), **Niche voice** (any size, whose bio and posts name the
buyer's community), **IRL** (local to an event). Rename roles to match the brand's vocabulary; the
names above are placeholders, not a fixed taxonomy.

## Pricing method

Every engagement cost comes from the fee calculator (**Fee calculator**), never from benchmarks
fetched during the run.

1. Read `fees:rate-card` from the calibration read in step 1; without one, use the Aspire
   recommended rates. Label the costs as **Fee calculator** says.
2. Per creator: price the deliverables the brief assigns them as one bundle, per **How a fee
   is calculated** (median views of the last 10 posts per channel, bundled, times the CPM
   ladder). The creator row shows target; the rationale gives open to max and the bundled
   median views.
3. A creator or deliverable the calculator cannot price (too few posts with views, a platform
   outside the brand's rates, on-site event work) shows no cost: say which input is missing,
   and leave it out of the scenario totals with a note.
4. Scenarios: experts only; one reach creator swapped in; mega reach. Sum the first
   picks at target.
5. Name the rate label and the view window in the "how the costs were set" box.

## Atlas quirks

- `search_creators` returns the card fields (picture, badges, past partners, rate, median views)
  on every hit, and `search_posts` returns `media` and the author's picture on every hit. Project
  only the other fields a section shows, by the leaf paths in **Atlas search**. A search over many
  creators or posts never projects a whole network container; a one-creator profile or a one-post
  analysis may.
- `/thumbnail` routes on `cdn.aspire.io` return 404 on image posts, where the base media URL is
  the full-size image. On video posts the base URL is the video file and `/thumbnail` is the
  full-size poster. Pass both, `mediaUrl` first, to the **Images** snippet in **Creator card**.
- **Marketplace search**. One `search_creator_marketplace` call
  searches Instagram and/or TikTok for one keyword, or on filters alone:
  `search_creator_marketplace({ keyword, networks, instagram: { filters }, tiktok: { filters }, asProfileId })`.
  Set `networks` to the networks you want (it defaults to both) and send a filter block only
  for a network in `networks`; a block for any other network, or the old top-level `filters`,
  fails the whole call with `invalid-input`.
  - Instagram filters: `creatorCountries` (a list of country codes), `creatorMinFollowers`
    (0, 10000, 25000, 50000, 75000, 100000, 250000, 1000000) and `creatorMaxFollowers` (the
    same without 0), so round a follower band outward to the nearest allowed values;
    `creatorLatestPostActivity` (`last_7_days`, `last_30_days`, `last_90_days`),
    `creatorInterests` (up to five), `creatorLanguage` (a list of ISO 639-1 codes from a closed
    set of 24: `ar`, `as`, `bn`, `nl`, `en`, `fr`, `de`, `gu`, `hi`, `id`, `ja`, `kn`, `ko`,
    `ml`, `mr`, `or`, `pt`, `pa`, `es`, `zh`, `ta`, `te`, `tr`, `ur`; send it only when the
    criteria name a language in the set), `recommendationType` (`most_relevant_for_me`,
    `high_ad_performance`, `most_ads_experience`, `similar_brands`, `similar_audience`,
    `interested_in_collaboration`), and the yes-only filters `verifiedAccount`,
    `hasPublicContactEmail`, `hasPortfolio`, `featuredInPaidAds` (creators already in
    partnership ads) and `excludeMessagedCreators` (leave out creators the brand has already
    messaged; best effort, so the campaign's own dedupe still decides). Send a yes-only filter
    as `true` or not at all: `false` on `hasPortfolio` or `hasPublicContactEmail` is an inverse
    filter that keeps only creators without one.
  - `keyword` is optional. Without one, every network in `networks` needs at least one filter
    of its own, so a keyword-less Instagram search sends `networks: ["instagram"]`.
    `recommendationType` counts as that filter. `most_relevant_for_me` is Meta's default
    ranking, the same set a call with no ranking returns. `most_ads_experience` can return no
    creators for a brand; that is a valid result.
    `instagram.filters.similarToCreators` (one to five handles) finds lookalikes and is sent
    only without a keyword; the server rejects the two together.
  - `recommendationType` combines with `keyword`, `creatorCountries` and the follower band.
    Never send it with `similarToCreators`: the server accepts the pair and returns nothing.
  - TikTok filters are ranges and codes: `countryCodes` (defaults to `["US"]`, echoed in
    `jobs.tiktok.appliedDefaults`; all codes from one region: US alone; DE, ES, FR, GB, IT; or
    the rest). TikTok supports only US, DE, ES, FR, GB, IT, AE, AR, AU, BR, CA, CO, EG, ID,
    IL, JP, KR, MX, MY, PH, SA, SG, TH, TR, TW and VN, and any other code fails the whole call,
    Instagram included: send only supported codes, and when none of the brand's countries is
    supported, drop `tiktok` from `networks` and report TikTok as not searched. Never omit
    `countryCodes` to fall back on the US default. When the chosen markets span regions, the
    first call per keyword carries one region and each further region gets its own call with
    `networks: ["tiktok"]` only, so Instagram is searched once; any requested region left
    unsearched is reported as not searched. `stateProvinces` (only with
    `countryCodes` exactly `["US"]`), `minFollowers` / `maxFollowers`, `minEngagementRate` /
    `maxEngagementRate` (0 to 1), `languages`, and `contentLabelIds` / `industryLabelIds`.
    Label ids come only from `list_creator_marketplace_labels({ network: "tiktok" })`, matched
    by label name; an unknown id fails the call. Keyword results are personalized per TikTok
    One seat; `jobs.tiktok.seat` says whether the brand's (`profile`) or Aspire's (`default`)
    ran it.
  - The result has one entry per requested network under `jobs`: `{ jobId, runId }` when it
    started, or `{ skipped: true, reason }`. Poll `get_job_status` with **each** started
    `jobId` until `completed` or `failed`. On a skip: `rate-limited` or `unavailable`, retry
    that network once later in the run with `networks` set to that network only; `no-seat`
    after sending label ids, retry that network without them; anything else, report the network as not searched. The call errors only
    when every requested network was skipped.
- Marketplace results land in `search_creators` 1 to 3 minutes after each network's job
  reports `completed`. Filter on `indexedAt` gte now-2h, the network, and the country to read
  them; the index is shared, so unrelated accounts appear in the same window.
- Creator co-authored (collab) posts on the brand's account carry the brand as
  `author.username`, `mediaProductType` null, and a mention of the brand handle. They are the
  strongest signal for collab performance.
- Stories appear as posts with `mediaKind` null and only `organicReach`. Exclude with
  `exists mediaKind`.
- Published pages cannot load `cdn.aspire.io` images. Embed as data URIs with the snippet in
  **Creator card**, **Images**, page profile, sized to each image's rendered box at 2x.
