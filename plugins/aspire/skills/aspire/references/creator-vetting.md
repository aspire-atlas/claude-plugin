# Creator vetting reference

Shared by the `atlas-creator-vetting` agent and the **Creator vetting** section of SKILL.md.
Holds the setup interview, getting the list, the per-run questions, the checks, the
evidence rule, the feedback loop that records the team's decision on each creator, the state
written to Atlas, and the page.

The main thread's part of this flow, moved from `SKILL.md` (only pointers changed). A bold section name
in it (**Readouts**, **Guardrails**, Phase 5) is found through `SKILL.md`'s **Sections** index.
**Reading the review Sheet**, **Applicant reviews**, and **Scheduled screening** are in **Applicant
screening**.

## Contents

- [Creator vetting (the evidence on a list of creators)](#creator-vetting-the-evidence-on-a-list-of-creators)
- [Why the vetting agent exists](#why-the-vetting-agent-exists)
- [Setup: define what fit means, once, for everyone](#setup-define-what-fit-means-once-for-everyone)
- [Getting the list](#getting-the-list)
- [Per-run questions](#per-run-questions)
- [Main thread: the run](#main-thread-the-run)
- [The checks](#the-checks)
- [The findings behind the checks](#the-findings-behind-the-checks)
- [Evidence, no verdicts](#evidence-no-verdicts)
- [The feedback loop](#the-feedback-loop)
- [State written to Atlas](#state-written-to-atlas)
- [The page](#the-page)
- [Creator-ads lanes (CAS campaigns)](#creator-ads-lanes-cas-campaigns)
- [Atlas quirks that apply here](#atlas-quirks-that-apply-here)

## Creator vetting (the evidence on a list of creators)

Trigger when the user has a list of creators to decide on: a CSV export from Aspire, pasted
handles, or "the creators in our Aspire program" ("vet these creators", "which of these should we
approve", "screen these applicants"). Requires a brand profile. Interactive only, except the
**Scheduled screening** of an applicant review's new applicants: never schedule anything else, and
without `AskUserQuestion` outside that, say vetting needs a person to supply the list and make the
decision, and stop. One creator in depth is **Creator profile**; new creators, **Creator discovery**.
Before anything, read this file (**Setup**, **Getting the list**,
**Per-run questions**, **Main thread: the run**, **The feedback loop**) and follow it.

### Setup

V1 to V4, one at a time, one batch confirmation. A campaign's criteria need no setup, and nor does
an applicant review, which replaces V1 to V4 (**R2 options** below). When vetting setup is missing,
get the list (R1) first, so a campaign's applicants are known before V1 to V4 are offered. Every
question is asked exactly as worded in the reference, at most four per call (**Guardrails**). An
interactive run's reader and save choice go on `lastrun:creator-vetting`, or
`lastrun:creator-vetting-{slug}` for a campaign (**Orchestration contract**, **2**, Saved
answers).

### Run

Per **Main thread: the run**: the list (R1), what Atlas holds, R2 to R4 in one call, R5 once the
criteria source is settled, then `atlas-creator-vetting` in batches of 100 (25 with a visual
check). Relay the page and counts in text (cards only on request); offer to add the creators the
team decides on to the shortlist.

### Feedback: record the team's decision on each creator

Every run ends with F1 to F3 (the agent's or yours, before anything else), and F4 after a free-text
visual check's last batch. F1 confirms its own write; notes are shown worded before saving.
Supersedes and retractions are the main thread's, one Destructive tools confirmation each. Feedback
outside a run: "Save this about @handle for future vetting and discovery?"

### Scheduled screening of applicants

A scheduled task screens an applicant review's new applicants, 100 at a time, under the standing
approval **Applicant review**, **Scheduled screening setup** saves: an unattended run naming a
review goes to **Scheduled screening**, any other stops. It never asks and never decides: it
records the evidence, and every applicant waits for a person's decision.

## Why the vetting agent exists

Vetting starts from a list the team already has (applicants, an Aspire export, an agency's list)
and gathers, for every handle, the evidence against the brand's own saved criteria and red lines:
each criterion met, not met, or no data, with the posts or fields it rests on, and each post that
hits a red line. It gives no creator a score, a rank, or a call, and flags no one: the plugin
directory refuses a plugin that scores, ranks, or flags a named person for a decision about them
(**Evidence, no verdicts**). The team decides on each creator, and their decisions are saved as
calibrations and the evidence as insights, so no creator is vetted blind twice. A person supplies
the list and makes every decision; the one scheduled run is **Scheduled screening** above, which
gathers evidence only. Anywhere else, without `AskUserQuestion`, say in one line that vetting needs
a person to supply the list and make the decision, and stop.

## Setup: define what fit means, once, for everyone

Before asking anything, call `search_calibrations` (no filter, limit 100 per page, paged to the
end, `includeSuperseded: true`) and skip any question whose key is already occupied. Write
answers with `append_calibration`, `provenance: "interview"`, `statement` under 280 characters,
prose in `detail`.

| # | Question (via `AskUserQuestion`) | Options | kind | key | detail |
| - | -------------------------------- | ------- | ---- | --- | ------ |
| V1 | What should vetting check each creator against for {brand}? One line per thing to check. | Three starters drawn from `brand:summary`, `brand:business-context`, and any `campaign:*-criteria` already saved (for example "Home cooks who teach, 10K to 250K followers, US"); the free text field carries the real answer | `guideline` | `vetting:criteria` | `{concern: "requirement", appliesTo: ["creator-vetting"], body: "<one line per criterion: archetype and audience, networks, follower range, market, content>"}` |
| V2 | What order should the page list creators in? | 1) The order the list came in (Recommended); 2) Follower count, high to low; 3) Name, A to Z; 4) Date added to Aspire, newest first | `guideline` | `vetting:order` | `{concern: "preference", appliesTo: ["creator-vetting"], body: "order: <list | followers | name | added>"}` |
| V3 | Which posts should vetting report for brand safety? | 1) Standard: posts Atlas rates above low risk in the industry brand-safety categories, and posts that hit our red lines (Recommended); 2) Family-safe: also posts with alcohol, mild profanity, or risky stunts; 3) Our own list (type it) | `guideline` | `vetting:safety-scope` | `{concern: "requirement", appliesTo: ["creator-vetting"], body: "<scope>"}` |
| V4 | Which of these should vetting check and report for every creator? (multiSelect) | 1) A paid partnership with a saved competitor in the last 90 days; 2) Paid posts without a disclosure; 3) Engagement far under accounts of the same follower count; 4) No posts in the last 60 days | `guideline` | `vetting:hard-rejects` | `{concern: "requirement", appliesTo: ["creator-vetting"], body: "<one rule per line>"}` |

Rules:

- One `AskUserQuestion` per question, in order, never plain text. The tool adds its own free
  text field; never add "Other" or "Skip".
- V1 carries the web research option (SKILL.md Phase 5 rules) when the brand has no
  `brand:summary`. V3 and V4 may be declined; a declined question is written as kind
  `decline` with the same key, so it is never asked again. V1 and V2 cannot be declined.
- The key `vetting:hard-rejects` keeps its name so saved setups still load, but its rules only
  name what to check and report: none decides anything about a creator. A `vetting:thresholds`
  record saved before vetting stopped scoring is never read and never asked again.
- V3: call `get_brand_instruction` with `agentType: "brand_safety"` first. If an instruction
  exists, quote its first line in the question text and make option 1 "Use the saved brand
  safety instruction (Recommended)". Never call `set_brand_instruction` from this flow.
- Name the brand red lines (**Atlas tools**, Calibration kinds) and saved `competitor` records in V3's and V4's question text, so the
  user sees they already apply and only adds to them.
- Confirm the batch once with `AskUserQuestion` ("Save this vetting setup for {brand}? Every
  teammate's vetting will use it."), then write the records. A `key-exists` follows the
  Phase 5 supersede rule with its own confirmation. Calibrations are organization-wide; say so
  in the confirmation when the organization has more than one profile.

**When setup is done.** Setup is done when `vetting:criteria` and `vetting:order` exist and
`vetting:safety-scope` and `vetting:hard-rejects` are each saved or recorded as a `decline`; the
main thread then skips to the run. A run against a campaign's criteria needs no setup: it uses
`vetting:order` when saved, else the order the list came in, said on the page. The main thread may
offer V2 alone; it is not required. Otherwise it asks the missing questions V1 to V4, one
`AskUserQuestion` each, in order, then confirms the batch once and writes the records.

**Keys starting `vetting:` belong to creator vetting only**, like `review:` keys belong to
content review. Every other flow drops them. Keys starting `applicantreview:` belong to the
applicant review; vetting reads them only for the review R2 named (**Applicant reviews**).

## Getting the list

The main thread gets the list; the agent never asks for it. The sources, offered in R1:

1. **Upload a CSV export from Aspire** (Recommended). The user attaches the file, or gives its
   path. Read it with the **Applicant CSV snippet**, which cuts no
   long line and leaves out payment and tax data; the import reuses its rows. With no Python, read
   it with the `Read` tool, and an applicant export is not imported. Find the handle columns by header, case-insensitive:
   `instagram`, `instagram handle`, `instagram username`, `tiktok`, `tiktok handle`,
   `tiktok username`, `handle`, `username`, `social`, `profile url`, or a column whose values
   are profile URLs. Take the name column (`name`, `creator`, `full name`) for display. Keep
   the file and every other column: when the list is a campaign's applicants (**Applicant
   reviews**), the contact details and form answers are imported with each applicant (**Applicant
   review**, **Importing applicants**). An Excel file: ask for it saved as CSV. Show what was found
   before going on ("42 rows: 38 Instagram handles, 11 TikTok handles, 3 rows with no handle") and
   which columns were used; an applicant export's full found-and-missing report comes at the import.
2. **Paste handles.** One per line or comma separated, `@handle`, a bare handle, or a profile
   URL. A bare handle with no network asks the network once for the whole list (Instagram /
   TikTok / Both).
3. **Pull the current list from the Aspire app.** Only when a browser tool is available in
   the session. Ask the user which list (a program, a campaign, a group), open the Aspire app
   in the browser, and let the user sign in themselves: never type, read, or store a password
   or a one-time code, and never sign in on their behalf. Once signed in, go to the list the
   user named and use the app's own CSV export when it offers one; otherwise read the handles
   off the table, page by page. Read only: never change a creator's status, send a message, or
   click anything that writes. No browser tool, or the sign in fails: say so in one line and
   offer options 1 and 2, with the steps to export the list as CSV from the Aspire app.
4. **The applicant review's Sheet.** Offered, read, and turned into the list per **Reading the
   review Sheet**.

Normalizing, for every source:

- Strip `@`, whitespace, and URL parts (`instagram.com/{handle}`, `tiktok.com/@{handle}`);
  lowercase. Instagram and TikTok only; YouTube and other networks are listed as not vetted
  ("Atlas doesn't hold YouTube creators yet").
- One entry per network and handle. A creator with both handles is one row with two
  channels, vetted on each and shown on one card with each channel's evidence.
- Drop the brand's own handles and say so. A saved `competitor` handle is shown as "Saved as a
  competitor" with no further checks, and the decision stays the team's.
- At most 100 creators per run, the Atlas lookup cap, and 25 when a visual check runs. A longer list
  is split into runs of that size in file order, each with its own page; say how many runs it will
  take, and run one at a time. Each part of a split list gets its own name and slug, "{list name}
  (part {n} of {k})" and `{slug}-part-{n}`, so each run has its own `runKey`, idempotency keys, page
  title, and `listName`.
- Give the list a short name for the run and the page (the file name, the Aspire list name,
  the review Sheet's title, or "pasted list"), and a slug from it, lowercase and hyphenated.

## Per-run questions

Asked by the main thread for every run, in one `AskUserQuestion` call when they fit (the tool
takes up to four questions), skipping any the user already answered.

| # | Question | Options |
| - | -------- | ------- |
| R1 | Where's the list of creators? | 1) Upload a CSV export from Aspire (Recommended); 2) Paste the handles; 3) Pull it from the Aspire app (you'll sign in yourself) (only when a browser tool is available); 4) The applicant review's Sheet (only when the review's Sheet has applicant rows, and then Recommended in place of option 1) |
| R2 | Vet them against what? | 1) {brand}'s vetting criteria (Recommended); 2) The {campaign} campaign's criteria (one option per saved `campaign:*-criteria`, up to two); 3) The {campaign} applicant review (one option per applicant review saved for this profile). Ordered per **R2 options** |
| R3 | {n} of these creators aren't in Atlas yet. Fetch them? | 1) Fetch them (Recommended) (description: "Atlas looks up each account and its recent posts. A TikTok account Atlas doesn't hold costs one paid lookup; {t} are TikTok."); 2) Only vet the creators Atlas already holds |
| R4 | Save the evidence to {brand}'s Atlas insights? | 1) Save (Recommended); 2) Page only |
| R5 | Run a visual check on each creator's videos? Type what to look for, or pick a saved check. (Over 25 creators, the question adds: "A visual check splits this list into {k} runs of 25, each with its own page.") | 1) No visual check (Recommended); 2) Product on screen (description: "{product} from the criteria you pick, visible in frame"); 3) and 4) the two newest active `vetting:visual-*` checks, each labelled with its name and described with its "look for" line. Every check option's description ends "Adds a few minutes to each run of 25." |

**R2 options.** Four at most, two at least:

1. When vetting setup is missing and R2 has anything besides {brand}'s vetting criteria to offer
   (a saved `campaign:*-criteria`, an applicant review, or a list read at R1 that is a campaign's
   applicants, **Applicant reviews**), ask R2 before V1 to V4, and run V1 to V4 only if R2 picks
   {brand}'s vetting criteria.
2. When the list is a campaign's applicants, that campaign's review comes first, marked
   (Recommended), the other reviews follow, and option 1 is left out.
3. When that campaign has no review yet, "Set up an applicant review for {campaign} first
   (Recommended)" takes the first place; picking it runs **Applicant review**, then this run goes
   on with the new review as the criteria source.
4. When nothing else is left to offer, option 1 stays as the second option.
5. When the reviews do not fit, the last option is "An applicant review (pick which next)", listed
   per **Applicant review**, Reading the setup back, step 1.

R3 is asked only after the main thread has checked which handles Atlas holds
(**Main thread: the run**, step 2), and only when some on the list are missing. R3 option 1 is the approval for
`lookup_creators` on exactly those handles, and the agent does not ask again. When the setup
reply asks the Credits question (**Orchestration contract** **2**), Credits is R3: R3 is not asked
again, and its cap is the approval. R4 is the write
confirmation for the evidence findings; the feedback answers carry their own.

R5 picks the visual check (**4. Visual check**). An option picked is a **named** check; words typed
in the tool's free text field are a **free-text** check, unless they match a saved check's name,
which then runs as that named check. When the user's ask already names something to look for
("which of these have an overweight dog"), skip R5 and use that, matched the same way and held to
the same limits as a typed check (**What a visual check may look for**). R5 is never
asked for a creator-ads lane run, which runs no visual check.

**What a visual check may look for.** Things on screen (a product, a pet, a setting, a prop), and a
person's appearance only when the look is one the casting needs, named in the criteria the run uses
(`vetting:criteria`, the campaign's `-criteria` or `-brief`, or an applicant review's criteria) or in the user's own ask (grey hair
for a campaign cast for older adults). Never a protected or sensitive trait: race or ethnicity,
national origin, religion, sex or gender, sexuality, health or disability, pregnancy, body size or
weight, or any other trait the law protects. Age itself is never judged, only a visible feature the
casting names, such as grey hair. When a check asks for one of these, say in one line that vetting
doesn't screen people on it. When it asks for a person's look that neither the criteria nor the ask
names as needed for the casting, say in one line that vetting looks at a person's appearance only
for a look the casting needs. The limit is checked in every run: picking a saved appearance check at
R5 does not count as the ask, so it runs only when that run's criteria or ask name its look. Either
way, the run goes ahead with no visual check, as if R5 were "No visual check": its size, its reads
and its storyline stay as they are. The main thread gives the one-line answer in its next message
(the storyline call, or, on a run with no storyline, the line that tells the user the run started),
adding, when R5 had announced a split, that the split into runs of 25 no longer applies, and the
page's **Next steps** offers an on-screen check (Product on screen, or a saved check that looks at
things on screen) as a follow-up vetting run on the same list. A check about a person's appearance
has its per-creator results shown on the page and never written to Atlas: its findings leave out
`visualCheck`, and the run summary names the check but leaves out its counts. F1's `feedback`
findings and F2's creator notes leave out anything about an appearance check's result too, including
the user's own words about it; the rest of what the user says is saved as usual. Its definition may
still be saved as a named check (F4), since that describes what to look for, not anyone's result.
The main thread decides once, before the first launch, whether a check is about a person's
appearance, and passes it as `appearance` in `visual_check`; a saved check carries it in its body,
so every batch and every later run treats the check the same way.

