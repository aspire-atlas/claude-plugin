# CAS pitch

A creator ad (CAS) pitch for a brand, written the way the agency's strategist builds one: the
products, the concepts each with one job, the personas, what the client said beside what the
brand's own posts show, sourced market figures, the strategy, the one-shoot plan, each concept's
creative and casting, and the variant scheme with its reason. `atlas-cas-pitch` builds it in
passes: `plan` fills the pitch model from what Atlas holds, the **Product truth** result and the
material the user gave, and returns the one confirm round's questions, writing and publishing
nothing; `build` turns the confirmed model into the creative strategy deck; `revise` changes the
deck; `record` saves the pitch. `atlas-cas-storyboard` draws storyboard frames when Review's Frames
answer asks for them. Export is a later pass. Every page the pitch publishes follows the
**Artifact standard** and the `page-standard` skill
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
| [The casting settings](#the-casting-settings) | The casting settings the confirm round shows |
| [The confirm round](#the-confirm-round) | The four questions, and what each answer sets |
| [The storyline](#the-storyline) | The confirm round is the pitch's storyline |
| [Options](#options) | The two creator options per concept the build pass picks |
| [The deck](#the-deck) | The slides in order, the rules on every slide, pricing, design and build |
| [Storyboard frames](#storyboard-frames) | Four frames per concept, by Claude's sketches or a connected tool |
| [The page](#the-page) | The deck, which the build pass makes |
| [State written to Atlas](#state-written-to-atlas) | What the `record` pass saves |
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
   section 4) and keep them for Review's Frames question (step 7).
2. **Product truth.** Launch `atlas-product-truth` with `job` `cas-pitch`, the products, the
   material, the brand's website (**Onboarding**, The brand's website) and the linked channel's
   website. An email or meeting you read in step 1 goes as a
   `pasted` item with its label and the text you read, so both agents quote the same words and
   it is read once. Keep the result file's path.
3. **Research.** Launch `atlas-cas-pitch` with `pass` `plan` and the inputs below.
4. **Talks to camera.** Screen the candidates this step is given: every candidate with no read
   yet, unless step 5 names others. Launch `atlas-camera-screen` with `job` `pitch`, their handles
   and networks, `question` I13, and `settings.match.talksToCamera` as its `match` (the `{minPosts,
   maxPosts}` object; none when unset), at most 20 handles per launch, one launch per
   batch until each batch has been sent once. Write each read in the file the packet's `file`
   names (**Camera screen**, **In a CAS pitch**), as it is, onto its candidate's `talksToCamera`
   in the model file, replacing any read it had. A handle whose launch fails, stops partial or
   whose file holds no read for it
   gets `{gap: "<why, in a few words>"}` instead, which counts as its read: it is
   never sent again or re-read in this run.
5. **The confirm round.** One `AskUserQuestion` with the packet's four questions (**The confirm
   round**). It is the run's setup reply and its storyline (**Orchestration contract**, section
   2): nothing is asked before it, and there is no Credits question, since the pitch uses no
   credits. "Change something" and "Change them" take the free text. New material or a new
   product in it runs steps 1 and 2 for those items first (a named email or meeting is read, and
   product truth runs again with them added). Then one relaunch of the `plan` pass carries every
   part to change in this round (`change`), step 4 runs for every candidate with no read yet, and
   the round is asked again. When the Options answer changes `settings.match.talksToCamera`, every
   read follows it as **Camera screen**, **Shares and settings** says: a new minimum changes only
   whether a stored read shows "not enough analysed posts", with no new read, and the main thread
   sets the read's `minPosts` and `maxPosts` to the new ones, keeping its shares and `scoredAt`;
   a new `maxPosts` gives step 4 the candidates whose read it would change
   (**Camera screen**, **In a CAS campaign**, **Who is read**). A read with a `gap` stays as it
   is. Before each ask, the main thread adds to the Pitch question's what's missing one line for
   the reads with a `gap` ("No talks to camera read for @a, @b: {gap}"); the plan pass leaves
   that line out. The main thread writes the other answers into the model file
   itself: Variants' typed slots change only those slots; the other scheme rebuilds the slots by
   **The variant scheme**'s package rule from that scheme, with a `reason` naming the switch;
   Options sets each concept's `options` to the two handles the CM typed for it, and Pricing
   sets `pricing`.
6. **Build.** After "Build and save to Atlas" or "Build without saving", launch `atlas-cas-pitch`
   with `pass` `build`. Show the deck's link and three bullets: the concepts, the options and the
   scheme.
7. **Review.** One `AskUserQuestion`, header "Review": "How does the deck look?" Options: "Ready
   (Recommended)", "Change something (type it)", "Re-cast a concept (name it)". When the newest
   build or revise packet carries an `approve-pitch-save` proposal, the first option is "Ready, save to Atlas (Recommended)",
   its description naming what the newest build or revise packet's `approve-pitch-save` proposal
   saves ("The pitch summary and {n} creator options: @a and @b for {concept}, …"), and a fourth
   option "Ready, don't save" follows. Until frames have been drawn, or "Keep text storyboards"
   picked, in this run, the same
   `AskUserQuestion` adds a second question, header "Frames", `{k}` four per concept:
   - **`connections.image` empty:** "Storyboard frames: draw {k} sketch frames, four per concept?
     No credits." Options: "Draw them (Recommended)", "Keep text storyboards".
   - **One or more tools in it:** "Storyboard frames: draw {k} frames? Pick who draws them."
     Options, none marked Recommended: "Claude's sketches (no credits)"; "{tool} (uses your {tool}
     credits and may make a file in your {tool} account)" for each of the first two tools, the second slot reading "Another connected tool
     (name it)" when three or more are connected; "Keep text storyboards".

   Any Frames answer but "Keep text storyboards" runs step 7b. Review's other answer from that
   round is never dropped: a typed change runs first, as `revise` with its words, so step 7b draws
   from the changed acts; any other answer is asked again at the next Review, and the one line
   after the frames says so. The Frames answer is the confirmation: it names the source, the frame count
   and, for a tool, that drawing uses the user's credits on it. The plugin names no tool and sets
   none as a default. A change runs `pass` `revise` with the user's words, then
   asks Review again; a change asking to redraw a concept's frames relaunches step 7b for that
   concept with the run's source. A re-cast relaunches the `plan` pass with `change`
   `[{part: "casting", concept, words, exclude}]`, `concept` the concept's number, `exclude` naming its current options
   (the newest build or revise packet's), which the plan pass adds to the concept's
   `casting.excluded`, runs step 4 for its new candidates, asks the Options question again for
   that concept alone (its candidates and "Which two?"), runs
   `revise` with `recast` naming the concept, then asks Review again, naming the new proposal's
   creators.

   **7b. Storyboard frames.** Launch `atlas-cas-storyboard` with `job` `cas-pitch`, `modelFile`,
   `source` (`claude`, or the tool's `provider` from `connections.image`), `concepts` and, for a tool,
   `approved.write` true from the Frames answer, with the standard budget. Claude's sketches take
   every concept (or the one to redraw) in one launch; a tool takes at most two concepts a launch,
   so launch it again for the next two until every concept is drawn. Then run `revise` with `frames: true`, say in one line how many frames were
   drawn, by whom, and any act left as text, and ask Review again without the Frames question.
8. **Save.** After "Ready, save to Atlas", launch `pass` `record` with `approved` naming the
   proposal that answer named and its items. That answer is the save's `AskUserQuestion`
   (**Orchestration contract**, section 7): it names what the batch saves, and it is asked again
   after every change or re-cast, so no creator is saved that the user did not see named. "Ready",
   "Ready, don't save" and "Build without saving" end after Review with the deck's link and write
   nothing. After a save, a later change or re-cast in the same run is a new round (**State
   written to Atlas**, One save per round).

The plan pass's inputs: the tool prefix, the brand profile id and slug, `pass` `plan`,
`productTruth` (the result file's path), `material` (as given to product truth, with its text),
`ask` (the prompt's own words: products, concept count, package, market, anything else it names),
`round` (`1`, or `n+1` with the newest saved summary whose `detail.pitchKind` is `cas`; PPA pitches
do not count), `presentation` (**PPA pitch**, **Who presents it**; the brand-team defaults unless
**Aspire users** applies), `aspireUser`, `settings`
(the brand's newest CAS campaign's `match.talksToCamera`, `match.competitors` and `variantPlanToClient`, else none; never an older `match`'s weights or bands), `lastScheme` (the
scheme of the brand's newest saved CAS pitch, else its newest CAS campaign's `frameworks`, else
none), `lastPricing` (the packages on the brand's newest saved CAS pitch when their `typedBy` is
`brand`, else none: packages an Aspire user typed are typed again each pitch), and `change`
(on a relaunch from the confirm round: a list of `{part, words}`, one per part the user changed in
that round; on a re-cast from Review (step 7): `[{part: "casting", concept, words, exclude}]`, `concept`
the concept's number and `exclude` its current options; default none). The brand's CAS campaign is one whose `profileId` is this profile, else
one saved with no `profileId`, never another profile's (**CAS campaign**, **Setup records**).

The `build`, `revise` and `record` passes take the tool prefix, the profile id and slug, `pass`,
`modelFile` (the model file with the confirm round's answers applied), `productTruth`,
`presentation`, `aspireUser`, `recipient` (`leadership` unless the ask names another reader) and
`save` (true when the Pitch answer was "Build and save to Atlas"). `revise` adds `deck` (the build
packet's `file`) and either `words` (the user's words), `recast` (the concept re-cast) or
`frames: true` (after step 7b); `record` adds `deck` and `approved`.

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
- The brand's linked accounts: `list_channels` once, keeping its `instagram` connections and its
  `tiktok` or `tiktok_one` ones (both network `tiktok`), each with its `platformAccountId`, then
  one `search_creators` read with `externalId` among those ids for their handles (`username`).
- The brand's own top posts: `search_posts` on those linked handles, last 180 days, by views.
  With no linked handle found, on `author.username` for the handle the ask names as the brand's, else the
  one `brand:business-context` holds, on one network only (the one the ask or business context
  names with it, else Instagram); never a lookup, so no credits. Atlas holds none: `client.posts`
  stays empty.
- Paid results: `search_ads`, last 90 days, for the lengths of the top ads by cost per result.
- Casting: `search_creators` and `search_posts` (**Casting**).
- Market figures: web search and web fetch (**The plan pass**, Market problem).
- Never `search_creator_marketplace`, `lookup_creators`, `lookup_posts` or
  `start_business_discovery`: the pitch uses no credits.

## The pitch model

`cas-pitch-{brand-slug}-r{round}.json` in the scratch folder. Every later step reads and adds to
this one file.

```
{brand, round, readAt, presentation, brandAccount: {network, schema, entityId, handle},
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
             acts: [{act, line, shot, frame}],
             casting: {criteria: [three lines], guardrail, keywords: [up to 4], personaWords: [up to 4], band: {min, max}, excluded: [handles]},
             candidates: [{handle, network, step, source, figures, talksToCamera}],
             options: [the two handles the CM picked]}],
 scheme: {name, reason, default, slots: [{slot, code, name, use, length, funnelJob}]},
 settings: {match, variantPlanToClient, line}, frameFile,
 pricing: {kind, typedBy, packages: [{name, monthlyFee, currency, creators, variants}]},
 questions: [{text, why, shapesScripts}]}
```

`readAt` is the shell clock at the read, UTC. `brandAccount` is the brand's own account, the
summary's save anchor (**State written to Atlas**). The plan pass sets it once (**The data
read**), and a relaunch keeps it:

- **Linked:** the first Instagram connection from `list_channels`, else the first TikTok one:
  `network` and `schema` `instagram` or `tiktok`, `entityId` its `platformAccountId` (the
  network's own id), and its handle from the `search_creators` read (null when Atlas holds none),
  whether or not Atlas holds its posts.
- **None linked:** null, even when the `author.username` read finds posts: a handle that is not
  linked is never checked, so the save never rests on it. The Pitch question then offers no save
  (**The confirm round**). A claim ref is `{product, claim}` as product truth
holds it. An act's `frame` is null until `atlas-cas-storyboard` writes `{path, bytes, kind,
source}` (**Storyboard frames**), and `frameFile` is null until it makes the tool's one file. `talksToCamera` stays null until step 4 writes the camera screen's read, or
`{gap}` when it could not be read. `options` stays empty until the CM answers the Options
question. `pricing.typedBy` says whose packages they are:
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
  beside the pattern in the brand's three top posts by views in the last 180 days (**The data
  read**), each with its views and `readAt`. No material: `client.quotes` stays empty while the posts
  and their pattern are still read and kept (slide 2 shows them), the Pitch question says so, and the client's main ask becomes the first question
  (**Questions** below). No brand posts: `client.posts` and `pattern` stay empty, and the Pitch question says so.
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
and `report_checkpoint` are not counted). With six concepts it makes at most 37: the brand's
records, the linked accounts and their handles, the post fields, the top posts and the paid
results (6), the market figures (8),
reading product truth's file (1), casting (16), writing the model file (1), and the shell reads
for the run id, the `readAt` clock and the audit trail's start and finish (5). A relaunch adds
reading the model file (38). Paging the brand's records, when they come back truncated, adds to
it.

## Casting

Per concept, from what Atlas holds, with no credits. `casting.band` is the ask's size band, else
2,000 to 100,000 followers. `personaWords` are up to four words from the concept's persona that
such a creator would put in a bio ("teacher", "student", "mom"). `keywords` are up to four phrases
specific to the concept, never a common phrase on its own ("worth it", "my students").

The concepts being cast are every concept on a first pass. On a relaunch they are the concepts
its `change` recasts or adds, and a concept whose product, persona, `personaWords` or `keywords`
it rewrites: each loses its old candidates and is cast again, and a creator already in another
concept is skipped. A re-cast from Review first adds its `exclude` handles, and any handle its words ask to
drop, to the concept's `casting.excluded`, which only grows; casting the concept always skips
every handle there, so no re-cast hands back options the client already saw. A candidate found
again keeps its talks to camera read. A change to a concept's creative alone keeps its candidates and their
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
brand account. `step` is the casting step's number and `source` names it in words ("Atlas posts:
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

## The casting settings

`settings.match` and `settings.variantPlanToClient` come from the input, else the defaults in
**CAS campaign**, **Setup records**. `settings.line` is **The settings in plain words** (**CAS
campaign**) with these figures.

## The confirm round

The packet's `questions` hold exactly four, in this order, for one `AskUserQuestion`:

1. **Pitch**, header "Pitch": "{n} concepts for {products}: {concept name (job)}, … Presented as
   {presenter}, {look}. {What's missing, if anything.} Keep this plan?" Options: "Build and save
   to Atlas (Recommended)", "Build without saving", "Change something". With no client material it
   adds: "No client notes given. Paste them, or name an email or meeting to read." With no brand
   posts it adds: "Atlas holds no posts from {brand}'s account." With no `brandAccount` it adds:
   "{brand} has no Instagram or TikTok linked in Atlas, so the pitch can't be saved. Link one, then
   run the pitch again.", and leaves "Build and save to Atlas" out, so "Build without saving
   (Recommended)" comes first. For each material item with no
   text it adds: "{label} could not be read, so nothing from it is quoted."
2. **Variants**, header "Variants": "{scheme}: V1 {name} {length}, V2 …. {reason}" Options: "Use
   it (Recommended)", the other scheme, "Change it" (the user types the slots to change in the free
   text).
3. **Options**, header "Options": per concept, its candidates in follower count order, each with
   the four ad figures, the talks to camera read (or "not enough analysed posts") and any "Works
   with {competitor}" line, then "Casting settings: {settings.line}. Which two creators per
   concept?" Options: "Type two per concept", "Change the settings". The CM types the handles,
   or the settings to change, in the free text. No option is marked Recommended, and the question
   never orders, labels or suggests a candidate.
4. **Pricing**, header "Pricing". It starts from the prompt's prices,
   else `lastPricing`, the same for everyone. With packages: "Pricing
   slide: {the packages as one line}?" Options: "Use these (Recommended)", "Type the packages",
   "Creator fees", "No pricing slide". With none: "Pricing slide: creator fees from {rates}?"
   Options: "Creator fees (Recommended)", "Type the packages", "No pricing slide". For an Aspire
   user with none it reads "Pricing slide: type {brand}'s packages, or creator fees from
   {rates}?", with "Type the packages (Recommended)" first. `{rates}` is "{brand}'s
   rates"; when the brand has no `fees:rate-card`, creator fees use the Aspire recommended rates
   (**Fee calculator**), so `{rates}` is "the Aspire recommended rates ({brand} has none saved)",
   and the packages form adds "Creator fees would use the Aspire recommended rates." "Type the
   packages" takes name, monthly fee and creators × variants, one per line, in the free text. The
   answer sets `pricing.kind` (`packages`, `creatorFees` or `none`) and, for packages,
   `pricing.typedBy`.

The answers set `scheme`, `settings` and `pricing` in the model; a typed slot changes that slot
only. Package prices come from the prompt, the user's typing or the last saved pitch
(`lastPricing`), and are never written into a file of this plugin.

## The storyline

The confirm round is the pitch's storyline: the Pitch question states what the deck will argue
(the concepts and their jobs), and the build follows the answers. There is no separate storyline
picker.

## Options

The build pass picks two creator options per concept, the creators the client chooses between,
from the concept's candidates and their talks to camera reads.

- **Read:** the model holds no followers or brand records, so read the brand's current
  `competitor` and `partner` records with `get_brand_context` (paged with `search_calibrations`
  when `truncated`), and every candidate's creator record with `search_creators`, one call per 100
  handles, with the four ad figures (**Creator discovery**, **Ad figures on every card**).
- **No score.** Atlas may return a match score for a candidate; the pitch never shows it, sorts by
  it, or picks by it (**CAS campaign**, **Creator Selection**, **Evidence instead of a score**).
- **Pick:** the two options per concept are the CM's, from the model's `options`. The plan pass
  lists, per concept, the candidates who can be one (an Instagram account Atlas holds, and not
  moved to Excluded by the `competitors` setting `exclude`), in follower count order, each with
  the four ad figures, the talks to camera read, and any "Works with {competitor}" line, and the
  confirm round's Options question asks the CM to pick two per concept. The pitch ranks no one,
  keeps no hidden order or weakness per candidate, and makes no call on any candidate.
- **Fewer than two:** the concept shows the options it has and "Only {n} option for {concept}"
  ("No option for {concept}" with none, and how many each casting step found). This is common,
  so the slide states it plainly and keeps its layout.
- **Missing data:** a figure Atlas does not hold shows "—"; a talks to camera read with a `gap`, or
  under the minimum, shows "not enough analysed posts". The creator stays either way.
- **Top posts:** three per option, by views, one `search_posts` call per option on its handle:
  permalink, views and `readAt`.

Each option keeps the casting `step` and `source` that found it in the slide model, so the deck
says where each option came from.

## The deck

The CAS creative strategy deck: 16:9 slides, in this order. A slide that repeats does so per
concept, in concept order (9, 10 and 11 for concept 1, then for concept 2, and so on).

| # | Slide | Repeats | Left out when |
| - | ----- | ------- | ------------- |
| 1 | Cover: concepts, creator options, variants | Once | Never |
| 2 | The market problem: the problem line, up to three stats each with publisher, date and link, and the brand's three top posts, each with its views | Once | Never; the posts drop out when `client.posts` is empty |
| 3 | The opportunity: the "How can we…" question and the voices | Once | Never |
| 4 | What you told us: the client's words verbatim in quotation marks, beside the pattern in the brand's three top posts, each with its views | Once | No client material. With no brand posts it shows the words alone and "Atlas holds no posts from {brand}'s account" |
| 5 | The strategy: the promise, quoted with its source, and the three rules | Once | Never |
| 6 | Where it runs: each platform and its job | Once | Never |
| 7 | One shoot: 3 hooks + 1 body + 2 CTAs + 15 b-roll = 21 assets, into the variants | Once | Never |
| 8 | Concepts, each with its one job | Once | Never |
| 9 | Concept page: who it's for, the big idea, what gets filmed, the trigger, what it's built off with its source, the selling points with their claim sources, where the copy came from | Per concept | Never |
| 10 | Storyboard: the four acts (hook, body, b-roll, CTA), each with its spoken line and shot. An act with a `frame` shows it above its line and shot, each frame up to 28cqw tall in one row of four, all four shrunk together until every line and shot fits above the footer, with "Illustration, not the final creator or look" under it; the speaker notes say who drew them ("Claude's sketches" or the tool's name). An act with none shows as text | Per concept | Never |
| 11 | Casting: the three casting criteria and the guardrail, then the options (**Options**), each with followers, talks to camera /100, Reels hook rate, Reels interaction rate, paid history, partnership readiness, a fit paragraph ending "Weakness: …", the `step` label, and three top posts with views | Per concept | Never |
| 12 | The variant grid: the scheme's name and reason, then every variant with length, hook, body, b-roll and CTA, by number from the one-shoot list. A part left out on purpose reads "None" | Once | Never |
| 13 | What the ads will and won't say | Once | Never |
| 14 | Pricing | Once | `pricing.kind` is `none` |
| 15 | What we need from you: the model's questions, the first two marked as shaping the scripts most | Once | Never |
| 16 | Thank you | Once | Never |

Slide 13 holds the will-say lines with their page sources, each line that needs sign-off marked
so; the won't-say lines with their sources; the pages not read, or read only in part, with their
reasons; and "{brand} signs both off before anything is filmed".

**Rules on every slide.**

- Every stat, view count and quoted line names its source on the same slide: the publisher and
  date, the brand's page, the client's material by label and date, or "Atlas, read {date}".
- Every Atlas figure carries the date it was read. The first casting slide says that "—" means
  Atlas holds no data for it.
- No agency-only data: no budget-vs-target, no score of any kind, and no fee except on the
  pricing slide when `pricing.kind` is `creatorFees`. The options show their figures, not their score.
- Never a guessed number, a stock or generated product image, or an image from anywhere but Atlas
  media or the brand's own site. The one exception is slide 10's storyboard frames, each labelled
  as an illustration (**Storyboard frames**).

**Pricing**, from the model's `pricing`; no price is ever written in a plugin file.

- `packages`: each package's name, monthly fee with its currency, and creators × variants, as
  given, plus "Creator fees are billed at cost".
- `creatorFees`: per **PPA pitch**, **Commercials**: each option's fee from the fee calculator at
  open, target and max, priced as one Instagram Reel, labelled "forecast, not a quote", with the
  rate label and currency. A creator with no fee basis shows no fee and is named in the footnote.

**Design.** The slide design, chrome, looks and voices are **PPA pitch**'s (**Design**, **Chrome on
every slide**, **Voice**, **Who presents it**), read there and never copied, with these changes.
The cover and thank you are dark, every other slide light. The eyebrow section and program label
say "Creator ads" where **PPA pitch** says "Partnership ads". The deck's own fixed headlines:

| Slot | `agency` | `brand_team` |
| ---- | -------- | ------------ |
| Cover | "{n} concepts. {m} creator options. One shoot each." | Same |
| Slide 4 | "What you told us." | "What the brief says." |
| Slide 13 | "What the ads will and won't say." | Same |
| Slide 14 | "What it costs." | Same |
| Slide 15 | "What we need from you." | "What we need decided." |
| Slide 16 | "Thank you." | Same |

**Build.** Per **PPA pitch**, **The build**, steps 2 to 5: the slide model
`cas-pitch-deck-{brand-slug}-r{round}.json` in the scratch folder, one entry per slide with its
`sources`; the render; the check before publishing; the publish, titled "{Brand} Creative
Strategy" (from round 2, "{Brand} Creative Strategy, round {N}"), icon `slides`, republished to the
same path on every revision. Images follow **Creator card**, **Images**; without Pillow there are
none, and Data gaps says so.

## Storyboard frames

`atlas-cas-storyboard` draws them, only from step 7b: four frames per concept it is given, one per
act, at 9:16, and at most 24 per run (six concepts).

- **The character:** one fixed description per concept, written once from its persona: age range,
  look, clothes and setting. Every frame of the concept uses it.
- **Never in a frame:** a real person, a creator's likeness, a brand logo, or text. The product is
  described from its product truth page, never drawn as a packshot.
- **The shot:** each frame follows its act's `shot` (close-up, medium shot, screen close-up, hands).

**Claude's sketches** (`source` `claude`; no credits, no connector): one SVG per frame, viewBox
`0 0 270 480`, in a flat illustration style. The character is one `<symbol id="c{n}-character">`,
copied word for word into each of the concept's four files and placed with `<use>`, so the person
is the same in each; the head overlaps the body's neckline, so no gap shows. Shapes, paths,
gradients, `symbol` and `use` only: no `<text>`, `<image>`, `<script>`, `<foreignObject>`, event
attribute or link outside the file. Each is saved as `cas-frame-{brand-slug}-r{round}-c{n}-{act}.svg`
in the scratch folder.

**A connected tool** (`source` its provider): load only that tool's own tools that draw an image,
and those it needs first to draw one (an account check, one file to draw in, and any session the tool needs before drawing), with
`ToolSearch`; never one that connects, shares, publishes or deletes. A pitch makes one such file:
the first launch writes its id to the model's `frameFile`, and every later launch draws in it.
Ask for each image at 9:16 (540 × 960, or the tool's nearest 9:16 size). Every prompt holds the act's shot and spoken line, the concept's setting and the fixed
character description, word for word, and asks for an illustration with no text, logo or real
person. Once a concept's four frames are made, since their links can expire, run the **Images**
snippet (**Creator card**) once on all four as `--quality=80 --format=jpeg 'post@270=<link>'`, a
JPEG of up to 540 × 960 each, redirected to `frames.jsonl`, then save the four in act order with
this command, which writes each row's bytes and skips a failed one:

```bash
python3 -c 'import sys, json, base64
for line, name in zip(open(sys.argv[1]), sys.argv[2:]):
    r = json.loads(line)
    if r.get("ok"): open(name, "wb").write(base64.b64decode(r["dataUri"].split(",", 1)[1]))' \
  frames.jsonl cas-frame-{brand-slug}-r{round}-c{n}-{hook,body,broll,cta}.jpg
```

A tool
that saves the image to a file itself gives the snippet that file (`file://`); one that returns the
image only inline (a picture or base64 text), with no link or file, can't be saved, since a data
URI is never retyped: when the tool's first frame comes back that way, draw nothing more with it,
and every act stays as text under Data gaps. Check each frame's shape from the
snippet's own row (`srcWidth` and `srcHeight` 9:16 within 2%, `width` at least 270), then look at
each saved JPEG with `Read` for text, a logo or a real person. A frame that fails (refused, timed
out, the wrong shape, or text, a logo or a real person in it) gets one
retry, never more; it then stays as text and is named under Data gaps. Without
Pillow, draw nothing with the tool: every act stays as text, and tell the user that Pillow is
needed to use their tool. Never install anything.

**In the model and the deck.** Each frame goes into its act's `frame`: `{path, bytes, kind,
source}`, `kind` `svg` or `jpeg`, `bytes` the length of its data URI. `revise` with `frames: true`
puts each on slide 10 as an `<img>` data URI (an SVG as `data:image/svg+xml;base64,…`), so no
frame's ids reach the page. Frames count toward **Images**' 8 MB: a frame that would take the
deck past it stays as text and is named under Data gaps. When a later change rewrites an act's
line or shot, `revise` writes the new line and shot into the model file and clears that act's
`frame` there and on slide 10, where the act then shows as text until it is redrawn from the new
words.

## The page

The plan pass publishes nothing. The build pass publishes the deck (**The deck**), and `revise`
republishes it to the same link.

## State written to Atlas

The `record` pass saves the pitch once, after Review's "Ready, save to Atlas", under **PPA pitch**, **State
written to Atlas**, so CAS setup's C0 and the next round read it as they read a PPA pitch:
`append_insights`, `runKey` `ppa-pitch-{profile}-cas-r{round}-{YYYY-MM-DD}`, role `account_review`
(the `cas-` segment keeps it apart from a PPA round saved the same day).

- **One `cast` finding per option**, as **PPA pitch** writes them, plus `detail.pitchKind` `cas`,
  `concept` (its name), `option` `{step, source}` and `talksToCamera`. `idempotencyKey`
  `{runKey}-{entityId}-{concept-slug}`.
- **One `summary` finding**, as **PPA pitch** writes it, plus `detail.pitchKind` `cas`;
  `concepts`, each with name, product, job, funnelJob, persona, tension, trigger, `castingFilter`
  (its three casting criteria joined), `casting` (`keywords`, `personaWords`, `band`) and
  `creatorsNeeded` (1, or what the ask named: the two options are a choice for one creator);
  `scheme`; `settings` (`match`, `variantPlanToClient`); `pricing` with its `typedBy`;
  `productTruth`, per product: claims, don't-list, pronunciation, conflicts and pages not read,
  with `readAt`, never the material's text; `questions`; and `pitchPage`. `idempotencyKey`
  `{runKey}-summary`, never a PPA pitch's key: the full `runKey` keeps the profile and the date in
  every key, so no other brand's or day's pitch can match it. Its anchor is the model's
  `brandAccount` (`schema`, `entityKind` `account`, `entityId`). Never a creator's account: their
  profile and vetting would read a brand's pitch as a finding about them. With no `brandAccount`
  (**The pitch model**) the save is never offered, and `record` still checks, writes nothing and
  returns "Nothing saved: Atlas holds no {brand} account to save the pitch on."
- **The proposal:** the build or revise packet's `approve-pitch-save`, level `write`, its items
  the summary and each option, returned only when `save` is true and the model holds a `brandAccount`. Review's "Ready, save to
  Atlas", whose description names those items, is its confirmation; the Pitch answer only says a
  save will be offered.
- **One save per round:** a round's `runKey` is saved once. When the user asks for a change or a
  re-cast after `record` has saved, the main thread first sets `round` to n+1 in the model file,
  which keeps its path, and a re-cast's `plan` relaunch reads that file and keeps its `round`, so
  the next build or revise packet's proposal and the next save use a new `runKey`. C0 reads only the newest summary's round, so it
  never reads the options the user dropped next to the new ones.

## Saved answers

Nothing is saved by the plan, build or revise pass; `record` saves the pitch (**State written to
Atlas**). The next pitch reads its scheme and packages as `lastScheme` and `lastPricing`. A saved
pitch with no `typedBy` counts as `aspire`, so its packages are never read back. It keeps no
`user_fact` key.

## Scheduled path

Interactive only: an unattended launch returns one "setup needed" line and stops.
