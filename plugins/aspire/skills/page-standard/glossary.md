# Glossary and banned phrases

The words every page uses for the same thing, the phrases no page uses, and the words that judge a
person. The page check reads
the banned-phrase list below (R11) and so does the fill script, so a page made either way is held
to the same list. The rubric (`rubric.md`) says how to fix a page that uses one.

## Contents

- [1. Glossary](#1-glossary)
- [2. Banned phrases](#2-banned-phrases)
- [3. Words that judge a person](#3-words-that-judge-a-person)

## 1. Glossary

Say each measure the way it is written here, every time, and define it on the page where the
reader first meets it when the reader may not know it.

| Term | What it means on a page |
| ---- | ----------------------- |
| Views | How many times a post was played or shown, as the network counts it. An Instagram image has none |
| Engagement per 1,000 views | Likes, comments, shares and saves for every 1,000 views (`SKILL.md`, section 8). A page that counts fewer parts names them and never uses this name |
| Median | The middle value of the posts counted: half did better, half did worse. Pages compare with the median, never the average, unless they say so |
| The usual | An account's own median over the window the page names ("3.1 times her usual") |
| Baseline | The figure a page compares with: the usual, the prior period, peers of the same size, or a goal. Every number on a page has one |
| Directional | A figure from too few posts to rely on, marked as `comparisons.md` says |
| Share of voice | A brand's share of the posts, or of the views, about the brands compared, over the same window |
| Hook rate | The share of people who watch past the first 3 seconds of a video |
| Paid label, no paid label | Whether a post by someone other than the brand carries the network's paid partnership label (`post-kinds.md`). Never "organic" or "unpaid" |
| Insight | A finding that is surprising, explained, and matters to the reader, with its evidence, its comparison and what to do about it. A page has at most three |
| Next step | An action with a verb, an object, an owner, a date, the effect it should have and its cost |
| Decision | What the reader must approve, kept apart from the next steps (R6) |
| Source label | Where a claim came from: Atlas, Brand memory, Web, You, Our read, or a connected tool by the name the reader knows (`templates.md`, section 2) |
| Confidence | How sure the page is (high, medium or low) and why, in one line |
| Freshness | How old the figures are: the newest post Atlas holds and when it was last fetched (`SKILL.md`, section 9) |

## 2. Banned phrases

No page uses these, outside quoted words (a creator's caption, someone's own words). They are
filler, sales talk or vague verbs: each line gives the forms the check refuses and what to say
instead. Agent, tool and system names are refused too; that list is the page check's (R11 in
`reader-standard.md`).

Each line is the forms, separated by commas, then `|` and what to write instead. The check matches
each form as whole words, in any case. To add a phrase, add a line here; nothing else changes.

<!-- banned-phrases -->
```text
leverage, leverages, leveraged, leveraging | use, and say for what
utilize, utilizes, utilized, utilizing, utilise, utilises, utilised, utilising | use
synergy, synergies | say what each side adds
deep dive, deep dives, deep-dive | a close look, or say what was checked
game changer, game-changer, game changers, game-changers | say what changed and by how much
move the needle, moves the needle, needle-moving | say the figure it should move
low-hanging fruit | the quickest step, and say which
actionable insights, actionable insight | the finding and the step it leads to
best-in-class | say who it beats, on which figure
best practices, best practice | say the practice
data-driven | say which figures were used
holistic | say what is covered
seamless, seamlessly | say what the reader does not have to do
robust | say how much it rests on
unlock, unlocks, unlocked, unlocking | say what it lets the reader do
supercharge, supercharges, supercharged | say the effect, with a figure
optimize, optimizes, optimizing, optimise, optimises, optimising | say what to change and how
delve, delves, delving | look at, or check
impactful | say the effect, with a figure
learnings | lessons, or what we learned
double down, doubling down | do more of it, and say how much
going forward, moving forward | from now on, or a date
at the end of the day | cut it
it's worth noting, it is worth noting, worth noting that | cut it, and say the thing
in today's landscape, in today's world | cut it
circle back | follow up, with a date
crushing it, killing it | say the figure and what it beat
```
<!-- /banned-phrases -->

## 3. Words that judge a person

No page, agent, or reference gives a named creator, applicant, roster member, affiliate, or
candidate a score, a rank, a tier, a "best" or "top" label, a recommendation, or a call. A page
shows the evidence against the brand's saved criteria (met, not met, or no data, with the source)
and the red lines a creator's own posts hit, and a person decides. Content (a post, a cut, an ad,
a draft) may still be judged against its brief.

This is the one list of those words. The fill script (`page-fill.md`) refuses each rule's patterns
in a page's reader text and the `judged` words in the fields a person is sorted or grouped by (a
Shortlist's `order`, a creator's `group`, `summary`, `tags`, and stat values), the `statNames`
in a creator's stat labels, and
`scripts/check-person-verdicts.sh` refuses the patterns in every plugin file. `{who}` in a pattern
stands for the person nouns in `who`. Patterns are Python regular expressions matched in any case.
To change what is refused, change it here; nothing else changes.