## Main thread: the run

What the **Creator vetting** section of SKILL.md does around the agent.

1. **Get the list** per **Getting the list**, from the R1 answer (skip R1 when the user already
   attached a file or pasted handles). Show what was found and the list name.
2. **Check what Atlas holds**: `search_creators` with a `terms` filter on the username field,
   per network, at most 100 handles per call (a review Sheet's decided rows count toward the
   handles). For a review Sheet, also read the saved findings per **Reading it back** (**State
   written to Atlas**), then finish the list: the findings settle a duplicate creator's applicant
   id, which blank rows stay off the list, which Sheet decisions are new, and which rows are
   reopened. A review Sheet that leaves the list empty goes from here to
   **Reading the review Sheet**, When the list is empty.
2b. **Vetting setup missing:** when R2 has nothing but {brand}'s vetting criteria to offer, ask V1
   to V4 now (**Setup**). Otherwise (rule 1 of **R2 options**) ask them only once R2 picks
   {brand}'s vetting criteria, before 3c; a campaign or a review picked at R2 needs no vetting
   setup.
3. Ask R2 to R4 in one `AskUserQuestion` call with the **Reading the ask** confirmation (SKILL.md).
   R2 and R3 change what the agent reads, so they go with that confirmation, before the storyline
   draft. On a new page, R4 is answered by the storyline call's Save (**Orchestration contract**,
   **2**); on a rerun to a page already published, it joins this call when there is room. The
   confirmation sets the recipient (`team` by default; `brand` for "are these safe"; `campaign` when
   the list is a launch lineup). Skip R3 when Atlas holds every creator.
