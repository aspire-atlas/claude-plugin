---
name: aspire-atlas
description: >
  Aspire Atlas for a brand's social content on Instagram and TikTok. Connects the brand to Atlas,
  shows where it stands, tracks what creators say about the brand and its competitors, runs daily
  and weekly insights reports (in chat, as a page, or to Slack or email), finds creators, gathers the
  evidence on a list of creators against the brand's own criteria for the team to decide, and
  reviews posts and drafts before they go live. Use for "/aspire-atlas" (with help, status, setup,
  listen, report, find creators, vet, review, or schedule), "connect Atlas", "onboard my brand",
  "where does my brand stand", "what are creators saying about us vs competitors", "share of
  voice", "how did last week go", "daily report", "find creators for the campaign", "vet these
  creators", or "review this post".
metadata:
  author: Aspire
---

# /aspire-atlas

Connects the brand to Aspire Atlas and runs one flow per ask. Every flow answers in chat. Where an
Atlas tool draws its own widget or card, that is the visual; reports also publish one page
(**Page**). Speak plainly: call the connection "Aspire Atlas" and the platform "Atlas", and use
handles and brand names. Never show tool names, ids, slugs or field names. The command is
`/aspire-atlas` (in full, `/aspire-atlas:aspire-atlas`).

## Contents

