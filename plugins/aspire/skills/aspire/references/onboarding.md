# Onboarding (Phases 4 and 5)

Used when Phase 2 + 3 routes to Phase 4 (a new organization, or a profile with no linked
account) or to Phase 5 (brand context). SKILL.md's **Sections** index routes to
Phase 6.

## Contents

- [Phase overview](#phase-overview)
- [Progress bar: the onboarding groups](#progress-bar-the-onboarding-groups)
- [Phase 4: New organization setup](#phase-4-new-organization-setup)
- [The brand's website](#the-brands-website)
- [Phase 5: Build brand context (shared brand memory)](#phase-5-build-brand-context-shared-brand-memory)

## Phase overview

| Phase | Goal | Status |
| ----- | ---- | ------ |
| 1 | Confirm the Atlas connection is live | Implemented |
| 2 | Authenticate and select organization | Implemented |
| 3 | Read current org status (new vs existing) | Implemented |
| 4 | New org: create profile, connect social accounts | Implemented |
| 5 | Capture brand context into shared brand memory | Implemented |
| 6 | Subagent evaluates connected accounts and produces first insights | Implemented |

Three standing rules apply across phases: brand-facing calibration questions offer a web
research option whose findings are shown before anything is written (Phase 5), the chat
reply is the answer in text, with cards and images only when the user asks to see them
(**Visual output**), and every page, creator card, and chart uses the brand's saved theme when
there is one (**Theme**). A creator drawn on a page uses the creator card
(**Creator card**).

## Progress bar: the onboarding groups

When running the phases, report them as three groups,
one run each. A new `title` starts a new run, so each group's bar starts over at 0%. Send the
group's `tasks` in order when it starts, then call again as each task finishes with `done` and
`phase` naming the task in progress:

| Group | `title` | `tasks` | Runs |
| ----- | ------- | ------- | ---- |
| 1 | `Connecting` | `Verify Aspire Atlas` (Phase 1), `Get organizations`, `Pick the organization`, `Get status` (Phase 2 + 3) | Every run. Mark `Pick the organization` done at once when no question is asked; on a bare run it stays in progress while the selector waits. |
| 2 | `Onboarding` | `Create the brand profile` (4.1), `Connect a social account` (4.2), `Confirm the account` (4.2 terminal status) | Only when Phase 3 routed to Phase 4. Drop `Create the brand profile` when the profile exists. Skip the group for an existing org with a connected channel. |
| 3 | `Brand questions` | One task per Phase 5 question still open (leave out the ones already handled), then `Theme and rates offers` and `First insights` (Phase 6) | Optional. Start it only when Phase 5 runs. A declined question is marked done, not left open. |

Finish each group with `finished: true` before starting the next. A group that does not run is
never reported, so the bar never shows steps the run skips. Call it once more with
`finished: true` when onboarding closes, or when a routed flow takes over after Phase 2 + 3.

## Phase 4: New organization setup

### 4.1 Create the brand profile

1. Ask for the brand name with `AskUserQuestion` (see the **Question format rule** in SKILL.md). Offer
   the organization's name and the user's company as options; the built-in free text field
   covers everything else.
2. Ask for that brand's website (P1b in **Onboarding questions**). In an agency's organization the
   organization's own site belongs to the agency, not to this brand, so never offer it as the
   answer. "Find it on the web" runs 1 or 2 searches, shows the site it found with its source, and
   uses it only once the user confirms; nothing is written to brand memory. "No website yet" leaves
   it empty.
3. Confirm with `AskUserQuestion`: "Create a profile for **{name}** ({domain}) in {org name}?"
   (drop "({domain})" when there is none) with options Yes / Change the name / Change the
   website. Only proceed on Yes.
4. Call `create_profile` with `name`, `asOrganizationId` and, when there is one, `website`. Keep
   the returned `id` in working state as `profile_id` and the `slug` as `profile_slug`; pass
   `profile_id` as `asProfileId` on every later call. A result with no `website` although one was
   sent, or with a different one, may be an existing profile returned for the same name: say so in
   one line, then confirm with `AskUserQuestion` ("Save {domain} as {name}'s website?", or which of
   the two to keep) before calling `update_profile` with `asProfileId` and `website`. When that
   call is refused, say why in one line (for the role: an owner or admin can save it; otherwise
   the result's reason) and use the site for this session only.
5. Re-sending the same name to the same org returns the existing profile rather than a
   duplicate, so a retry after a timeout is safe. If the returned slug carries a numeric suffix
   (`brand-2`), a different profile already owned the plain slug. Tell the user in one line; the
   display name is unaffected.
6. Renames (`update_profile` with `name`) change the display name only; the slug never changes. Say so
   before renaming and offer a fresh profile instead when the user wants a clean identifier.
7. **Deleting a profile** (`delete_profile`) is irreversible and removes its hashtags, brand
   instruction, and every calibration. Do it only when the user asks in this session, never
   during onboarding to "clean up", and only after the `AskUserQuestion` confirmation in
   **Atlas tools**, Destructive tools. A profile with linked accounts is refused by
   the server; do not unlink accounts to force a delete unless the user separately confirms
   that too.

### 4.2 Connect a social account

1. `AskUserQuestion`, multiSelect: which accounts to connect. Options: Instagram (channel
   `meta`), TikTok (channel `tiktok`), YouTube (channel `youtube`). Recommend Instagram or
   TikTok first: those two are what search and hashtag tracking read today. For partnership
   ads, the `meta` sign-in should also link the brand's Meta Business: tell the user to pick it
   in the **Meta businesses** group. Partnership content needs it and the brand's Instagram on
   the same profile (**Atlas tools**, **Partnership content**).
2. For each chosen channel, call `connect_channel` with `channel` and `asProfileId`.
   When the host renders the tool's own connect widget (the result shows it), do not build a
   second card: say its line from **Atlas tools**, **After a widget**, and go to step 3. The
   widget needs a click: start nothing else until step 3 reports a terminal status.
   Otherwise show the returned `connectUrl` as the **account connection card**, built and
   rendered exactly per **Connection card**; never paste the raw link when the card
   rendered. If the widget tool is unavailable or fails, use its **Fallback** (plain text, never
   a Markdown link).
3. Immediately call `connect_channel` again with only `elicitationId`. Each call long-polls
   about 30 seconds. Keep calling until the response reports a terminal status or its own
   `message` says to stop and check with the user. Never stop on a fixed call count. Never
   restart with `channel` + `asProfileId` on a timeout; that issues a second link. When the
   `message` says to stop, follow the card's **Expired links** rule: say the link may have
   expired and offer a fresh one.
4. If status is awaiting-selection, show the card's follow-up variant (or its text fallback)
   with `resultUrl`; the original link cannot be reopened.
5. Terminal statuses:
   - `complete`: read `outcome`. Confirm each entry in `linkedAccounts` by handle, and list
     any discovered but unselected accounts as available to add later. With `outcome`
     `none-linked`, say plainly that nothing was connected; with `partially-linked`, name the
     accounts in `failedAccounts` and their `error`. A `failedAccounts` entry with `error`
     `already-linked` follows the already-linked steps below.
   - `denied-at-provider`: the link is dead. Say the provider declined, then start over with
     `channel` + `asProfileId` to issue a fresh link. This is the one case where a new start
     is correct.
   - Already linked (a `failedAccounts` entry with `error` `already-linked`, not a status): the
     account is connected to another profile in Atlas. Find the same `platformAccountId` in
     `discoveredAccounts[].accounts[]`: its `alreadyLinkedTo` names that profile (show this name)
     and `alreadyLinkedToProfileId` is its id. Call `list_channels` with `asProfileId` = that id to show the
     user which profile holds it, then `AskUserQuestion`: "Keep **@{handle}** on {other profile} (Recommended)" /
     "Move it to {brand}". Only on "Move it", confirm again per the Destructive tools table,
     call `unlink_channel` with `asProfileId` = `alreadyLinkedToProfileId` and the `platform`
     and `platformAccountId` from `list_channels`. Never pass `alreadyLinkedToSlug`.
     Then start `connect_channel` fresh. Never unlink without both steps; another team may be
     relying on that connection.
   - Any other failure: report the network's reason and offer to retry or continue with the
     other channels.
6. **Do not ask any brand context questions until at least one channel reports `complete`
   with at least one entry in `linkedAccounts`** (`outcome` `all-linked` or `partially-linked`).
   A `none-linked` result does not count.
   While polling, the only user-facing output is the connection card (once per link) and, if a poll times out,
   one short line such as "Still waiting on the {network} sign in." Never fill the wait with
   questions: the user is in another tab finishing the sign in. The one exception is the card's
   **Expired links** question, asked only when a poll's `message` says to stop.
7. When every requested channel has reached a terminal status, or the user chose to skip it
   (**Expired links** in the card's reference), proceed to Phase 5 if at least one channel is
   `complete` with a linked account. If none is, say nothing was connected and ask with
   `AskUserQuestion`: "Try connecting again (Recommended)" / "Connect later". "Connect later"
   ends onboarding here with one line: "Run /aspire:aspire when you're ready to connect an
   account." Never move on to Phase 5 without a linked account.

### 4.3 Seed the watch-list (optional, quick)

If the user names hashtags they care about during Phase 5, call `add_hashtags` with
`networks` for the connected channels. TikTok caps at 50 active tags and gates eligibility;
Instagram accepts any string. Report per-tag results, not a blanket success.

TikTok tracks a hashtag only when it is in the set TikTok offers the linked account, and it
matches the tag exactly, capitals included. Before the confirmation for a TikTok add, read
`list_available_hashtags` with `network: tiktok` and compare each tag with the set, without its
`#` and ignoring capitals:

- No spelling of the tag is in the set: name it in the question. "TikTok doesn't offer #{tag} for
  this account yet. I can save it so it starts on its own if TikTok adds it."
- The set holds the tag with different capitals: say so, and TikTok gets the set's spelling.

A failed read never blocks the add. When it failed and a TikTok row comes back `ineligible`
(any other `reason`) or `pending`, read `list_available_hashtags` again before reporting the row.
If the set holds the tag with different capitals, say so and offer to add the set's spelling,
never that it starts on its own; if the read fails again, say Atlas could not confirm whether
TikTok offers it.

One `add_hashtags` call sends one `hashtags` list to every network in `networks`. When any
spelling changed, make one call per network: `networks: ["tiktok"]` with every tag in TikTok's
spelling, and one call for each other network with every tag as the user typed it. No tag is
left off a network. A call that fails as a whole, with no rows, is reported for its network only,
never as a result for every network: treat each of its tags as an `error` row with any other
`reason` on that network.

After the add, read each row's `state` and `reason`, and say it in plain words:

| `state` | Say | Retry |
|---|---|---|
| `registered` | Tracking now | No |
| `ineligible`, `reason` `no-creator-auth`, `no-account`, or `no-username` | Saved, but not tracked until the linked TikTok account is connected again; offer to reconnect it (4.2) | Never |
| `ineligible`, any other `reason` | Saved. TikTok doesn't offer this hashtag for the account yet; it starts on its own if that changes | Never |
| `cap-blocked` | Saved. The account's hashtag limit on {network} is full; it starts when a slot frees | Never |
| `no-channel` | Saved, but not tracked until a {network} account is connected; offer to connect one (4.2) | Never |
| `pending` | Saved; it starts on its own | Never |
| `search-window-full` | Not saved. Instagram's weekly search limit is reached. Give the user the date in the row's `retryAfter` and say to ask again after it; nothing adds it later by itself | The user asks again after `retryAfter` |
| `error`, `reason` `invalid-input` | Not saved. Atlas didn't accept this hashtag as written | Never |
| `error`, any other `reason` | It may not have been saved | See below |

For an `error` row with any other `reason`, read `list_hashtags` first. Match the tag to its
rows without the `#` and ignoring capitals, as in the compare before the add. The first line that
fits wins:

1. A TikTok tag listed as `pending` that is not in the eligible set is TikTok's refusal: report
   it as `ineligible` and never call it an Atlas failure. When the eligible set was not read
   before the add, read `list_available_hashtags` now; if that read fails too, say the tag is
   saved and that Atlas could not confirm whether TikTok offers it.
2. The tag is listed on that network in any state: it is saved, so do not add it again. Report
   the state `list_hashtags` shows.
3. The tag is not listed on that network: add it again, once, with `networks` set to the failed
   row's network only and the spelling that network got the first time.

## The brand's website

Every flow that reads the brand's site uses that brand's own website, not the organization's. It
applies before the Phase 5 web research option, the theme's web discovery (**Theme**, where the
answer fills T1's {domain}), the PPA pitch's product research (B4) and product images, the CAS
pitch's product truth read, and a correction to the brand snapshot (**Invited first turn**).

1. Read it from brand memory: the `website` field (`url`, `domain`, `source`) of
   `get_brand_context` with `asProfileId` = `profile_id`, the same read Phase 5 makes, never the
   organization's details and never memory. A `get_brand_context` read already made this session
   counts.
2. `source` `profile`: use it.
3. `source` `organization`: use it as is only when a fresh `list_my_profiles` shows one live
   profile in the organization and the saved relationship (`user:primary-contact`) is not
   `agency`, the same case the server's website backfill covers. Otherwise never use it silently:
   say which brand has no site of its own, then ask: "{brand} has no website of its own. Use
   {domain}, the organization's site, or give {brand}'s?" Options: Use {domain} for {brand} / Give
   {brand}'s website (the free text field takes it) / Skip. No option is marked recommended.
4. `website` null: ask P1b for this brand. `website` absent while the records read: say so in one
   line and ask P1b for this run only, saving nothing. A whole read that is `unavailable` follows
   the stop rule in **Atlas tools**.
5. Save the chosen site, whether typed, found or "Use {domain} for {brand}", with `update_profile`
   (`asProfileId`, `website`) after the write confirmation in **Questions and writes**, so it is
   not asked again. It needs admin or owner; for a member, or when the call is refused, use the
   site for this session only and say why in one line. A site the user found or typed in any
   other flow is saved the same way, never as an organization record.
6. Ask once per brand per session. "No website yet" or "Skip" means the flow runs as it does with
   no site (the theme's presets, product truth's "No brand website on record") and is not asked
   again this session. An unattended run never asks: it uses `source` `profile`, or
   `organization` in the one-profile case of step 3, and otherwise runs with no site and names the brand that is missing its site in the run's "setup
   needed" line.
7. An offer (the theme offer after Phase 5, any unprompted suggestion) never asks this first: it
   uses a site already settled this session or `source` `profile`, and otherwise leaves the
   site-reading option out.

## Phase 5: Build brand context (shared brand memory)

Entry condition: Phase 4.2 finished with at least one `complete` channel that linked an account
(`linkedAccounts` not empty; `none-linked` does not count), or Phase 3 routed an existing org here. Never start before that.

Brand context lives in Atlas's calibration layer, not in local notes, so every future session
and every teammate inherits it. Ask each question with `AskUserQuestion`, one at a time, in the
order given in **Onboarding questions**. That file maps each answer to a
calibration `kind`, `key`, and `detail` shape, and supplies the option set for each question.

Ask every question per SKILL.md's **Questions and writes** (the question format rule and
follow-ups). The web research option below is the Phase 5 web research rule other flows cite.

**Web research option (brand-facing questions):** every question marked `web: yes` in the
reference file carries a "Research it on the web" option in its option set. When the user
picks it:

1. Run `WebSearch` / `WebFetch` on the brand's public footprint (its website per **The brand's
   website** above, G2 or similar
   review sites, press, the linked social profiles). Keep it to 2 to 4 searches per question.
2. Share the findings with the user **before writing anything**: a 3 to 6 bullet summary with
   the source for each claim. Never write a calibration straight from search results.
3. Ask with `AskUserQuestion` whether to record the findings as stated, edit them (free text),
   or discard them. Only "record" or an edited version gets written.
4. Write with `provenance: "web"` and `sourceRef` set to the primary URL. If the user edited
   the findings, use `provenance: "interview"` instead, since the user now vouches for them.

Questions about the user or their team (role, team members, cadence, red lines) never offer
the web option; only the person can answer those.

Rules:

- Before asking anything, call `get_brand_context` with `asProfileId` = `profile_id` and
  `includeSuperseded: true` (all applied records in one call; `truncated` true means page the
  rest with `search_calibrations`). When the tool is absent, call `search_calibrations` (no
  filter, limit 100 per page, paged to the end) with the same arguments. `includeSuperseded`
  keeps moved facts from being re-asked as new. Skip every question that read shows as handled
  and never call `get_onboarding_form` (**Onboarding questions**, Which questions are open). Ask
  each open question once, with `AskUserQuestion`, and write with `append_calibration` as below.
- Write each answer with `append_calibration` right after it is given, `provenance:
  "interview"` (or `"web"` per the web research option above), `statement` under 280
  characters, supporting prose in `detail`.
- Stop after the core set (about 7 questions) unless the user wants to keep going.
- When the questions are done, and before Phase 6, make the theme offer from **Theme**, Offers,
  then the fee calculator offer from **Fee calculator**, Offers.