3b. **An applicant review named in R2** is read back before the launch, per **Applicant
   reviews**, Before the launch.
3c. **Ask R5 once, in its own call, after the criteria source is settled** (after R2, and after 3b
   for a review), still before the storyline draft, so its options come from the source the run
   uses: a review's saved visual checks (**Applicant review**, **How screening applies a review**), otherwise R5's own options.
3d. **Import a campaign's applicant export** when R2 named an applicant review and the list came
   from a CSV, per **Applicant reviews**, Before the launch.
4. Launch `atlas-creator-vetting` with: tool prefix, `profile_id`, `profile_slug`, brand handles and
   networks, the normalized list, the list name, slug and source, the criteria source, the approved
   fetches, the R4 answer, `visual_check` (from R5 or the ask: `none`, or `{name, kind: "named" |
   "free-text", key, definition, appearance}`, `appearance` true for a check about a person's
   appearance and false otherwise, with `key` and `definition` from the saved record (`key` null for
   Product on screen and for a free-text check), the built-in definition for Product on screen, or,
   for a free-text check, the definition the main thread words once from the user's words before the
   first launch: what to look for, what counts, what does not), `visual_check_refused` (the one-line
   reason for a refused check), `sheet_calls` (**Reading the review Sheet**; else none), `screened_earlier`
   (first batch only; else none), and `recipient`. A list over 100 creators runs in batches of
   100, and a run with a visual check in batches of 25, since frames fill the
   agent's context; say how many and launch them one at a time, every batch with the same
   `visual_check`, and every batch after the first with the `fit_map` the first one returned
   (**How criteria are checked**). A run on an applicant review passes the review's saved map,
   when step 3b finds one, to every batch, the first included.
5. Answer in text: the counts reviewed, up to three points of evidence that apply across the list
   (no creator singled out as better or worse), the decision the team is asked for, and the page
   link. Keep the agent's `creator-cards`
   block; the cards appear only when the user asks to see them (**Creator card**, **Cards in
   chat**). When R2 named a
   campaign, once the team has decided, offer to add the creators they chose to its shortlist per
   SKILL.md **Creator card actions**, "Add @handle on {network} to a campaign shortlist", with one confirmation for the
   batch.
5b. **Brand-wide brand-safety decisions**, for an applicant review: after the last batch's F1 to F4,
   ask B1 and the override questions per **Brand-wide brand-safety decisions**.
6. **Write the review Sheet**, when R2 named an applicant review and R4 was "Save": after the last
   batch's feedback (F1 to F4) and step 5b, per **Applicant review**, **Writing the review Sheet**, with its own
   confirmation. It writes what Atlas now holds for the review's applicants (each applicant's
   status record, **Applicant review**, **Applicant status**), so it covers every batch of the run
   at once and any row an earlier run left.

## The checks

Each check returns evidence, never a judgment of the creator (the visual check has its own
results, **4. Visual check**): a criterion is **Met**, **Not met**, or **No data**, and a brand
safety check lists the posts that hit it, or says how many posts were read and that none did.
Each rests on a permalink with a quoted caption line, a transcript line, or a field and its
value. No data says what would fill it. Never guess from a bio alone what a creator's posts show.

Check the criteria before brand safety for every creator, so the page shows the criteria first. Infer a trait from what the posts show, never from a number or
label the creator states: "mom of three" or "70% women" in a bio is a lead to check against the
posts, not evidence. A niche fandom or subculture the criteria name (a show, a game, a team) is a
theme, not a keyword: count the posts that are about it, whatever words they use, not only the
posts that contain its name.

**What to read per creator.** `search_creators` for the account (followers, bio, country,
verification, contact fields, the fields **Atlas search** lists). `search_posts` filtered
on the author username field, the last 90 days, sorted by posted date desc, limit 50, projecting
`postedAt`, `text`, `url`, `mediaKind`, `instagram.mediaProductType`, the metrics, `media` (container), the network's `account` container, and `analysis.brandSafety`,
`analysis.commentSentimentBreakdown`, `analysis.transcript`, `analysis.overlayText`, and `analysis.narration` too when a visual check runs. Fewer than 5 indexed posts in 90
days: widen to 180 days once.

**The creator's usual views.** The median `viewCount` of the 90-day posts read above that carry
one. It needs at least 5 such posts; with fewer, the usual is "not available: {n} posts with a view
count in 90 days" and the creator's lifts are not measured. A post's **lift** is its views divided
by its author's usual ("3.6× usual views"). Work both out from the posts already read, never from a
new search. A creator whose read was widened to 180 days had too few posts for a usual, so has none.
The read stops at 50 posts, so for a creator who posts more than that in 90 days the usual covers
their newest 50; the page's method notes say so.

### 1. The brand's criteria (Met, Not met, or No data)

Checked against `vetting:criteria`, the chosen campaign's `campaign:{slug}-brief` and
`-criteria` when R2 named one, or the applicant review's resolved criteria when R2 named a review.
Creator discovery uses the same criteria map below, over the same posts, so a creator shows the
same evidence in both flows. Every criterion is the brand's own, in its words: vetting adds none
of its own, gives no criterion a weight or points, and never adds the results up into a score, a
total, or a count of criteria met. Also report, as plain facts: posts that mention the brand, the
estimated fee per **Fee calculator**, **Applying the rates**, the contact route Atlas holds, and
the creator's followers, usual views, engagement rate, and posts in the last 30 days as `stats`.

#### How criteria are checked

