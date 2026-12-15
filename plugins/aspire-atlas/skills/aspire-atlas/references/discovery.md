# Discovery

Finds creators for the brand, interactive only. A quick search answers one ask from what Atlas
holds; a campaign shortlist keeps a pool of undecided candidates for one named campaign, with the
evidence on each against the campaign's criteria. Every list follows `SKILL.md`, **Evidence, no
verdicts**: no score, no rank, no "best", and the order is a neutral key the user chose. A bold
section name is another part of this skill (`SKILL.md`, **Sections**).

## Contents

- [1. Quick search](#1-quick-search)
- [2. Campaign setup](#2-campaign-setup)
- [3. Filling the shortlist](#3-filling-the-shortlist)
- [4. The evidence on each candidate](#4-the-evidence-on-each-candidate)
- [5. Answer, findings and decisions](#5-answer-findings-and-decisions)

## 1. Quick search

"Find fitness creators in Texas", "who posts about {product}": `search_creators` with the filters
the ask names (network, follower range, country, bio words), and `search_posts` with `match_phrase`
on `text` (or `queryText` for a theme) to find the authors who post about the topic. Leave out the
brand's handles and every saved `competitor`. Answer in chat: up to 20 handles in the order the user
asked for (followers by default, said in one line), each with followers, country, and the posts that
matched with links. Offer cards (`SKILL.md`, Guardrails) and a campaign shortlist (2) in one
question. It saves nothing.

## 2. Campaign setup

Read brand memory once (`get_brand_context`, `includeSuperseded: true`). The campaign's keys are
`campaign:{slug}-brief`, `-criteria` and `-pool`, `{slug}` from the campaign's name (**Atlas tools**,
Calibration kinds). With all three saved, go to 3 and offer "Change setup" on the run question.
Several saved campaigns: ask which. Otherwise:

1. S1: "What is the campaign? Describe it in your own words." Three starters drawn from
   `brand:summary` and `brand:business-context`. Saved as `brand_fact` `campaign:{slug}-brief`,
   section `business_context`, the user's words verbatim.
2. S2 to S5, written from S1 and brand memory, one per call, each with 2 to 4 options inferred from
   them, skipping any S1 already settles: who the creators are and who they reach; networks
   (Instagram, TikTok or both; always asked); the follower range, framed as reach against cost;
   market and language when the campaign has one; content needed and who is ruled out, stating that
   saved competitors and the brand red lines (**Atlas tools**, Calibration kinds) already apply.
   Saved together as `guideline` `campaign:{slug}-criteria`, `concern: "requirement"`, one line per
   answer.
3. S6: "How many candidates should the shortlist hold, and in what order?" 25 in the order found
   (Recommended) / 50 in the order found / 25 by follower count. Saved as `guideline`
   `campaign:{slug}-pool`, `concern: "ceiling"`, "pool target {n}; order: {added | followers | name}".
4. Confirm once: "Save this campaign setup for {brand}? Everyone on the team will use it." Then write
   the three records with `append_calibration`, `appliesTo: ["creator-discovery", "{slug}"]`,
   `provenance: "interview"`.

## 3. Filling the shortlist

1. **The pool now.** `search_insights` with `prefix` `creator-discovery-{profile}-{slug}-`, newest
   record per `entityId`, keeping only `runKey`s that are that prefix plus a date. Undecided
   (`action_item`) candidates hold a slot; every handle ever written for the campaign is never added
   again.
2. **Never add**: the brand's handles, a saved `competitor`, a handle already decided for this
   campaign, or a creator whose `creator:{ig|tt}-{handle}` record holds the team's stance `reject`
   (**Vetting**, Decisions saved). Any other saved stance is shown on the candidate as the team's
   words.
3. **Sources, in order, until the pool is full.** Each candidate carries where it was found, in
   words, never as a number:
   - "Worked with you": saved `partner` records, and the accounts the brand's own posts tag.
   - "Posted about you": `search_posts` whose `text` names the brand, or that mentions or tags a
     brand handle (`nested`), newest first.
   - "In Atlas": `search_creators` on the criteria (network, followers, country), then the topic
     read in 4.
   - "New to Atlas": the creator marketplace, only after one question: "Search the creator marketplace
     for up to {n} new creators? It uses discovery credits, and a TikTok account Atlas doesn't hold
     costs one paid lookup." Search (Recommended) / Only creators Atlas holds.
4. **Marketplace search**, one call per keyword:
   `search_creator_marketplace({ keyword, networks, instagram: { filters }, tiktok: { filters }, asProfileId })`. Send a filter block only for a network
   in `networks`. Instagram: `creatorMinFollowers` and `creatorMaxFollowers` rounded outward to 0,
   10000, 25000, 50000, 75000, 100000, 250000 or 1000000, `creatorCountries`, and
   `excludeMessagedCreators: true`; a yes-only filter is `true` or left out. TikTok: `minFollowers`,
   `maxFollowers`, and `countryCodes` from one region (US; DE, ES, FR, GB, IT; or the rest), only
   codes TikTok supports; label ids only from `list_creator_marketplace_labels`. Each started network
   returns a `jobId`: poll `get_job_status` until `completed` or `failed`; a skipped network is named
   in the gaps. Results land in `search_creators` 1 to 3 minutes later (filter `indexedAt` on the
   last 2 hours, the network and the country).
5. A web-sourced handle is resolved with `lookup_creators` under the same approval before it is
   read; one that does not resolve is dropped.

## 4. The evidence on each candidate

1. **The criteria map, once per run.** Split `campaign:{slug}-criteria` into numbered criteria
   (`c1`, `c2`, …) in its own words, one thing to check each. Give each a measure: `trait` (who they
   are), `topic` (what they post), `followers`, `country`, `language`, `format`, `cadence`,
   `engagement`. An exclusion ("never promoted a competitor") is checked as posts that show it; a
   criterion posts cannot show is No data, "not from posts".
2. **Posts read per candidate.** `search_posts` on the author, last 90 days, newest first, limit 50,
   widened once to 180 days when under 5 are held. Every count is over these posts and names them
   ("4 of 31 posts, 90 days").
3. **One status per criterion**: Met, Not met, or No data with what is missing. `trait`: 3 or more
   posts say it in their own words (a bio claim is a lead, never a match). `topic`: 3 or more posts
   and at least 20% of those read. `format`: half or more. `followers`, `country`: the value on
   record. `engagement`: the median (likes + comments) ÷ followers over at least 5 posts. Nothing is
   weighted or added up.
4. **Facts listed on the candidate**: each post that hits a brand red line or mentions a competitor,
   with its link and date, and whether Atlas holds a contact route. A candidate with any of them
   still appears; the team decides.

## 5. Answer, findings and decisions

1. Ask before the run: "Save the shortlist to {brand}'s Atlas insights?" Save (Recommended) / Chat
   only.
2. Chat: how many were added from each source, then the numbered list in the saved order, each with
   handle, network, followers, where it was found, each criterion's status with its count, the facts
   in 4, step 4, and a link. A short pool says why, with its numbers, and is never padded. Offer the
   list as a page (**Page**) and cards in one question.
3. On Save: `append_insights`, `runKey` `creator-discovery-{profile}-{slug}-{YYYY-MM-DD}`, one
   `action_item` (`priority` `low`) per new candidate, `entityKind` `account`, `entityId` the
   account's `externalId`, `detail` with `campaign`, `source`, `criteria` (`[{id, status, count,
   evidence[]}]`) and `redLineHits`.
4. Decisions come in the user's words against the numbers ("keep 1, 3 and 4, drop the rest").
   Confirm once, naming the handles: "Keep @a, @b and @c and drop the other 9?" Then write each as a
   new finding under the same `runKey` (`went_well` kept, `needs_improvement` dropped, with
   `detail.decision` and the user's words). An undecided candidate is never dropped by age.