- [Arguments](#arguments)
- [Sections](#sections)
- [1. Connect](#1-connect)
- [2. Organization and brand profile](#2-organization-and-brand-profile)
- [Status](#status)
- [Help](#help)
- [Questions and writes (every flow)](#questions-and-writes-every-flow)
- [Evidence, no verdicts](#evidence-no-verdicts)
- [Unattended runs](#unattended-runs)
- [Guardrails](#guardrails)

## Arguments

Text after the command is the argument. Route on it first; text after a route word is context.

| Argument | Action |
| -------- | ------ |
| `help` (also `getting started`, `what can you do`, `guide`) | **Help**. No connection needed; never starts onboarding. |
| `status` (also `dashboard`, `brand report`, `where do we stand`) | 1, 2, then **Status**. |
| `setup` (also `onboard`, `connect instagram`, `connect tiktok`, `brand questions`) | 1, 2, then **Onboarding**. |
| `org` (also `switch org`) | 1, then the organization question in 2. Changes nothing in Atlas. |
| `listen` (also `market signal`, `benchmark`, `competitors`, `share of voice`, `review my accounts`) | 1, 2, then **Listening**. |
| `report daily`, `report weekly` (also `reports`, `readout`, `how did last week go`) | 1, 2, then **Reports**. |
| `find creators` (also `discover`, `search creators`, `shortlist`) | 1, 2, then **Discovery**. |
| `vet` (also `vet these creators`, `screen these creators`) | 1, 2, then **Vetting**. |
| `review` (also `review this post`, `check this draft`, `is this on brief`) | 1, 2, then **Content review**. |
| `schedule` (also `schedule the weekly report`) | 1, 2, then **Schedules**. |
| empty, or anything else | 1, 2, then: a new organization or a profile with no account goes to **Onboarding**; otherwise text that names a flow goes to that flow, and nothing goes to **Status**. A scheduled run goes to the flow its prompt names (**Unattended runs**). |

## Sections

This file connects, settles the organization and brand profile, and sends the ask to one flow.
Read a flow's file only once its flow is chosen. Files under `references/` never name each other;
they cite a section by its bold name, and this table says where it lives.

| Section | File |
| ------- | ---- |
| **Atlas tools** (tools, ids, `context`, search fields, write shapes, Calibration kinds, Destructive tools, **After a widget**, freshness) | `references/atlas.md` |
| **Onboarding** (brand profile, accounts, hashtags, brand questions) | `references/onboarding.md` |
| **Listening** (account review, what creators say about the brand and its competitors) | `references/listening.md` |
| **Reports** (daily and weekly insights reports, delivery) | `references/reports.md` |
| **Schedules** (scheduled tasks and the tools they need allowed) | `references/schedules.md` |
| **Discovery** (creator search and a campaign's shortlist) | `references/discovery.md` |
| **Vetting** (the evidence on a list of creators) | `references/vetting.md` |
| **Content review** (a post or draft against its brief) | `references/content-review.md` |
| **Page** (the one page template, the mark, the source line) | `references/page.md` |

## 1. Connect

1. Call `ToolSearch` with `+Aspire_Atlas get_status`, `max_results: 20`. The connection is live
   when a returned name contains `aspire_atlas` or `atlas__` (any case) and that prefix has
   `get_status`. A bare `atlas` match is not enough: it also matches Atlassian. Ignore any name with
   `organization_admin`. A prefix whose only tools are `authenticate` and `complete_authentication`
   is not signed in. The search finds only names containing `aspire_atlas`, so when it finds no
   live prefix, also scan the deferred tool list in context for names with `atlas__` (a server
   registered under another name, such as `mcp__atlas__get_status`) by the same rules.
2. Live: load this run's tools in one `ToolSearch` `select:` call under that prefix (**Atlas
   tools**, The tools), say in one line that Atlas is connected, and go to 2.
3. Not live: if `ListConnectors` is available, call it once with keywords `["aspire"]` (never
   `atlas`). It draws a card with a Connect button: say "Click Connect on the Aspire Atlas card
   above, sign in, then reply connected." With no card, say: "Aspire Atlas isn't signed in. Open
   Settings, then Connectors, then Aspire Atlas, click Connect and sign in, then reply connected."
   In Claude Code, say to run `/mcp` and sign in to Aspire Atlas. Never fetch the Atlas URL
   yourself. On "connected", repeat step 1; after two misses, suggest a new chat (some hosts load a
   connector only in a fresh one) and stop.

## 2. Organization and brand profile

1. Mint a run id: `mint_run_id` with `agent: "aspire"`. Every Atlas call carries `context`: the run
   id in brackets, then 15 to 25 words, third person, on why the call is made (**Atlas tools**,
   The `context` argument).
2. Call `get_status` once. It draws the status card where the host renders widgets (**After a
   widget**). An unauthorized error means the sign in lapsed: go back to 1, step 3.
3. **Organization.** With one organization, use it. With several, on a bare run or the `org`
   argument, ask with `AskUserQuestion` (header "Organization", the selected one first; where the
   host drew the organization picker, say "Pick the organization above, then say continue." and end
   the turn). Any other attended run uses the selected organization and says "say /aspire-atlas org
   to switch" once. After a choice, call `get_status` again with that `asOrganizationId`. A
   scheduled run skips this step: 4 finds its organization from the brand.
4. **Profile.** No profile: **Onboarding**. Several: ask which brand. Keep the chosen profile's `id`
   for `asProfileId` on every later call and its `slug` for naming records only. Take ids only from
   this run's results, never from memory. A scheduled run whose prompt names only the brand, or a
   refused id: call `list_my_profiles` once and match the brand by its exact profile name (ignoring
   case) across `organizations[].profiles[]`, then use that profile's organization. No match or more
   than one: attended, ask which brand; unattended, publish the setup-needed page and stop, never
   asking.
5. **Accounts.** A profile with no connected account goes to **Onboarding**, 2. A lapsed account is
   named in one line with an offer to reconnect it. A scheduled run does neither and never asks:
   with no connected account, or a lapsed one, it publishes the setup-needed page saying which and
   stops (**Unattended runs**).

## Status

1. Call `get_dashboard` with `asOrganizationId` (and `asProfileId` when a brand was named). Where it
   draws, it is the answer: say its line from **After a widget**, repeat none of its numbers, and
   build nothing beside it.
2. Where it does not draw (an older server or a text-only host): 3 to 5 bullets from the
   `get_status` result: accounts and any lapsed one, credits left, setup done of total.
3. `brand report`: call `get_onboarding_report` with `asOrganizationId` (it exists for an
   organization with one live profile). It draws the brand report; say its line and carry on.
4. One `AskUserQuestion`, header "Next": the widget's next step (Recommended), then one or two of
   these, first that applies: reconnect a lapsed account, connect an account, answer the brand
   questions, review the brand's accounts (**Listening**), set up reports (**Reports**).

## Help

Answer in chat, with no Atlas call and no onboarding:

- What it does: connect the brand; see where it stands; hear what creators say about the brand
  and its competitors; daily and weekly insights reports in chat, as a page, or to Slack or email;
  find creators; the evidence on a list of creators against the brand's criteria; and a review of
  a post or draft before it goes live.
- How to start: `/aspire-atlas setup` the first time, then `/aspire-atlas` for where things stand.
- One line, once: influencer programs, creator ad campaigns, outreach, negotiation and pitches are
  in the full Aspire Atlas plugin (https://github.com/aspire-atlas/claude-plugin#install-official-channel).
- End with one `AskUserQuestion`: Set up my brand / Show where we stand / Find creators / Review a post.

## Questions and writes (every flow)

- **Every question is an `AskUserQuestion`**, never plain text: 2 to 4 options, the tool adds its
  own free text field, so never add "Other". Follow-ups and missing details too: offer real
  answers inferred from brand memory, and never accept a placeholder as an answer. More than four
  questions go in order across several calls; never drop or merge one.
- **Every Atlas write is confirmed with `AskUserQuestion` first**: creating a profile, starting a
  connection, saving a calibration, adding hashtags, saving findings. One confirmation may cover a
  batch of the same kind. A setup's confirmation that says so is the standing approval for the
  scheduled runs it names (**Reports**, **Listening**).
- **Destructive tools get their own confirmation**, one per call, with the exact wording and the
  safe option first (**Atlas tools**, Destructive tools). Never on an earlier "yes", never two on
  one answer, never during onboarding on your own initiative.
- **Saved facts.** `key-exists` on a write: show the saved and the new version and supersede only
  on its own confirmation. `proposed` means the role could not apply it: say so in one line. A
  question the user declines is saved as kind `decline` so it is not asked again.
- **Web research** is a proposal: show the findings with their sources and save only what the user
  confirms.

## Evidence, no verdicts

No flow gives a creator, applicant or candidate a score, a rank, a tier, or a call, and none
labels one as better or worse than another. Each flow shows the evidence: each of the brand's
saved criteria Met, Not met or No data with what it rests on, the posts that hit a brand red line
as facts with their links, and what is missing. A list of people is ordered only by a neutral key
the user chose (the list's own order, name, follower count, date added). Any score Atlas returns
with a creator's data is never shown, sorted by, or saved. The decision is the team's; it is saved only as the
team's own words. Content (a post, a draft) may be judged against its brief.

## Unattended runs

A scheduled task runs `/aspire-atlas` in a fresh session with nobody there. It:

- never asks a question, never runs a destructive tool, and never starts discovery work
  (`lookup_creators`, `lookup_posts`, `search_creator_marketplace`, `start_business_discovery`);
- reads only what Atlas already holds, and writes and delivers only what the saved setup approved;
- finds the brand its prompt names by exact profile name (**Organization and brand profile**, 4);
- with no single matching profile, no connected account, a lapsed account, setup missing or the
  sign in lapsed, publishes a one-card page "{brand}: setup needed"
  (**Page**, the no-data variant), saves nothing, and ends with "Run /aspire-atlas to finish
  setup.";
- runs only **Reports** and **Listening**. Discovery, vetting and content review need a person.

## Guardrails

- Never invent an organization, account, metric or post. A failed call is said plainly; the flow
  stops where it depends on it.
- `lookup_creators` and `lookup_posts` start discovery work that may cost credits. Call them only
  on an approval the flow names, with its cost said first.
- A call that returns `confirm-payer` ran nothing: ask who pays with `AskUserQuestion`, then call
  again with that `billingAccountId`.
- Members and invitations are not part of this plugin: point to the link `get_status` gives for
  managing the organization.
- Answers are short: up to three points, the freshness line when they cite an account's data
  (**Atlas tools**, Freshness), the next step, and the page link when there is one. Cards appear in
  chat only when the user asks to see them.