**1. The criteria map, built once per run.** Before vetting any creator, split the criteria
record (the one this section names above) into numbered criteria, `c1`, `c2`, …, in the order the
record states them, each quoting the record's own words. Split at line breaks and semicolons, and
within a line wherever "and", "who", "whose", or a comma joins two things that would be checked
apart ("dog owners whose dog is overweight" is two: owns a dog, the dog is overweight). Never add a
criterion the record does not state, and never drop one. A criterion that restates an earlier one,
the same thing to check in other words or as a must ("must own and live with a dog" after "dog
owners"), is listed as a repeat of it (`c4 = c1`) and checked once. Give each criterion one
measure:

| The criterion is about | Measure |
| ---------------------- | ------- |
| Who the creator is or what their life shows (owns a dog, is a parent, cooks at home) | `trait` |
| Who follows them (an age, gender, or audience country) | `audience` |
| A follower range | `followers` |
| What their posts are about (features the dog, teaches recipes) | `topic` |
| An engagement bar | `engagement` |
| How often they post | `cadence` |
| Formats (Reels, TikTok videos, carousels) | `format` |
| A country | `country` |
| A language | `language` |

Two kinds of criterion are listed apart: an **exclusion** ("no dog food ads in 6 months", "never
promoted a competitor") is checked under **2. Brand safety**, **Criteria exclusions**; a criterion
posts cannot show (**not from posts**: willing to do a 60-day challenge, available in March) is
listed on the card as No data, "not from posts", and an applicant review run's form answers speak
to it.

The map is the same for every creator in the run. A run in several batches builds it in the first
batch and returns it in the `fit-map` output line; the main thread passes it unchanged to every
later batch as `fit_map`, which the agent uses as given. A run on an applicant review, interactive
or scheduled, reuses the map of the review's last run for every batch, the first included, until
the criteria change, so applicants screened in different runs are checked alike: the main thread
finds it as **Scheduled screening**, step 1, says, before the launch.

**2. One status per criterion.** Each criterion is **Met** or **Not met** by its measure below, or
**No data** when Atlas holds nothing to check it with, which names what is missing. The card shows
the status with what it rests on ("2 of 31 posts show it, 90 days"), so a person sees how close it
came; a status is never worth points.

**3. Credit by measure.** Counts are over the posts read for the creator (**What to read per
creator**: the last 90 days, newest 50, or 180 days when widened), never a new search. The page and
the finding name the window and the count ("4 of 31 posts, 90 days").

| Measure | Met | Not met (the card gives the count either way) |
| ------- | --- | ------- |
| `trait` | 3 or more posts show it | Fewer (a bio claim alone is a lead, never a match) |
| `topic` | 3 or more matching posts, and at least 20% of the posts read | Fewer |
| `audience` | The named group is the largest in the audience fields the census lists | Not the largest; the card gives its share |
| `followers` | Inside the range | Outside it; the card gives the count |
| `engagement` | At or above the bar | Under it; the card gives the rate |
| `cadence` | At or above the named rate over the last 30 days | Under it; the card gives the count |
| `format` | 50% or more of the posts read are in the named formats | Under 50%; the card gives the share |
| `country` | The country on record is a named one | Another country on record (none on record: No data) |
| `language` | More than half the posts read are in it | Half or fewer; the card gives the share |

**The engagement rate**, for an `engagement` criterion and for the card's stats, is the median of
(likes + comments) ÷ followers over the posts read with a like count (at least 5, else No data). When the criterion names its
own basis ("6% of views"), views replace followers; the finding names the basis either way.

**What counts as a match.** A post counts for a `trait` or `topic` criterion only when its words
(caption, hashtags, transcript, or overlay text) show it on their own, with nothing guessed. It
counts when the words:

- state it about the creator in a sentence of their own ("my dog Milo is 12 pounds over", "our pup's
  breakfast"), even inside a post about something else ("we have two dogs" in a grocery-budget
  video counts for owning a dog), or
- are mostly about it: the post's main subject is the thing the criterion names.

It does not count when:

- the thing is only implied, never said: a photobomb, a background, a tag among many, or a line
  that names it without saying what it is ("…and Milo turned 9" in a monthly recap);
- a name or an emoji stands alone, with no word saying what it is ("Louie", "🐶", "squish 🐶");
- only the bio says it (a lead, never a match).

A word whose everyday meaning is the criterion says it, in a joke or caption alike ("chonky",
"chubby", or "needs to lose a few pounds" about the creator's dog says the dog is overweight); a
word that only might ("big boy", "fluffy") does not. When in doubt, it does not count. A niche fandom or subculture is a
theme, not a keyword (**The checks**). A visual check never adds a match. One post may count for
several criteria, and once per criterion.

**An application answer** (a run that reads applicants' answers, **Applicant review**) counts only
for the criteria its question names in its own words: "How many pounds overweight is your dog?"
speaks to "the dog is overweight", not to "owns a dog". Where the posts don't show that criterion
either way, the card shows the answer quoted, as the applicant's own words, and the status stays
No data from posts; the finding marks it as from the answer (`count: "answer"`).

**3. When the criteria are silent.** Vetting adds no criterion of its own. A brand whose
criteria name no engagement bar, cadence, format, or market gets those as plain `stats` on the
card (followers, engagement rate, posts in the last 30 days), never as a status. "The last 30
days" is posts whose `postedAt` is on or after midnight UTC 30 days before today's UTC date from
the shell clock, so a post on the boundary counts the same in every run.

**4. What each finding records.** Every creator's `criteria` (**State written to Atlas**) holds
each criterion's id, status, count, and the permalinks it rests on. The run summary holds the
criteria map. Compare two runs line by line: the same map, then per creator the same status per
criterion. With the same data the statuses match exactly; a post read differently on a borderline
match moves one count, which the line-by-line view shows.

### 2. Brand safety (every creator, every run)

- **Industry categories**, one line each: adult and explicit content; arms and ammunition;
  crime and harmful acts; death, injury, and military conflict; online piracy; hate speech
  and aggression; obscenity and profanity; drugs, tobacco, vaping, and alcohol; spam and
  harmful content; terrorism; debated sensitive social issues; misinformation. Use
  `analysis.brandSafety`, saving each category by its key there (`obscenity_profanity Medium on
  1 post`), never your own word: list each post Atlas rates anything but low risk, with the
  category, the rating, and the link. Add your read of captions and transcripts; cite the post.
  Fewer than 3 analyzed posts: the category screen is No data.
- **Red lines.** Every brand red line (an applicant review run adds its own review's red lines
  from the launch). Each post that hits one is listed under that red line, with the post's link,
  date, and what it shows; `escalate` also names the primary contact (`user:primary-contact`), who
  is told. One `search_posts` over the 90 days with `queryText` set to each `block` or `escalate`
  red line's body, limit 5, filtered to the creator. Each red line is its own check, and the page
  names the rule. A red line's `action` sets who hears about it, never a call on the creator.
- **Scope.** `vetting:safety-scope` and the saved `brand_safety` brand instruction, when
  present, each line its own check.
- **Competitors.** Every `competitor` handle and its `spellingVariants` in captions and
  mentions. Each paid partnership with a competitor in the last 90 days is listed with its post,
  and named as one of the brand's rules when `vetting:hard-rejects` (or, in an applicant review
  run, the review's `reject:` line) lists it. A mention with no paid label is a note.
- **Disclosure habits.** Posts tagging a brand with
  `#ad`, `#sponsored`, or "paid partnership", against paid-looking posts without one. Each paid
  post without a disclosure is listed with its link, and named as one of the brand's rules when
  `vetting:hard-rejects` (or the review's `reject:` line) lists it.
- **Audience signals.** The negative comment share across analyzed posts, as a figure. Sudden
  follower jumps the census shows, with their dates and sizes, as facts; never a guess that
  engagement was bought.
- **Criteria exclusions.** Each exclusion in the criteria map (**How criteria are checked**) is
  its own check over the posts read: each post that shows what it rules out (a paid post for the
  category it names, a partnership it names) is listed with its link. None found says how much
  was checked ("none in 90 of the 180 days asked").
- **Earlier reviews.** `search_insights` for `brand_safety` role findings on the creator's
  posts, and their earlier content reviews (`content-review-{profile}` prefix,
  `detail.creator`). Cite them; never contradict one silently.

### 3. What the team already said

- `creator:{network}-{handle}` for the creator (see **Creator calibrations**), and the
  `partner` record when the creator is a saved partner.
- Every `vetting:lesson-*` record.
- The creator's newest earlier vetting (`creator-vetting-{profile}` prefix, newest record per
  `entityId`), with the team's decision when a `feedback` finding holds one, and the creator's
  newest state in any discovery campaign (`creator-discovery-{profile}` prefix). An applicant
  review run reads only its own review's (**Team calls on a review**), plus a brand-safety record's
  source review's Team calls for its state.

### 4. Visual check (when the run has one)

A look at each creator's videos for one thing the brief cares about that captions and transcripts
don't show reliably: a product on screen, an overweight dog, grey hair. The run has one check. It
runs on every creator the run vets, and not on a saved competitor's own handle or a creator Atlas
holds too little for (fewer than 5 posts in 180 days); those show "Not checked" on the page. A creator it runs on is **screened** once at least one video, or a cover
when no frame extractor is installed, was read; every screened creator gets a result, a confidence
word, and an evidence frame. These reads are approximate, and the page says so.

**Named and free-text checks.**

- A **named** check has a written definition, so two runs judge it the same way: what to look for,
  what counts as seen, and what does not. **Product on screen** is built in: {product} visible in
  frame, as packaging, its logo, or in use, where {product} is the product the criteria name, or,
  when they name none, any product carrying the brand's name or logo. A competitor's product, or the
  product only named in on-screen text, does not count. Every other named check is a saved
  `vetting:visual-{slug}` record (**Visual check records**).
- A **free-text** check is what the user typed at R5, with no saved definition. The main thread
  words one from the words before the first launch (what to look for, what counts, what does not)
  and passes it to every batch, so every creator is judged the same way. It is the fallback: its
  confidence is never above Medium, and the page marks it "Free-text check: less reliable". F4
  offers to save it as a named check.

**Which pass.** The check runs in the pass that builds the page (`build` or `state`, or a run with
no storyline), never in a storyline `draft`: it adds no criterion status, so no storyline bullet
rests on it.

**Which videos.** Up to three video posts per creator, from the posts already read (**What to read
per creator**): a `mediaKind` of video, or an Instagram Reel. Order the videos by how likely each is to
show the subject: a caption, transcript, overlay text, or `analysis.narration` that mentions it
first (narration only picks videos here; it never decides the result), then the most viewed, then
the newest. A creator with no video posts is **Can't check (no videos in the posts read)**.

**Frames.** Follow **Content review**, **Media: what the agent can and cannot see**, for getting
each video, the frame extractor (ffmpeg, then AVFoundation, then OpenCV; never install one), and
resizing, with these changes:

- **Sampling.** Per video, start at 0.5 seconds and take one frame every 3 seconds, at most 10
  frames (a longer clip widens the step to duration ÷ 10).
- **Contact sheets.** Tile each video's frames into one sheet of at most 10, with the post
  number and timestamps, as **Post analysis**, **Video: frames, shots, and audio**, does, and
  view every sheet. With no tiling tool, view the frames one by one.
- **Confirming.** Where the sheet shows a possible match, take full-size frames at ±1 second and
  view them. A Seen rests only on a full-size frame the agent viewed.
- **No extractor.** Read the three cover images only (`frame.at` is `"cover"`). The result's
  confidence is Low at most, it says "covers only", and the run's summary names the tool that would
  fix it.
- A video that won't download is skipped and named; the next ranked video takes its place.

Keep every file in the run's working folder, in a subfolder per creator, so batches never share
files.

**The result.** One per creator: **Seen**, **Not seen**, or **Can't check**, with a confidence
word, an evidence frame, and what was read ("3 videos, 28 frames").

| Result | High | Medium | Low |
| ------ | ---- | ------ | --- |
| Seen | Clearly in frame, matching the definition, in 2 or more of the videos | Clearly in one video only, or in 2 or more but small, partly covered, or at a distance | Possibly: blurred, mostly covered, or matches only part of the definition |
| Not seen | Three videos read, frames across each whole clip, no match, and the frames where the subject would most likely be viewed full size | Fewer than three videos, a clip longer than 30 seconds sampled at a widened step, or a miss read from contact sheets alone | Covers only, or every frame dark or blurred |

A free-text check takes one step down from High to Medium. **Can't check** names its reason (no
videos, no video would download) and carries no confidence word or frame: the creator was not
screened, and the page and the run summary count them apart from the screened creators.

**The evidence frame.** For Seen, the clearest full-size frame that shows it. For Not seen, the
frame that shows the most of the scene the subject would be in (for a dog, the room or walk where
pets appear), so the reader can judge the miss. Each carries the post's permalink and the timestamp
("Reel of 14 Oct, 0:07"). The page shows no stills: the creator's card names the post and the
timestamp in its `details`, linked to the post. Atlas keeps only the link and the time, never the
image.

**It is evidence, like the rest.** The visual check changes no criterion status. It shows on each
card's `details` and as one tally line in the page's `evidence`, and a Seen or Not seen at Low
confidence is listed in Decisions for a person to confirm. When no frame extractor ran, Decisions
carries one line instead ("No video frames were read, only covers; install ffmpeg to read them")
rather than one entry per creator. When the brief makes the subject a must, the card says the
check's result beside that criterion; the team decides.

## The findings behind the checks

The reader needs to see why the checks matter for this product before the list. So the run works
out what people are doing well with the brand's product, where they get stuck, and what that
means for picking creators, then ties every check to one of those findings. All of it comes from
the posts and comments already read for the list; it adds no search.

**The product posts.** The posts read for the list that mention the brand or the product the
criteria name, in the caption, hashtags, transcript, or overlay text. A topic evidence post counts
only when it does: a post about the campaign's broader subject ("home cooking" for a cookware
brand) is not about the product. The
comparisons of views use only the product posts whose author has a usual (**What to read per
creator**) and that have 5,000 or more views, so one small account's swing doesn't lead. The page
states that floor and how many posts passed it. With fewer than 5 posts that pass, What's working
and the reach part of item 3 say so in one line ("No pattern this run: 3 posts about {product} is
too few to compare"), and the checks they would feed are tagged "Brief". Where people get stuck and
the supply part of item 3 use every product post and need no floor; with no product posts at all,
all three say so and every check is tagged "Brief".

1. **What's working.** Sort each product post by what it does, one label per post, read from the
   caption, transcript, and overlay text: built something real with the product, a tutorial or
   tips, a prototype to sell or test an idea, a head-to-head comparison, career or workflow
   advice, feature news or an event recap. The labels come from the posts, so a run may name
   others. For each label: the median lift, "{n} of {m} measured", and up to three example posts,
   named and linked. A label with fewer than 2 measured posts is listed but not charted. Add any
   comment pattern that recurs across the measured posts with the posts it comes from, for example
   most comments asking for the link to try what was built.
2. **Where people get stuck.** The comment sentiment counts across the product posts that carry
   `analysis.commentSentimentBreakdown` ("28 positive, 7 neutral, 6 mixed and 2 negative across 43
   posts"). Then up to four challenges, numbered Challenge 1 to 4, each read from the mixed and
   negative threads and from creators' own captions and transcripts: what goes wrong, quoted and
   linked to the post it comes from. Count the other brands each product post names (the brand
   itself left out) and mark the saved `competitor` handles apart from the other tools named. No
   analyzed comments: the counts line says "Atlas holds no comment analysis for these posts" and
   the challenges come from the posts alone.
3. **What this means for picking.** Two numbers. **Reach:** how concentrated the views of the
   product posts are: the total, the top post's share of it, how many are paid partner posts (paid as
   **Disclosure habits** reads it), and the average of the rest without
   the top post ("One TikTok has 8.3M of the 10.8M views; the other 54 average 46K"). **Supply:**
   when the criteria name a market, how many product posts and authors have that market on record
   against the total ("4 of 55 posts come from US accounts"). When the list came up short of the
   number asked or the campaign's target, this finding says why with these numbers; the page
   never pads the list.

**The criteria tied to the findings ("What we look for").** One line per saved criterion, in the
brand's own words ("Builds with {product} on camera"). Each names the finding it comes from as a
tag: "Doing well", "Challenge {n}", "Reach", "{market} supply", or "Brief" when the saved criteria
alone set it, and gives that finding's number in one line. Per creator, each criterion is Met, Not
met, or No data (**How criteria are checked**). There is no bar to clear and no total.

**The saved criteria set what is checked.** The criteria and their statuses come from the saved
criteria only, exactly as **The checks** says. The findings explain the criteria; they never
change a status. When a finding suggests a criterion the brand has
not saved (a lift bar on product posts, fluency in a tool people compare the product with, a
market the supply numbers point to), it is a **proposed change to the criteria**: it goes in the
page's Decisions as a question with the finding behind it, and in the result's "Needs the main
thread" under the criteria record the run used (`vetting:criteria`, or the campaign's
`campaign:{slug}-criteria`), with that record's current wording. It is never applied in the run,
and the agent never writes it.

## Evidence, no verdicts

The plugin directory refuses a plugin that scores, ranks, or flags a named person for a decision
about them. So vetting gives no creator a score, a rank, a tier, or a call (no approve, reject, or anything
between), and flags no one. For every creator it shows:

1. **What the team already decided.** A `creator:*` record that applies to this brand (**Creator
   calibrations**) is shown as the team's own words with its date ("Team, Mar 4: not for us, deleted
   our post"), and anything new since it was saved is named. A brand-safety record shows by its
   state, per **Brand-wide brand-safety decisions**. Vetting never turns it into a call of its own.
2. **The brand's rules it touches.** A saved `competitor` handle, a red line one of its posts hits,
   a `vetting:hard-rejects` rule, or, in an applicant review run, a check the review's `reject:`
   line lists, a form `stop:` or `required:` rule, or an application answer about a criterion
   worded as a must: each is listed as a fact, naming the rule and quoting the post or answer.
3. **The criteria.** Each one Met, Not met, or No data, with what it rests on.
4. **What is missing.** A handle that could not be resolved, or fewer than 5 posts in 180 days,
   says so and what would fill it. Missing data is never held against a creator.

The cards sit in the order the team chose (`vetting:order`, or the order the list came in), never
by how many criteria a creator meets. What each form rule shows, exactly, is set out once in
**Applicant review**, **Applying the form rules**, step 3. A `vetting:lesson-*` record can change
how a criterion is read; mark every status a lesson changed ("Met under saved lesson: …"). A lesson
never relaxes a red line, a competitor, or a saved team decision on another creator.

The decision is the team's, asked in F1 (**The feedback loop**) and on the page's Decisions. Vetting
never proposes one: no "Recommended" on any per-creator option, and no option preselected.

**When the criteria change.** When a `vetting:criteria` record (or the campaign's `-criteria`) was
superseded since an earlier vetting run, list the creators of that run whose evidence would read
differently under the new criteria (a criterion added, removed, or reworded). They go in **Next
steps** as "Re-check under the new criteria", each with what changed. Re-vet them only when the
user adds them to a list; never change a decision the team recorded.

## The feedback loop

Asked straight after the run, while the page is in view. The agent asks when
`AskUserQuestion` is available to it; otherwise it returns the feedback packet and the main
thread asks, before anything else happens in the conversation.

| # | Question | Options |
| - | -------- | ------- |
| F1 | What's your decision on these {n} creators? Type it by card number; your answers are saved to Atlas. | 1) Type my decisions (for example "approve 4, 7; reject 9: too much alcohol; maybe 12"); 2) Decide later (nothing is saved as the team's decision) |
| F2 | Save these notes about creators for future vetting and discovery? (multiSelect; up to four per call, repeated until every note is covered) | One option per note, labelled "@handle: {stance}", the description giving the full note as it will be saved. |
| F3 | Save this for every future vetting: *"{lesson}"*? (only when a change generalizes) | 1) Save as a vetting lesson (Recommended); 2) Just these creators |
| F4 | Save "{check}" as a named visual check for future runs? (only after a free-text check) | 1) Save it as worded (Recommended) (description: the definition as it will be saved); 2) Not now |

