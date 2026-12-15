# Connecting Aspire Atlas (Phase 1 connection and tool permissions)

Used by SKILL.md's Phase 1 when steps 1 to 3 of 1.1 find no Atlas tools, by Phase 2 + 3's
auth check for the connector card, and by the first-run guide and every schedule setup for 1.6.
Section numbers are Phase 1's.

## Contents

- [1.1 Detect (continued)](#11-detect-continued)
- [1.3 If not connected: guided add](#13-if-not-connected-guided-add)
- [1.3b If installed but not enabled in this chat](#13b-if-installed-but-not-enabled-in-this-chat)
- [1.3c If installed but needs sign in](#13c-if-installed-but-needs-sign-in)
- [1.4 Re-check](#14-re-check)
- [1.6 Tools a scheduled run needs](#16-tools-a-scheduled-run-needs)

## 1.1 Detect (continued)

4. If still nothing and `ListConnectors` is available, call it **exactly once** with
   keywords `["aspire"]` only. Never include `atlas` as a keyword: it substring-matches
   Atlassian and puts an unrelated row on the card. This single call both returns the
   connector state and renders the "Connectors that could help" card with a Connect
   button. Do not call `SuggestConnectors` or `ListConnectors` again afterwards; every
   extra call renders a duplicate card.
   Safety filter: if the result still contains more than one entry, keep only the one whose
   lowercased, space-stripped name equals `aspireatlas` or `atlas` (so never
   `aspireatlasorganizationadmin`), and never mention the others. Classify the surviving entry:
   - `enabledInChat: true` but no tools found: treat as a load glitch; call
     `RefreshMcpTools` once and retry step 1.
   - `enabledInChat: false`: state is **installed, not active here**. Go to 1.3b.
   - `connected: false`, `installState: needs_reconnect`, or `installState: unknown`:
     state is **needs sign in**. If `enabledInChat` is also false, 1.3b covers both steps.
     Otherwise go to 1.3c.
   - No surviving entry: state is **not installed**. Go to 1.3.
5. Only conclude **not installed** when every check above comes up empty.

**One card rule:** exactly one connector card per run, and always one. Every invocation of
`/aspire:aspire` or every "connected" reply that still fails detection renders a fresh card
via the single `ListConnectors` call, so the Connect button is always right above the
prompt. Never point the user at a card from an earlier message. The only thing to avoid is
a second call within the same run.

Always call the connector by its product name, **Aspire Atlas**, in every user-facing
message. Never surface raw field names, flags, or other connectors' names.

**Prefer the card over instructions.** When a connector card is on screen, the whole
user-facing message is one line pointing at it. Give the manual Settings steps only when no
card rendered (for example, `ListConnectors` is unavailable).

Do not attempt to reach `https://atlas.aspire.io/mcp` with an HTTP client or a web fetch.
The connection must come through the Claude connector, not an ad hoc request.

## 1.3 If not connected: guided add

The Aspire Atlas connector ships inside this plugin, so a missing connection almost always
means it is not signed in or not enabled in this chat (1.3b and 1.3c). Only when the plugin's
own connector is absent from the connector list (uninstalled or blocked by an admin) send the
manual steps below with `SendUserMessage` (or in the reply), then wait. Never suggest adding a
second connector when an "Aspire Atlas" entry already exists; that creates a duplicate.

```
Aspire Atlas isn't connected yet. Two minute fix:

1. Open Settings in the Claude app, then Connectors.
2. If Aspire Atlas is listed, click Connect and sign in with your Atlas account.
   If it is not listed, choose Add custom connector:
   Name: Aspire Atlas
   URL: https://atlas.aspire.io/mcp
   Save, then click Connect and sign in.
3. Come back here and reply "connected" (or run /aspire:aspire again).
```

Adapt step 1 when the user is in Claude Code: give
`claude mcp add --transport http atlas https://atlas.aspire.io/mcp` and tell them to run
`/mcp` to authenticate.

## 1.3b If installed but not enabled in this chat

With a card on screen (the normal case):

```
Click Connect on the Aspire Atlas card above, sign in if asked, then reply "connected".
```

Fallback, no card rendered:

```
Aspire Atlas is installed but not active in this chat.

1. Open the connectors menu in the message composer and turn on Aspire Atlas.
2. If it asks you to sign in, go to Settings, then Connectors, then Aspire Atlas,
   and click Connect.
3. Reply "connected". If the toggle isn't offered, start a new chat with
   Aspire Atlas enabled and run /aspire:aspire again.
```

## 1.3c If installed but needs sign in

With a card on screen:

```
Click Connect on the Aspire Atlas card above and sign in with your Atlas account,
then reply "connected".
```

Fallback, no card rendered:

```
Aspire Atlas is installed but not signed in.

1. Open Settings, then Connectors, then Aspire Atlas.
2. Click Connect (or Reconnect) and sign in with your Atlas account.
3. Reply "connected" when done.
```

## 1.4 Re-check

When the user replies, or on the next `/aspire:aspire`, repeat 1.1.

- Live: continue to Phase 2.
- Still missing after the user says they added it: ask them to confirm the connector shows a
  green or "Connected" state in Settings, and to start a new chat if it was added mid session
  (some clients only load new connectors on a fresh conversation). Do not loop more than twice;
  after that, point them to Atlas support and stop.

## 1.6 Tools a scheduled run needs

(1.5, recording the outcome and the tool prefix, is in SKILL.md.)

A scheduled task runs in a fresh session with nobody there to approve a tool call. When an Aspire
Atlas tool it calls still asks for permission, the run stops at that call and waits, so a list
build, a screening run, or a report never finishes. Each connector tool has its own permission,
so the user allows only the tools below, never every action of the task. The plugin can't read or change
that setting, so the user sets it once, tool by tool. Nothing else needs it: in a chat, approve
each prompt as it comes up.

**Allowed for scheduled runs.** This is the one list of Aspire Atlas tools to set to Always
allow; every other mention points here. Every other Atlas tool stays on Needs approval.

| Group | Tools |
| ----- | ----- |
| Read your organization, profiles, and channels | `get_status`, `list_my_organizations`, `list_my_profiles`, `get_profile`, `list_channels`, `get_brand_theme`, `get_brand_instruction`, `get_brand_context`, `search_calibrations`, `mint_run_id`, `get_job_status` |
| Read creators, posts, and insights | `search_creators`, `search_posts`, `search_insights`, `get_creator`, `get_card_images`, `list_creator_search_fields`, `list_post_search_fields`, `list_insight_search_fields`, `list_creator_marketplace_labels`, `list_hashtags`, `list_available_hashtags`, `list_hashtag_posts` |
| Read campaigns, ads, shops, and dashboards | `get_dashboard`, `get_onboarding_form`, `get_onboarding_report`, `list_applicants`, `get_cas_campaign`, `get_cas_setup_form`, `get_cas_briefs`, `get_cas_rates`, `get_cas_results`, `get_cas_selection`, `get_fee_rate_card`, `calculate_creator_fee`, `search_ads`, `show_ads`, `list_ad_accounts`, `list_ad_search_fields`, `search_partnership_content`, `show_partnership_content`, `get_shop_analytics` |
| Find creators and posts (may use discovery credits) | `lookup_creators`, `lookup_posts`, `search_creator_marketplace`, `start_business_discovery` |
| Save a run's results | `append_insights`, `append_calibration`, `report_checkpoint` |

Organization and member tools are on the separate Aspire Atlas Organization Admin connector,
which scheduled runs never use: leave its permissions as they are.

**When to show it.** The plugin can't tell whether the user has already set it, so show it only
where it matters, never as a standing reminder:

- **First run.** With the starter page, when Phase 2 + 3 step 5 publishes it (an unconfigured
  organization, someone present). Show the block below after the page's link and carry on; it is
  not a question and never blocks a phase.
- **Before a scheduled task is created.** With the question that approves it: a flow's own
  schedule confirmation (readouts, market signal, creator discovery, the orchestrator's hourly
  task, an applicant review's screening schedule), or the setup answer that is the standing approval for the tasks a flow creates later
  (the program's P9, the content library's P9, a CAS campaign's C6, the orchestrator's X6). The
  approving option names the setting, for example "Create it (the scheduled-run tools are
  allowed)", or "Create them (…)" for more than one task. Keep the flow's own decline option
  ("Not now"); the block already shows the steps, so no extra option repeats them.
- Never in an unattended or scheduled run. An unattended run never asks.

**What to say** (the Claude app and Cowork). Name the tools by the groups in **Allowed for
scheduled runs**, and link this file's table for the tool names:

```
Scheduled runs need a few Aspire Atlas tools allowed ahead of time, because nobody is there to
approve them. Only these, nothing else:

1. Open Settings, then Connectors, then Aspire Atlas, then tool permissions.
2. Set these to Always allow: the read tools (organization, profiles, channels, creators,
   posts, insights, campaigns, ads, shops, dashboards), the creator and post lookups and
   discovery, and the three that save a run's results (append_insights, append_calibration,
   report_checkpoint). The full list of tool names is in the plugin's connect reference, 1.6.
3. Leave every other Atlas tool on Needs approval.

If you can't change it (on a Team or Enterprise plan your workspace admin may set connector
permissions), ask your Claude workspace admin. Without it, a scheduled run stops at its first
Atlas step and waits for an approval nobody is there to give. Saves to Atlas still follow the
plugin's rules: you confirm them in chat, or in the setup you approved for a scheduled run.
```

**Other connectors a scheduled run uses.** Allow only the tools the run calls, never the whole
connector, and add these lines to the block for each connector the schedule routes to:

- **Slack:** Always allow posting a message and reading channels. Everything else stays on Needs
  approval.
- **Email (Gmail or Outlook):** Always allow reading and creating drafts. Sending stays on Needs
  approval, with one exception: a readout routed to email sends it, so that schedule needs
  sending allowed. When a program also reads creator replies in the same mailbox (outreach, the
  orchestrator), offer Slack for the readout instead, so sending can stay held back. Delete
  always stays on Needs approval.
- **Meta Ads:** Always allow its read tools only. Anything that creates, changes, pauses, or
  spends on ads stays on Needs approval.
- **Store (Shopify or another store connection):** Always allow its read tools only (orders,
  products, stock, sales). Creating or changing discount codes, orders, products, or stock stays
  on Needs approval; those writes happen only in a session, after their own confirmation.

**In Claude Code**, replace the steps with: run `/permissions` and add one Allow rule per tool in
**Allowed for scheduled runs**, under the prefix recorded in 1.5 (most installs show
`mcp__Aspire_Atlas__`; clients that namespace plugin servers show
`mcp__plugin_aspire_Aspire_Atlas__`), for example `mcp__Aspire_Atlas__get_status`. Never add a
server-wide rule. Tell the user to copy the prefix their own Atlas tools show in `/permissions` or
`/mcp`, never to guess it. Save the rules to user settings so every project gets them. For another
connector, add Allow rules for the individual tools above, never a server-wide rule.

Allowing the tools doesn't change what this plugin may write. The skill and every agent still
confirm each Atlas write with `AskUserQuestion` when someone is present, and unattended runs
write only what their setup or an Editor already approved.
