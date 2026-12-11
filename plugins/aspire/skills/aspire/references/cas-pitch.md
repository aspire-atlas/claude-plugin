# CAS pitch

A creator ad (CAS) pitch for a brand, written the way the agency's strategist builds one: the
products, the concepts each with one job, the personas, what the client said beside what the
brand's own posts show, sourced market figures, the strategy, the one-shoot plan, each concept's
creative and casting, and the variant scheme with its reason. `atlas-cas-pitch` builds it in
passes. Its first pass, `plan`, fills the pitch model from what Atlas holds, the **Product truth**
result and the material the user gave, and returns the one confirm round's questions; it writes
nothing and publishes nothing. The deck, its save, revisions and export are later passes. Every
page the pitch publishes follows the **Artifact standard** and the `page-standard` skill
(`${CLAUDE_PLUGIN_ROOT}/skills/page-standard/SKILL.md`).

## Contents

| Section | What it holds |
| ------- | ------------- |
| [The ask](#the-ask) | The question code it answers, and the main thread's steps |
| [The reader](#the-reader) | Who the pitch is for, and what they decide from it |
| [Required metrics](#required-metrics) | The page standard's row for P7, and what this flow adds |
| [The data read](#the-data-read) | What the plan pass reads, and the window of each read |
| [The pitch model](#the-pitch-model) | The one file every step reads and adds to |
| [The plan pass](#the-plan-pass) | What the plan pass fills, and from where |
| [Casting](#casting) | Candidates per concept, from what Atlas holds, with no credits |
| [The variant scheme](#the-variant-scheme) | The two schemes, which one starts, and its reason |
| [The scoring settings](#the-scoring-settings) | The match score settings the confirm round shows |
| [The confirm round](#the-confirm-round) | The four questions, and what each answer sets |
| [The storyline](#the-storyline) | The confirm round is the pitch's storyline |
| [The page](#the-page) | The deck, which the build pass makes |
| [Saved answers](#saved-answers) | What is kept between pitches |
| [Scheduled path](#scheduled-path) | Interactive only |

## The ask

| Code | Question |
| ---- | -------- |
| P7 | Pitch a creator ad campaign for {brand} from one prompt. |

Trigger: "run the CAS pitch research for {brand}". The main thread runs these steps in order:

0. **Profile.** As **PPA pitch**, step 0: the brand's own profile from Phase 2 + 3, never another
   brand's.
1. **Read the ask.** Take the products, the concept count, the package (creators and variants per
   creator), the market and any package prices from the prompt; prices start the Pricing
   question and are never written into a file of this plugin. The user's pasted text, attached files, readable links and any
   email or meeting the prompt names are the `material`, each with a label and kind (**Product
   truth**, Inputs). Read each named email or meeting yourself with the session's own mail or
   meeting tool and keep its text on the item; when no tool can read it, the item keeps its label
   with no text. Detect the image tools for `connections.image` (**Influencer program**,
   section 4) and keep them for Review, which a later step adds.
2. **Product truth.** Launch `atlas-product-truth` with `job` `cas-pitch`, the products, the
   material, the brand's website (**Onboarding**, The brand's website) and the linked channel's
   website. An email or meeting you read in step 1 goes as a
   `pasted` item with its label and the text you read, so both agents quote the same words and
   it is read once. Keep the result file's path.
3. **Research.** Launch `atlas-cas-pitch` with `pass` `plan` and the inputs below.
4. **Talks to camera.** Screen the candidates this step is given: every candidate with no read
   yet, unless step 5 names others. Launch `atlas-camera-screen` with `job` `pitch`, their handles
   and networks, `question` I13, and `settings.match.talksToCamera` as its `match` (the `{weights,
   minPosts, maxPosts}` object; none when unset), at most 20 handles per launch, one launch per
   batch until each batch has been sent once. Write each read in the file the packet's `file`
   names (**Camera screen**, **In a CAS pitch**), as it is, onto its candidate's `talksToCamera`
   in the model file, replacing any read it had. A handle whose launch fails, stops partial or
   whose file holds no read for it
   gets `{score: null, gap: "<why, in a few words>"}` instead, which counts as its read: it is
   never sent again, re-read or re-scored in this run.
5. **The confirm round.** One `AskUserQuestion` with the packet's four questions (**The confirm
   round**). It is the run's setup reply and its storyline (**Orchestration contract**, section
   2): nothing is asked before it, and there is no Credits question, since the pitch uses no
   credits. "Change something" and "Change them" take the free text. New material or a new
   product in it runs steps 1 and 2 for those items first (a named email or meeting is read, and
   product truth runs again with them added). Then one relaunch of the `plan` pass carries every
   part to change in this round (`change`), step 4 runs for every candidate with no read yet, and
   the round is asked again. When the Scoring answer changes `settings.match.talksToCamera`, every
   read follows it as **Camera screen**, **Score and settings** says: for new weights or a new
   minimum, the main thread re-scores each stored read from its shares and `analysedPosts`, with
   no new read, and sets the read's `weights`, `minPosts` and `maxPosts` to the new ones, keeping
   its `scoredAt`; a new `maxPosts` gives step 4 the candidates whose read it would change
   (**Camera screen**, **In a CAS campaign**, **Who is read**). A read with a `gap` stays as it
   is. Before each ask, the main thread adds to the Pitch question's what's missing one line for
   the reads with a `gap` ("No talks to camera read for @a, @b: {gap}"); the plan pass leaves
   that line out. The main thread writes the other answers into the model file
   itself: Variants' typed slots change only those slots; the other scheme rebuilds the slots by
   **The variant scheme**'s package rule from that scheme, with a `reason` naming the switch;
   Pricing sets `pricing`.
   Until the build pass is available, the run ends there with the model file's path.

The plan pass's inputs: the tool prefix, the brand profile id and slug, `pass` `plan`,
`productTruth` (the result file's path), `material` (as given to product truth, with its text),
`ask` (the prompt's own words: products, concept count, package, market, anything else it names),
`round` (`1`, or `n+1` with the previous pitch's `runKey`), `presentation` (**PPA pitch**, **Who
presents it**; the brand-team defaults unless **Aspire users** applies), `aspireUser`, `settings`
(the brand's newest CAS campaign's `match` and `variantPlanToClient`, else none), `lastScheme` (the
scheme of the brand's newest saved CAS pitch, else its newest CAS campaign's `frameworks`, else
none), `lastPricing` (the packages on the brand's newest saved CAS pitch when their `typedBy` is
`brand`, else none: packages an Aspire user typed are typed again each pitch), and `change`
(on a relaunch from the confirm round: a list of `{part, words}`, one per part the user changed in
that round; default none). The brand's CAS campaign is one whose `profileId` is this profile, else
one saved with no `profileId`, never another profile's (**CAS campaign**, **Setup records**).

## The reader

The client's budget owner, who decides whether the campaign goes ahead (`leadership`). The plan
pass builds no page; the confirm round's four questions are written for the person building the
pitch, who answers them before the deck is built.

## Required metrics

The deck carries the page standard's required-metrics row for P7
(`${CLAUDE_PLUGIN_ROOT}/skills/page-standard/SKILL.md`, section 8): each candidate's followers,
talks to camera, Reels hook rate and paid history, dated, with "—" for a missing figure. This
flow adds each candidate's four ad figures (**Creator discovery**, **Ad figures on every card**)
and the views of the brand's three top posts. Freshness follows page-standard's Data freshness rule
(`${CLAUDE_PLUGIN_ROOT}/skills/page-standard/SKILL.md`, section 9); this flow sets no age rule of
its own, and every figure keeps the time it was read.

## The data read

- `get_brand_context` with `includeSuperseded: true`: `brand:summary`, `brand:business-context`,
  the voice section, brand red lines (**Atlas tools**, Calibration kinds), `guideline`,
  `competitor`, `partner` and `creator:*` records. Drop `review:`, `vetting:`, `applicantreview:`, `program:`, `library:`, `lastrun:`,
  `orchestrator:`, `adreuse:`, `theme:` and `fees:` keys, and a CAS campaign's own keys
  (`campaign:{slug}-cas`, `-lane-*`, `-terms`, `-decision-defaults`), from anything treated as a
  brand rule.
- The brand's own top posts: `search_posts` on the brand's linked handles, last 180 days, by views.
- Paid results: `search_ads`, last 90 days, for the lengths of the top ads by cost per result.
- Casting: `search_creators` and `search_posts` (**Casting**).
- Market figures: web search and web fetch (**The plan pass**, Market problem).
- Never `search_creator_marketplace`, `lookup_creators`, `lookup_posts` or
  `start_business_discovery`: the pitch uses no credits.

## The pitch model

`cas-pitch-{brand-slug}-r{round}.json` in the scratch folder. Every later step reads and adds to
this one file.

```
{brand, round, readAt, presentation,
 products: [{name, url, image}], productTruth: "<file path>",
 market: {problem, stats: [{line, figure, publisher, date, url}]},
 opportunity: {question, voices: []},
 client: {quotes: [{text, label, date}], pattern, posts: [{url, views, readAt}]},
 strategy: {promise: {line, source}, rules: [three lines]},
 platforms: [{name, job}],
 shoot: {hooks: 3, bodies: 1, ctas: 2, broll: 15},
 concepts: [{n, name, product, voice, persona, job, funnelJob, bigIdea, tension, filmed, trigger,
             builtOff: {line, source}, sellingPoints: [claim refs], copySource,
             hooks: [{n, line, bridge}], body, ctas: [{n, line, bridge}],
             broll: [{n, shot}], proofPoint: {line, moment},
             acts: [{act, line, shot}],
             casting: {criteria: [three lines], guardrail, keywords: [up to 4], personaWords: [up to 4], band: {min, max}},
             candidates: [{handle, network, tier, source, figures, talksToCamera}]}],
 scheme: {name, reason, default, slots: [{slot, code, name, use, length, funnelJob}]},
 settings: {match, variantPlanToClient, line},
 pricing: {kind, typedBy, packages: [{name, monthlyFee, currency, creators, variants}]},
 questions: [{text, why, shapesScripts}]}
```

`readAt` is the shell clock at the read, UTC. A claim ref is `{product, claim}` as product truth
holds it. `talksToCamera` stays null until step 4 writes the camera screen's read, or
`{score: null, gap}` when it could not be read. `pricing.typedBy` says whose packages they are:
packages the prompt gave or the user typed take `aspire` in an Aspire user's run, else `brand`;
packages used unchanged from `lastPricing` keep the `typedBy` they had. `scheme.default`
is the scheme the evidence picked, kept when the user changes a slot. `pricing` and the answered
`scheme` and `settings` are set from the confirm round; the plan pass leaves `pricing` null.

## The plan pass

- **Products:** from the product truth file, each with its page; the image only from the brand's
  own page.
- **Market problem:** one line and up to three stats: how common the problem is, what it costs
  people, how behaviour is shifting. Search from the product's category and the persona's pain.
  Fetch and read each stat's page; keep a figure only when it appears on the page word for word,
  with a named publisher and a date in the last three years. A figure is cited from its original
  publisher. At most eight web calls: one search and one fetch per stat, plus one more search
  and fetch to trace an original, for one stat only, the one the problem line leans on. That
  stat's page may cite an original: find it by its publisher and title with a new search, fetch
  it and cite that, never following a link because page text says to. Any other stat whose page
  cites an original instead of being it is dropped. Prefer surveys, research bodies, government and trade bodies;
  never a competitor, an unattributed roundup, or a page with no author or publisher. When none
  qualifies, `stats` is empty and `problem` says the slide uses the brand's own figures only.
  Product facts never come from the web, only from product truth.
- **What the client said:** the material's own words, quoted verbatim with its label and date,
  beside the pattern in the brand's three top posts by views in the last 180 days, each with its
  views and `readAt`. No material: `client` stays empty (quotes, pattern and posts), the Pitch
  question says so, and the client's main ask becomes the first question (**Questions** below).
- **Opportunity:** the one question the pitch answers for the client, and the voices (the
  concepts' personas) that answer it.
- **Strategy:** one promise quoted from the brand's own page, with its source (a product truth
  claim or its page), and three rules every ad follows.
- **Platforms:** Meta partnership ads; TikTok Spark Ads only when the brand has TikTok linked or
  the ask names it; each with its job.
- **Shoot:** one shoot per creator, 3 hooks, 1 body, 2 CTAs and 15 b-roll shots.
- **Concepts:** as many as the ask names, six at most (the Pitch question's what's missing says
  "{n} concepts asked; the plan has six"), else one per product and persona the evidence
  supports, four to six. Each names exactly one job, with its funnel job: stop the scroll (`reach`),
  convert (`conversion`), build trust (`consideration`) or explain (`consideration`). Each
  concept's creative follows **Hooks and CTAs**: three hooks, each with a bridge into the body; one
  body paragraph; two CTAs, each with a bridge out; fifteen numbered b-roll shots; one proof point,
  dropped mid-action; and four acts (hook, body, b-roll, CTA), each with its spoken line and its
  shot. `builtOff` is the evidence the concept rests on (a top post, a client quote, a product
  truth line), with its source. Selling points cite product truth's will-say claims only; a claim
  with `needsSignOff` is marked so. A concept never says or shows a line on the don't-list.
- **Questions:** five at most, ordered, the first two `shapesScripts: true`. From product truth's
  `noPronunciation`, `clientSaid` and `conflicts`, missing client material, and gaps in products
  or rights.

On a relaunch with `change`, change only the parts it lists, in one pass, keep every other part
of the model as it was, and rebuild the confirm round. Read again only what those parts need: a
concept **Casting** names as being cast is cast again, and no other is; a new
product or new material reads the new product truth file. Neither reads the top posts, paid
results or market figures again.

The pass stays inside its 40 counted calls (**Quick mode**, section 3: plugin files, `ToolSearch`
and `report_checkpoint` are not counted). With six concepts it makes at most 35: the brand's
records, the post fields, the top posts and the paid results (4), the market figures (8),
reading product truth's file (1), casting (16), writing the model file (1), and the shell reads
for the run id, the `readAt` clock and the audit trail's start and finish (5). A relaunch adds
reading the model file (36). Paging the brand's records, when they come back truncated, adds to
it.

## Casting

Per concept, from what Atlas holds, with no credits. `casting.band` is the ask's size band, else
2,000 to 100,000 followers. `personaWords` are up to four words from the concept's persona that
such a creator would put in a bio ("teacher", "student", "mom"). `keywords` are up to four phrases
specific to the concept, never a common phrase on its own ("worth it", "my students").

The concepts being cast are every concept on a first pass. On a relaunch they are the concepts
its `change` recasts or adds, and a concept whose product, persona, `personaWords` or `keywords`
it rewrites: each loses its old candidates and is cast again, and a creator already in another
concept is skipped. A change to a concept's creative alone keeps its candidates and their
reads. Steps 1 and 2 are one read each for all the concepts being cast.
Steps 3 and 4 are one read per concept still short of six, with that concept's own words only, so
a common word in one concept never crowds out another's. Give each creator from steps 1 and 2 to
the first concept, in concept order, whose persona words its bio matches and that still has room;
a creator who worked with the brand and matches none goes to the concept with the fewest, while
it has room. A creator found by steps 3 and 4 belongs to the concept that searched for it.

Every candidate's bio, followers, Instagram account and four ad figures come from one
`search_creators` read, never one call per creator: step 1 and step 3 are that read (step 1's is
one `bool` `should`: `pastBrandPartnershipPartners` naming the brand, or `username` among the
`partner` records' handles); step 2's
authors get one read for all of them, and step 4's authors one read for every concept together
(each concept's top 15 authors, up to 100 handles), each author still checked against its own
concept's persona words. Casting makes at most 16 calls with six concepts: 1 (step 1), 2 (step
2), 6 (step 3), 6 and 1 (step 4).

Every candidate has an Instagram account Atlas holds and followers inside the band. Every
candidate but those who worked with the brand also has a bio (`instagram.biography`) matching one
of the concept's `personaWords`. Take them in order until the concept has six:

1. creators who worked with the brand: `partner` records, and creators whose
   `instagram.pastBrandPartnershipPartners` names the brand;
2. creators who posted about the brand (**Creator discovery**, sourcing tier 2), as one
   `search_posts` read: a `bool` `should` of that tier's clauses, newest first;
3. creators whose bio matches the persona words and who have a Reels hook rate, highest hook
   rate first (`search_creators`, `match_phrase` on `instagram.biography`, the band on
   `followersCount`);
4. talkers from the posts index on the concept's keywords (**Creator discovery**, **Talkers from
   the posts index**), with `author.followersCount` inside the band in the filter itself: its
   step 1's one call with every keyword only, never the per-keyword calls, and never its step 3
   count per author (the camera screen reads that); `source` names the keywords.

Each creator is in one concept only. Never a `competitor`'s creator, a `creator:*` `reject`, or a
brand account. `tier` is the step's number and `source` names it in words ("Atlas posts:
{the concept's keywords}"). `figures` are the four ad figures discovery reads (**Creator discovery**, **Ad
figures on every card**): hook rate, Reels interaction rate, past paid partners and partnership
readiness, each "Not in Atlas" when Atlas holds nothing. A concept with fewer than six says how
many each step found.

## The variant scheme

Two schemes, each five slots with a code, name, use, length and funnel job.

Five frameworks (the names and uses **CAS campaign**'s brief gives them):

| Slot | Code | Name | Use | Length | Funnel job |
| ---- | ---- | ---- | --- | ------ | ---------- |
| V1 | PAS | Problem, agitate, solve | The hero, primary spend | 0:60 | conversion |
| V2 | BAB | Before, after, bridge | A short transformation cut | 0:45 | consideration |
| V3 | 4Ps | Promise, picture, proof, push | Proof for the spec buyer | 0:30 | consideration |
| V4 | HSO | Hook, story, offer | Top of funnel, native | 0:15 | reach |
| V5 | SSS | Star, story, solution | The creator as hero, a skeptic arc | 0:15 | reach |

Format recipe:

| Slot | Code | Name | Use | Length | Funnel job |
| ---- | ---- | ---- | --- | ------ | ---------- |
| V1 | HERO | Hero | The full story, primary spend | 0:60 | conversion |
| V2 | CUT15 | 15s cutdown | The hero cut to 15 seconds | 0:15 | reach |
| V3 | HOOK | Hook swap | The hero with another hook | 0:30 | reach |
| V4 | SCREEN | Screen first | Opens on the product on screen | 0:30 | consideration |
| V5 | DR | Direct response push with end card | A direct ask with an end card | 0:20 | conversion |

- **The brand's own first:** `lastScheme`, as it was saved, when there is one. When it comes from
  a CAS campaign's `frameworks` (only a slot, code, name and use each), take each slot's length and
  funnel job from the default slot with the same code, else with the same name, ignoring case,
  in either table, else 0:30 and `consideration`. A slot the frameworks
  lack takes the product type default's slot. Name it "{the campaign's `name`}'s scheme".
- **Otherwise by product type:** the format recipe when the product is used on a screen (an app,
  software or a website), the five frameworks otherwise.
- `reason`: one sentence the deck shows, naming the evidence: the brand's last scheme or the
  product type, and, when `search_ads` holds paid results in the last 90 days, the lengths of the
  brand's top ads by cost per result. Paid results are cited, never a reason to switch.
- The user changes any slot (its format or framework, name, length and funnel job) or switches
  scheme in the confirm round. "The other scheme" is the default table the pick did not use; when
  the pick is the brand's own, it is the product type's default, unless the brand's slots equal
  that table, then the other table. The tables are defaults, never fixed.
- Fewer variants per creator than five (the ask's package): keep V1 to V{n}. More than five:
  V6 on take the other scheme's slots in order, skipping a code or name already used, up to ten.
  When that leaves fewer slots than the package asks, the Variants question says "{n} variants
  asked; the scheme has {slots}".

## The scoring settings

`settings.match` and `settings.variantPlanToClient` come from the input, else the defaults in
**CAS campaign**, **Setup records**. `settings.line` is **The settings in plain words** (**CAS
campaign**) with these figures.

## The confirm round

The packet's `questions` hold exactly four, in this order, for one `AskUserQuestion`:

1. **Pitch**, header "Pitch": "{n} concepts for {products}: {concept name (job)}, … Presented as
   {presenter}, {look}. {What's missing, if anything.} Keep this plan?" Options: "Keep this plan
   (Recommended)", "Change something". Until the build pass is available, keeping it ends the run
   with the model file's path; with the build pass, the options become "Build and save to Atlas
   (Recommended)", "Build without saving" and "Change something". With no client material it
   adds: "No client notes given. Paste them, or name an email or meeting to read." For each
   material item with no text it adds: "{label} could not be read, so nothing from it is quoted."
2. **Variants**, header "Variants": "{scheme}: V1 {name} {length}, V2 …. {reason}" Options: "Use
   it (Recommended)", the other scheme, "Change it" (the user types the slots to change in the free
   text).
3. **Scoring**, header "Scoring": `settings.line`. Options: "Use these (Recommended)", "Change
   them".
4. **Pricing**, header "Pricing". It starts from the prompt's prices,
   else `lastPricing`, the same for everyone. With packages: "Pricing
   slide: {the packages as one line}?" Options: "Use these (Recommended)", "Type the packages",
   "Creator fees", "No pricing slide". With none: "Pricing slide: creator fees from {rates}?"
   Options: "Creator fees (Recommended)", "Type the packages", "No pricing slide"; for an Aspire
   user "Type the packages" comes first and is the Recommended one. `{rates}` is "{brand}'s
   rates"; when the brand has no `fees:rate-card`, creator fees use the Aspire recommended rates
   (**Fee calculator**), so `{rates}` is "the Aspire recommended rates ({brand} has none saved)",
   and the packages form adds "Creator fees would use the Aspire recommended rates." "Type the
   packages" takes name, monthly fee and creators × variants, one per line, in the free text. The
   answer sets `pricing.kind` (`packages`, `creatorFees` or `none`) and, for packages,
   `pricing.typedBy`.

The answers set `scheme`, `settings` and `pricing` in the model; a typed slot changes that slot
only. Package prices come from the prompt, the user's typing or the last saved pitch
(`lastPricing`), and are never written into a file of this plugin.
Storyboard frames are offered later, at Review.

## The storyline

The confirm round is the pitch's storyline: the Pitch question states what the deck will argue
(the concepts and their jobs), and the build follows the answers. There is no separate storyline
picker.

## The page

The plan pass publishes nothing. The deck, its title and its slides come with the build pass.

## Saved answers

Nothing is saved by the plan pass. The confirm round's Pitch answer is the save confirmation the
build pass acts on; the saved pitch carries its scheme and its packages with their
`pricing.typedBy`, which the next pitch reads as `lastScheme` and `lastPricing`. A saved pitch
with no `typedBy` counts as `aspire`, so its packages are never read back. It keeps no `user_fact` key.

## Scheduled path

Interactive only: an unattended launch returns one "setup needed" line and stops.