Rules:

- **F1 is its own write confirmation** for the team's decisions, because its question text says
  so. Write one `feedback` finding per creator the user decided on, and none for the rest. Resolve
  the numbers against this run's page. F1 offers no option that accepts anything for the team.
- **Sheet calls.** When the list came from a review Sheet, F1 also offers its new Sheet calls, per
  **Reading the review Sheet**, F1 with Sheet calls.
- **An applicant review run** saves F1's calls as the review's Team calls, and its main thread
  asks B1 and the override questions after F4 (**Brand-wide brand-safety decisions**).
- **Creator notes.** Every reason the user gave about a creator ("never again, they deleted our post", "great, but only for Reels"), becomes a
  note. Word it yourself: the stance and the reason in one sentence, with the date. Show it in
  F2 before it is saved. Never save a note the user has not seen. An applicant review run limits
  F2 per **Team calls on a review**.
- **Lessons.** When a decision's reason says "always", "never", or "any creator", or the same
  reason is given for two or more creators in one run, word one lesson that generalizes it ("Mild
  profanity in comedy content is fine; report it only in family content") and ask F3.
  If the correction targets a red line, a competitor, or a hard reject, write no lesson: say
  the rule itself would have to change, and list it under "Needs the main thread".
- Skip F2 and F3 when F1 gives no reasons (or the Sheet-only F1's "Save them" with no Note on any
  row), or is "Decide later".
- **F4** is asked once after a free-text check, by the main thread after the last batch (never by
  the agent), whatever F1 was, and is its own write confirmation. The definition saved is the one
  the run used, worded per **Visual check records**, with any correction the user typed. When a
  saved check has the same name, the main thread offers a supersede instead, with its own
  Destructive tools confirmation. Its gate id is `approve-visual-check`; the main thread sends its
  `feedback` checkpoint (SKILL.md, **Running agents**).
- **Changes to saved records belong to the main thread.** A note for a creator who already has
  a `creator:*` record, a lesson that contradicts a saved `vetting:lesson-*`, and any change to
  a red line, competitor, or setup answer go through `supersede_calibration` or
  `retract_calibration`, each with its own Destructive tools confirmation. The agent never
  calls either; it lists each under "Needs the main thread" (`key | current wording | proposed
  wording or "retract" | why`).

**In the main thread.** When the agent reports "asked", relay what the user decided and what was
saved. When it returns a feedback packet, run F1 to F3 yourself, before anything else in the
conversation. Either way, after the last batch of a free-text check, ask F4 with the definition you
worded before the first launch, and offer each "Needs the main thread" change, the proposed changes
to the criteria among them, through its own Destructive tools confirmation (`supersede_calibration`
or `retract_calibration`), one per call. A proposal the user declines stays unsaved.

**Copy decisions.** The team's decisions for this list as text the user can copy: one **call
line** (**Reading the review Sheet**) per creator, without notes, grouped by the team's decision.
Each creator's decision is the team's (**Reading it back**); a Sheet decision is used only where
Atlas holds none. It leaves out creators left to decide in the Sheet, Sheet calls on creators Atlas doesn't
hold yet, and a reopened creator (**Reading the review Sheet**) until F1 saves a new call for
them. With no team decision in Atlas and no Sheet decision for any creator, it says so and lists
nothing. The main thread gives it in
chat after the last batch's F1, covering the whole list and, for a review Sheet, every row with
a call (in the Sheet or in Atlas), with "(Sheet only)" after a Sheet call Atlas
holds no call for and **Rows to fix** under it. The page carries none of it.

**Feedback outside a run.** Feedback about a creator outside a run ("never use @handle again",
"@handle was great to work with") is saved the same way: word the note, confirm it with
`AskUserQuestion` ("Save this about @handle for future vetting and discovery?"), then write the
`creator:*` record, or offer the supersede when one exists.

### Creator calibrations

One record per creator per network, organization-wide, read by vetting and creator discovery.

- kind `guideline`, key `creator:{ig|tt}-{handle}`: the handle lowercase with every
  character outside `a-z0-9` turned into `-`, the whole slug (`ig-` or `tt-` and the handle) 45
  characters at most before any `-2` suffix, so a suffix up to `-99` still fits in 48. The exact
  handle is always in `statement` and `body`, because two handles can share a slug; on a
  `key-exists` whose body names a different handle, add `-2`.
- `statement`: "@{handle} ({network}): {stance}. {reason}", under 280 characters.
- `detail`: `{concern: "requirement" | "preference", appliesTo: ["creator-vetting",
  "creator-discovery"], body: "stance: approve | reject | maybe | note; handle: @{handle};
  network: {network}; reason: <the user's words>; runKey: <originating runKey>; saved:
  <YYYY-MM-DD>"}`. The stance is the team's own decision, never vetting's: `requirement` for
  approve and reject, `preference` for maybe and note.
- `provenance: "interview"`.

A record whose body names a brand profile (an applicant review's brand-safety reject, **Brand-wide
brand-safety rejects**) applies only to that brand; any other applies across the organization.

Creator discovery reads these: a creator the team saved with stance `reject` that applies to the
campaign's brand is not surfaced again, as the team decided, and any other stance is shown on the
creator's card under "Notes" as the team's words.

### Visual check records

One record per named visual check, organization-wide, read only by creator vetting.

- kind `guideline`, key `vetting:visual-{slug}`, the slug from the check's name (lowercase,
  hyphenated, 40 characters at most).