<!-- person-verdict-words -->
```json
{
 "who": "(?:creators?|applicants?|members?|affiliates?|candidates?|influencers?)(?:'s|s')?(?![\\w'])(?! (?:posts?|content|cuts?|ads?|videos?|drafts?|clips?|briefs?|formats?)\\b)",
 "judged": "\\b(scor\\w*|fits?|match\\w*|rank\\w*|rating\\w*|rated|grade\\w*|tier\\w*|(?<!follower )(?<!follower-)band\\w*|best|best of|strongest|weakest|worst|top|recommend\\w*|verdict\\w*|approve\\w*|reject\\w*|maybe|risky|unsafe|align\\w*|priorit\\w*|pick(s|ed)?|outperform\\w*|book (now|first))\\b",
 "statNames": "\\b(scor\\w*|fits?|match\\w*|rank\\w*|rating\\w*|rated|grade\\w*|tier\\w*|(?<!follower )(?<!follower-)band\\w*|verdict\\w*|align\\w*|priorit\\w*)\\b",
 "rules": [
  {"rule": "fit-or-match-score", "what": "a fit or match score or rating on a person", "patterns": [
   "\\b(fit|match|matching)[ _-]?(scor(e|es|ed|ing)|ratings?|grades?)\\b",
   "\\b(fit|match)(Score|Rating)\\b",
   "\\b(score|fit) ring\\b",
   "\\bcampaign match\\b",
   "\\b(match|fit) bands?\\b|\\b{who} bands?\\b|\\bband badges?\\b"]},
  {"rule": "person-call", "what": "an Approve, Maybe, Reject (or Yes, Maybe, No, or Go, No go) call on a person, or a Can't vet", "patterns": [
   "\\bapprove\\W{1,4}maybe\\b",
   "\\bmaybe\\W{1,5}(or\\W+)?reject\\b",
   "(?<!priority yes, )(?<!priority-yes, )\\byes\\W{1,4}maybe\\W{1,5}(or\\W+)?no\\b",
   "\\bgo\\W{1,5}(or\\W+)?no[- ]go\\b.{0,30}\\b{who}",
   "\\bcan'?t[ _-]?vet\\b|\\bcant_vet\\b|\\bcannot vet\\b",
   "\\bslate call\\b|\\bsettles? (the|a|each) maybe|\\bto contact, maybes\\b",
   "\\brecommended\\W{1,4}(approve|reject|maybe)\\b",
   "\\brecommend(s|ed)? (to )?(approve|reject)(ing)? (the |a |this |each )?{who}"]},
  {"rule": "person-verdict", "what": "a verdict, score, rating, grade, or tier given to a person", "patterns": [
   "\\b{who} (verdict|score|rating|grade|tier)s?\\b",
   "\\b(verdict|score|rating|grade|tier)s? (on|for|of) (each|every|a|an|the|this|one) {who}",
   "\\b(score|grade|rank)s? (each|every|all|the|a|an|this|these|those) {who}",
   "\\b(scores|scored|scoring|grades|graded|grading|rates|rated) (the|each|every|all|these|those|this|a|an) ([\\w'-]+ ){0,2}?{who}",
   "\\brate (each|every|all) {who}",
   "\\b(overall|final) (score|rating|grade)\\b",
   "\\b(rating|score|grade)\\W{1,3}\\d+(\\.\\d+)? ?(/ ?|out of )\\d+",
   "\\b(fit|quality|creator) tiers?\\b|\\btier list\\b|\\b(the|an?) (?-i:[A-D])[- ]tier\\b|(?-i:\\b[A-D]-tier\\b)",
   "\\b(strong|good|great|weak|poor|bad|best|perfect|ideal|top) (fit|match)(es)?\\b|\\bnot a (good )?fit\\b",
   "\\bwhy we (picked|chose|selected)\\b",
   "\\b(our|claude's|the agency's) (top |first |best )?picks?\\b",
   "\\b{who} (who|that) (best )?fits?\\b",
   "\\brecommend(s|ed|ing)? (?!(cuts?|posts?|videos?|drafts?|ads?|clips?|hooks?)\\b)([\\w'-]+,? ){0,6}?per {who}",
   "@handle\\b.{0,160}\\|\\s*recommendations?\\b",
   "(\\bflow ?chips?|\"group\"|`group`)\\W.{0,60}?\\btier \\d"]},
  {"rule": "person-rank", "what": "a ranking of people, or a list ordered best first", "patterns": [
   "\\brank(s|ed|ing)? ([\\w'-]+ ){0,3}?({who}|people)\\b",
   "\\b{who} (ranked|in rank order)\\b|\\bleaderboard\\b",
   "\\b(best|strongest|weakest|worst|top)[- ]((\\d+%?|two|three|four|five|six|seven|eight|nine|ten|twenty|fifth|tenth|quarter|third|half)( of( the| all| our| in-scope)?)? |performing |rated )?{who}",
   "\\b(best|top)[- ]first\\b",
   "\\bthe (score|rating|fit|match)(e?s)? (ranks?|orders?|sorts?)\\b(?! (posts?|content|cuts?|ads?|drafts?|videos?)\\b)",
   "\\b(ranked|sorted|ordered) by (score|fit|match|rating|grade)",
   "\\bbest of (the|this|our|all|your)\\b",
   "\\b(top|best|bottom|low)[- ](earners?|performers?)\\b",
   "\\b{who}\\W+([\\w'-]+\\W+){0,2}?outperform\\w*|\\boutperform(s|ed|ing)? (the other|other|every|all( the)?) {who}",
   "\\b(book|contact|hire|sign|cast|message|reach out to) (him|her|them|@\\w+) (first|now)\\b|\\bbook (now|first)\\b",
   "\\b(high|top|low)[- ]priority {who}|\\bprioriti[sz]e (the |these |those )?{who}",
   "\\b{who}\\b.{0,120}?\\brank(s|ed|ing)? (them|those|these)\\b",
   "\\b{who} (are|is) (actually )?driving sales\\b|\\bwho is actually driving sales\\b"]},
  {"rule": "person-flag", "what": "flagging or labelling a person rather than reporting a post", "patterns": [
   "\\b(flag|flags|flagged|flagging) (the |each |a |this |that )?({who}|person)",
   "\\b(mark|marks|marked|marking|label|labels|labelled|labeled|tag|tags|tagged) (the |each |a |an |this |that )?({who}|person|@\\w+) as\\b",
   "\\b(unsafe|risky|high[- ]risk|brand[- ]safe) {who}",
   "\\bred flags?\\b"]},
  {"rule": "person-verdict-data", "what": "a page's per-person verdict field", "patterns": [
   "\\\"verdict\\\": \\\"(yes|maybe|no)\\\"|data-verdict=\\\"(yes|maybe|no)\\\"",
   "`verdict`:? ?`(yes|maybe|no)`"]}
 ]
}
```
<!-- /person-verdict-words -->