- `statement`: "Visual check: {name}. Look for {what}", under 280 characters.
- `detail`: `{concern: "preference", appliesTo: ["creator-vetting"], body: "name: {name}; look for:
  <what>; counts as seen: <what counts>; not seen when: <what does not count>; appearance: <true |
  false>; runKey: <originating runKey>; saved: <YYYY-MM-DD>"}`.
- `provenance: "interview"`.

Saved through F4, or outside a run when the user asks ("add a grey hair check for our older-adults
casting"), held to **What a visual check may look for**: a check those limits rule out is not saved,
and an appearance check is saved only when the criteria or the ask name its look as a casting need.
Word the definition, confirm it with `AskUserQuestion` ("Save this visual check for {brand}'s
vetting?" with the definition in the description), then write the record. Changing or removing one
is a supersede or retraction with its own Destructive tools confirmation.

Lessons: kind `guideline`, key `vetting:lesson-{slug}`, `concern: "preference"` when it
relaxes a check and `"requirement"` when it tightens one, `appliesTo: ["creator-vetting"]`,
`body` = the lesson plus the originating `runKey` and one evidence line.

## State written to Atlas

`append_insights`, `runKey` `creator-vetting-{profile}-{YYYY-MM-DD}-{list-slug}`, role
`account_review`, `schema` = network, `entityKind` = `account`, `entityId` = the network's own
account id from the search hit (never a handle or uuid). Written only on R4 "Save", except the
F1 feedback findings, which F1 confirms (in an applicant review run, the review's Team calls).
Instagram and TikTok only.

| Finding | Kind | `priority` | `findingType` |
| ------- | ---- | ---------- | ------------- |
| The evidence on one creator (every creator vetted) | `action_item` | `low` | `evidence` |
| The team's decision (F1) | `went_well` for approve, `needs_improvement` for reject, `action_item` `medium` for maybe | as the kind needs | `feedback` |
| Run summary | `action_item` | `low` | `summary` |
| B1's marker, `runKey` `applicant-brandwide-{slug}` | `action_item` | `low` | `brand-wide-kept` |

The run summary is anchored to the brand's own account on the first linked network, or, when the
profile has no linked channel, to the account of the first creator on the list Atlas holds, so it
is saved either way (with neither, the applicant statuses and the page are the record). It
carries the list name and source, the count vetted, the handles that could not be resolved or
were not vetted, the visual check run (name, kind, and the count per result and
confidence, with no counts for a check on a person's appearance, **What a visual check may look
for**) when there was one, and the page link, so a run with unresolvable handles is
still on record. It also carries `detail.findings` (**The findings behind the checks**):
`{viewFloor, measured, working: [{label, medianLift, measured, total, examples[]}], sentiment:
{positive, neutral, mixed, negative, posts}, challenges: [{n, title, evidence[]}], brandsNamed:
[{brand, posts, competitor}], reach: {totalViews, topPostShare, paidPosts, restAverage}, supply:
{market, posts, authors, total}, checks: [{criterion, label, finding}], proposedCriteria[]}`,
`detail.brandSafety` in a review run (**Brand-wide brand-safety decisions**), and
`detail.criteriaMap` (**How criteria are checked**): `{source, criteria: [{id, text, measure}],
apart: [{id, text, why: "exclusion" | "not-from-posts"}]}`, where `source` is the criteria
record's key.

In an applicant review run, the same `append_insights` call that holds an applicant's evidence
finding also holds its `applicant_screening` record (**Applicant review**, **Applicant status**),
so the applicant's status moves on to screened and the review Sheet can show it.

`detail` carries `findingType`, `vettedAt` (full UTC timestamp from the shell clock, the same on
every finding of one run), `handle`, `network`, `name` (from the list, when given), `criteria`
(**How criteria are checked**: `[{id, status: "met" | "not-met" | "no-data", count, reason,
evidence[]}]`), `safety` (`{check: [posts]}`; `categories`: `25 analyzed posts, none above low
risk`), `redLineHits[]` and `ruleHits[]` (each `{rule, postUrl, postedAt, what}`),
`calibrationsApplied[]` (the team's saved decisions and notes shown), `lessonsApplied[]`,
`evidence[]`, `estFee` when the calculator
gives one, `visualCheck` when the run had a visual check and it ran on the creator (left out for a
"Not checked" creator and for a check on a person's appearance) (`{name, kind: "named" |
"free-text", key, result: "seen" | "not-seen" | "cant-check", confidence: "high" | "medium" | "low"
| null, frame: {postUrl, at}, videosRead, framesViewed, coversOnly, reason}`, `frame` and
`confidence` null for Can't check), `usualViews` (or the reason it is not available), `listName`, `listSource` (`csv`, `pasted`,
`aspire-app`, `review-sheet`, `cas-lane`, or `schedule`), `campaign` when R2 named one, `applicantReview`
when the criteria source is an applicant review (**Applicant reviews**), and with it
`aspireApplicantId`, `formRules[]`, `responsesUsed[]`, and `priorityKeys` (**Applicant review**,
**Applying the form rules**), `brandSafetyReject` (**Brand-wide brand-safety decisions**), `scheduleRun` (scheduled runs: their
`{run}`),
`reviewPage`, and `recipient` (**Recipient lens**). Nothing in it scores or calls the creator. A
`feedback` finding adds `userVerdict` (the team's decision: `approve`, `reject`, or `maybe`; the
key keeps its name so older records still read) and the user's words verbatim; one for a creator whose list
came from a review Sheet also adds the row's `applicantId`. One saved from an offered Sheet
decision also adds `sheetValue`, the Sheet's decision at that moment. Its words are the row's Note
when the decision saved is that Sheet decision as it stands (`userVerdict` equals `sheetValue`),
and the user's own when they typed it in F1. Supply an
`idempotencyKey` per finding, `vet-{list-slug}-{entityId}-{findingType}-{vettedAt}`, so a retry
in one run is written once and a later run on the same list (a review Sheet is read again every
run) is still written. Whoever writes the F1 findings uses the run's `vettedAt`: the agent's
own, or the one its feedback packet carries.

**Reading it back.** `search_insights` with a `prefix` filter on
`detail.account_review.runKey` = `creator-vetting-{profile}`, newest first, paged; the newest
record per `entityId` wins, and a `feedback` finding outranks an `evidence` finding from the same
run. The newest `feedback` finding per `entityId` is the team's decision on that creator; in an
applicant review run, the review's Team call is instead. For a review Sheet row vetted on two channels,
the team's decision is under the row's account id (**Reading the review Sheet**); the other
channel's id holds only its evidence. A finding an older run wrote with `findingType`
`recommendation` is read as evidence only: its `recommendation`, `rule`, `fitScore`,
`fitBreakdown`, `checks`, and `agentVerdict` are never shown, sorted by, or carried forward.

## The page

When the launch block's `question` is **I1** ("What does Atlas show about each creator against the
launch criteria?"), the page must match the evidence of its approved example
(`skills/page-standard/examples.md`, I1). One page per list, published to a new path per run; a
re-run of the same list republishes to the same path. The file name is "<Brand> Creator Vetting:
{list name}". {product} is the product the criteria name, or the brand when they name none.

The page uses the **Shortlist** template. Return its page data and fill it per
`skills/page-standard/templates.md`; write no HTML. The template sets the order, the blocks, the
mark and the footer (**Artifact standard**). It shows no tally, score, or call on any creator
(**Evidence, no verdicts**). What goes in each field:

- **`scope`**: `reader` from `recipient`, the list name and source, the criteria used (brand or
  campaign) with the launch, its audiences, and its goal when the criteria name them, and the
  creators and posts read per platform. Handles on other networks and the brand's own handles
  are not vetted; name them with the reason in `evidence`.
- **`answer`**, written last: how many were reviewed, against which criteria, and when the team's
  decision is due ("49 creators reviewed against your 4 criteria; your decision is due Nov 4").
  When the list is shorter than the number asked for, it says so ("11 of the 20 asked for"); the
  page never pads it. **`takeaway`**: the strongest finding behind the criteria, about the
  content and the pool, never about one creator's worth.
- **`figures`**: creators reviewed and posts read, and, when the team has already decided on some,
  how many decisions are recorded. Never a count of creators the agent picked or left out. When
  Atlas holds too little for some creators, `sections.kpis` gets a "Not enough data" tile with its
  count and the reason.
- **`insights`**, from **The findings behind the checks**:
  1. **What people are doing well with {product}**: the claim, and its chart, the median lift by
     what the post does, one bar per label ("{label} · {n} of {m}"). The "So:" line says which
     check it feeds.
  2. **Where people are having challenges**: the comment sentiment counts and each challenge,
     numbered, with its quoted, linked post as evidence. The other brands named in the product
     posts, saved competitors marked apart, are one `evidence` line with their counts.
  3. **What this means for picking creators**: the reach finding and the supply finding. When the
     list is short of what was asked, this insight is the explanation, with the numbers.
- **`actions`**, in order, each with its week as `due`: record the team's decision on the list
  (`job` `creator-vetting`), the questions the evidence leaves open, each put to the creator it
  concerns (a criterion with No data, a red line hit to ask about), and, when the list came up
  short, where a second search should look (`job` `creator-discovery`).
  When `visual_check_refused` is set, an on-screen check as a follow-up vetting run on the same
  list, with the reason. When the criteria name a launch date, `sections.kpis` gets one tile for
  the weeks left to it, and `evidence` has the launch clock: one line with each dated milestone
  from offers out to the first read of results. No stage gets a date the actions did not set.
- **`sections.kpis`**, when the criteria name audiences: one tile per audience with the creators
  reviewed in it, against how many that audience needs when the criteria set it.
- **`decisions`**: which creators to contact, with the date outreach should start; any brand rule
  the team must settle (for example, whether a post hits a red line); each proposed change to the
  criteria with the finding behind it; and, after a visual check, the creators whose read is Low
  confidence, to confirm by eye. The Copy decisions text (**The feedback
  loop**) is given in chat, never on the page.
- **`order`**: the key `vetting:order` holds, in words ("Follower count, high to low"), or "The
  order the list came in". Never a score.
- **`sections.creators`**, one card per creator (**Creator card**, **Data: what fills each
  section**), in that order and numbered from 1 across the whole page in the order shown, because
  those numbers are what the user replies with. A run vets at most 100 creators and the page holds
  100 cards, so every creator vetted is a card:
  - `group` is "#{number}", then the audience when the criteria name audiences.
  - `summary`: one sentence of what the evidence shows, in facts ("Builds with her twins in 22 of
    her last 30 posts; 2 paid posts for a competitor"). No call, no "strong", "good", or "weak".
  - `criteria`: one per saved criterion, `label` in the brand's words, `status` `met`, `not-met`,
    or `no-data`, `value` what it rests on ("4 of 31 posts, 90 days", "no audience data in Atlas"),
    `source` "Atlas". A creator Atlas holds too little for shows every criterion as `no-data` with
    the reason.
  - `redLines`: each brand red line, competitor deal, or `vetting:hard-rejects` rule one of the
    creator's own posts hits, with the post's link and what it shows, dated.
  - `decision`: only the team's recorded decision (**Reading it back**), "Reopened" for a reopened
    review Sheet row (**Reading the review Sheet**). Never filled from anything vetting worked out.
  - `stats` holds followers, the usual (median) views, engagement rate, and posts in the last 30
    days. In a creator-ads lane it also holds the four ad figures.
  - `details` holds, in this order: the brand safety categories with a post above low risk, each
    with its count and the newest post's link; the visual check's result, confidence word, and post
    and timestamp, when one ran; the team's saved notes and lessons applied; an earlier vetting or
    discovery state; the contact route; and "Est. fee {open} to {max}, target {target}" with where
    the rates came from, when the calculator gives a fee (**Fee calculator**, **How a fee is
    calculated**). Never a projected return.
  - `image` and `thumbs`: the profile picture and three proof posts, embedded per **Creator
    card**, **Images**, page profile, thumbnails as `thumb@80x80`, for every creator alike. On a
    large list cut thumbnails per card before quality. Visual check stills are not repeated on the
    page.
- **`sections.posts`**: the example posts the insights name, linked, with their thumbnails.
- **`evidence`** holds at most ten lines of up to 200 characters, so each kind of evidence is one
  line that counts and names up to five handles across the line (fewer when long handles would
  pass 200), then "+N more" (the full list goes in the run summary), never one line per creator:
  - the safety summary: each category with a post above low risk and its post count, with no
    handles ("Alcohol 3 posts, Profanity 4 posts"); each card holds its own posts;
  - the handles not vetted, with their count and reasons in one line (a handle that could not be
    resolved is a card whose criteria all show No data, with the reason);
  - the other brands named in the product posts (see the second insight);
  - the launch clock, one line with each dated milestone (see `actions`);
  - after a visual check, one tally line (Seen, Not seen, and Can't check counts, each Can't check
    with its reason), and one line saying the reads are approximate: "the agent looked at frames
    from up to three videos per creator. Confirm by eye before you rely on one", with the
    definition used and, for a free-text check, that it is less reliable and why.
- **`method`**: no `weights`, and at most six `notes` of up to 600 characters each:
  1. what we look for in a {product} creator: each criterion with the finding it comes from, and
     any tagged "Brief" and why;
  2. the criteria map and how each measure is read ("Met at 3 or more posts that show it; the card
     gives the count either way");
  3. the red lines, competitors, and `vetting:hard-rejects` rules checked, and that none of them
     decides anything: the team does;
  4. every saved lesson that changed how a criterion was read, by count and handle;
  5. how a lift is worked out (the post's views divided by the creator's 90-day median, at most 50
     newest posts), the view floor, and that a creator who posts more than 50 times in 90 days
     has a usual from their newest 50;
  6. after a visual check, how the videos were picked, the frames per video, the frame extractor
     that ran, and the confidence rule.
- **`gaps`**: at most three lines, the three that would fill the most No data criteria, each
  "{gap}: {what connecting or reading it would add}". Pick from creators Atlas could not read,
  networks not covered, data a criterion needs (for example, audience demographics), how small
  each finding's groups are ("lifts rest on 2 to 9 posts each"), and, after a visual check, the
  creators it couldn't check or "covers only" when no frame extractor was installed. The rest go
  in the run summary for the main thread.
- **`drafts`**: first messages to the creators the team decides to contact, offers at the fee
  calculator's open rate, and the questions the evidence leaves open, each to its creator.
- **`footer`**: the fee rate label once in `notes`, and that images are a snapshot.
- **`theme`**: `theme:brand` per **Theme**, **Applying the theme**.

## Creator-ads lanes (CAS campaigns)

Inside a CAS campaign (**CAS campaign**), the main thread launches vetting on one lane's
discovery pool, with the lane as the criteria source. This is step 12's two paid screens:
persona fit, and paid track record. Everything above applies, with these changes.

**Criteria source.** `campaign:{slug}-lane-{lane}` plus `campaign:{slug}-criteria`. The list
is the lane's undecided candidates from discovery (`creator-discovery-{profile}-{slug}-{date}` records,
`detail.lane`), less any with `detail.excluded`; the list name is "{campaign}: {lane}" and its slug `{slug}-{lane}`. R1 and R2
are answered by the launch. R3 is skipped: the campaign's saved cadence approves lookups for its
lanes (SKILL.md, **Guardrails**). R4 is answered by the CAS Run picker. R5 is skipped, and no
visual check runs.

**The match score is not shown.** Atlas's casting tools (`get_cas_results`, `get_cas_selection`)
may return a match score for a creator. Vetting never shows it, sorts by it, compares it with a
line, or writes it into a finding: a creator-ads lane shows evidence like any other run. The lane's
two paid screens are criteria:

- **Persona fit.** The casting keywords and target cities are `casting` in the lane record, else
  derived from the persona and casting filter and named as derived. Each keyword is a `topic`
  criterion over the last 90 days' captions only, citing the post for every match; each city a
  `country`-style criterion on the city on record.
- **Paid track record**, read by category as facts: the partners in
  `instagram.pastBrandPartnershipPartners` and partnership marked posts, each with its category
  (in the brand's category, near it, or outside it). The category comes from `brand:summary` and
  `brand:business-context`, as in the creator brief's **Fit rubric**. "Near" means a category the
  same buyer shops in. The campaign page shows this read for every creator vetting screened.
- **Talks to camera** is the discovery finding's `detail.adFigures.talksToCamera`, shown as a
  stat; none, or under the minimum, is No data and named.
- The expected cost (**Rates and terms**, **Expected cost**, before step 3 the calculator's target
  plus the uplift, unless a roster finding holds an offer, counter or agreed fee) is a detail for
  the agency only, never a criterion.
- An input with no data is named as No data. On TikTok that is hook rate, engaged accounts, past
  paid partners and badges; say so on the card ("TikTok doesn't report hook rate").
- With `competitors` `"exclude"` or `"flag"`, a creator whose bio, paid partners or a partnership
  marked post names a saved competitor shows "Works with {competitor}" with the post, as a fact; a
  saved competitor's own handle is shown as such. Neither removes the creator from the list: the
  agency decides.
- Partnership readiness is shown as a fact, never a criterion.
- The discovery finding's `detail.recommendationTypes` (Meta's own labels for a creator) is not
  shown.
- Write the result in `detail.lane`: `{factors, paidPartners, pastDeals, conflict, readAt}`,
  `paidPartners` being the partners by category (`{partners: [{name, category}]}`, `category` in,
  near or outside), which the campaign page takes as it is. No score field is written.
- Brand safety runs as above.

**The agency decides the slate.** Vetting makes no call on any creator and picks no options:
every creator in the lane is a card with the same evidence, in the order the agency chose (name,
follower count, or date added; the order discovery added them when none was chosen). The agency's
decisions go to Gate 2 (**CAS campaign**, **Gate 2**), and the two options per concept the strategy
deck casts are the two the agency picks, asked as a decision on the page and in F1 ("Which two
creators are the options for {concept}?"). When the agency picks fewer, the deck says "Only {n}
option for {concept}". Each option the agency picks carries `detail.option`: `{pick, pickedBy,
pickedAt}`, and the card's first `details` line is any figure Atlas holds no data for ("No hook
rate on file"), as a fact.

**Output rows carry the four figures** (hook rate, Reels interaction rate, past paid partners,
partnership readiness) in `detail.adFigures` (keys per **Creator discovery**, **Ad figures on
every card**) and on each card. Findings also carry `detail.campaign` and `detail.lane`; Gate 2
is composed from them.

**The feedback loop still runs**: F1 is the agency team's decision before the packet goes out; the
client's decisions come back at Gate 2, written by the main thread.

## Atlas quirks that apply here

`search_creators` carries no post-level fields, so every creator needs its own `search_posts`
call. `lookup_creators` takes up to 100 items per call, has no status-check tool (re-call with
the same items to re-read `fetching` ones, about every 15 seconds, up to roughly 3 minutes),
and is attributed with `asProfileId`. Search indexing lags a lookup; re-run
the searches for fetched creators after it settles. `account-not-discoverable` is cached for 7
days: report it, never retry it. Project the `media` and `instagram.account` containers, not
leaf URLs; published pages cannot load `cdn.aspire.io` images, so embed them.
