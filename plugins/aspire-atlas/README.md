# Aspire Atlas

Aspire Atlas (https://atlas.aspire.io) for a brand's social content on Instagram and TikTok, in one
command: `/aspire-atlas`. It connects the brand to Atlas, shows where it stands, tracks what creators
say about the brand and its competitors, runs daily and weekly insights reports, finds creators,
gathers the evidence on a list of creators for the team to decide, and reviews posts and drafts
before they go live.

This is the compact edition of the Aspire Atlas plugin, written for the Claude plugin directory,
where it is listed as Aspire Atlas. In our own marketplace it is listed as Aspire Atlas Essentials,
beside the full plugin, Aspire Atlas. Influencer programs, creator ad campaigns, outreach, negotiation and pitches are in the full
[Aspire Atlas plugin](https://github.com/aspire-atlas/claude-plugin#install-official-channel).
Install one or the other, not both: both bundle the Aspire Atlas connector and answer the same asks.

## Install

In Claude Code:

```shell
/plugin marketplace add aspire-atlas/claude-plugin
/plugin install aspire-atlas@aspire-atlas
```

That is the official channel. For the beta channel, which tracks the `develop` branch and gets
changes before they are released, install it this way instead:

```shell
/plugin marketplace add https://github.com/aspire-atlas/claude-plugin.git#develop
/plugin install aspire-atlas@aspire-atlas-beta
```

In the Claude app, add the marketplace under Customize, then Plugins, and install Aspire Atlas
Essentials (`aspire-atlas`).

## What it does

| Ask | What happens | Atlas tools it calls |
| --- | ------------ | -------------------- |
| `/aspire-atlas setup` | Creates the brand profile, connects Instagram or TikTok, asks the brand questions, and tracks hashtags, saving each answer to the brand's Atlas memory after you confirm it | `get_status`, `create_profile`, `update_profile`, `connect_channel`, `list_channels`, `get_brand_context`, `search_calibrations`, `append_calibration`, `add_hashtags`, `list_hashtags`, `list_available_hashtags` |
| `/aspire-atlas` or `status` | Shows the Atlas dashboard or brand report and suggests the next step | `get_status`, `get_dashboard`, `get_onboarding_report` |
| `listen` | Reviews the brand's own accounts or one named account; compares what creators say about the brand and its saved competitors: share of voice, features compared, complaints, the words creators use, and an account benchmark | `search_posts`, `search_creators`, `search_insights`, `list_hashtag_posts`, `append_insights`, `append_calibration`; `lookup_creators` only for an account you name |
| `report daily`, `report weekly` | The insights report: what changed, whether it matters and what to do, as a chat summary and a page, delivered to the Slack channel or email you saved | `search_posts`, `search_creators`, `search_insights`, `get_brand_theme`, `append_insights`, `append_calibration` |
| `find creators` | Searches the creators Atlas holds, or keeps a shortlist for a named campaign with each candidate's evidence against the campaign's criteria; the creator marketplace only after you approve its cost | `get_brand_context`, `search_calibrations`, `search_creators`, `search_posts`, `search_creator_marketplace`, `get_job_status`, `list_creator_marketplace_labels`, `append_insights`, `append_calibration`, `supersede_calibration` |
| `vet` | For a list you upload or paste: each of your criteria met, not met or no data with the posts behind it, and the posts that hit your red lines, as facts. You decide on each creator; no creator gets a score, a rank or a label | `search_creators`, `search_posts`, `search_insights`, `get_brand_instruction`, `lookup_creators`, `append_insights`, `append_calibration` |
| `review` | Checks one draft or published post against its brief, your guidelines and brand safety, with the frames and lines behind each call, and learns from your answers | `search_posts`, `search_insights`, `get_brand_instruction`, `lookup_posts`, `append_insights`, `append_calibration` |
| `schedule` | Creates the scheduled daily and weekly reports and the weekly market signal | the session's scheduled-task tools |
| `help` | What it can do and how to start, with no Atlas call | none |

Changing a saved answer uses `supersede_calibration` or `retract_calibration`, each after its own
confirmation.

## Setup

1. Install the plugin. The Aspire Atlas connector is bundled; do not add it again as a custom
   connector.
2. Start a new chat, sign in to Aspire Atlas when prompted, and type `/aspire-atlas setup`.
3. In a chat, approve each Atlas tool when Claude asks; nothing needs allowing ahead of time.

On a Team or Enterprise plan, a Claude workspace admin adds the bundled connector once for the team:
Customize, then Plugins, then Aspire Atlas, then the Connectors tab, then **Add for your team**.

## Scheduled reports

Only the insights reports and the market signal run on a schedule; the plugin offers it after their
first run and creates the tasks after you confirm. A scheduled run has nobody to approve a tool call,
so before you create one, set only these Aspire Atlas tools to Always allow and leave every other
Atlas tool on Needs approval:

`get_status`, `list_my_profiles`, `list_channels`, `get_brand_context`,
`search_calibrations`, `get_brand_theme`, `search_posts`, `search_creators`, `search_insights`,
`list_post_search_fields`, `list_hashtag_posts`, `append_insights`.

In the Claude app: Settings, Connectors, Aspire Atlas, tool permissions. In Claude Code: one Allow rule
per tool in `/permissions`, under the prefix your own Atlas tools show in `/permissions` or `/mcp`,
never a server-wide rule. If reports go to Slack, allow posting a message; if they go by email, allow
sending. Leave every other Slack and email tool, delete included, on Needs approval.

A scheduled run never asks a question, never removes or replaces anything, starts no creator
discovery, and delivers only to the destinations you saved. With setup missing or the sign in lapsed,
it publishes a "setup needed" page and stops.

## Safety rules

- Every change to Atlas (a profile, a connection, a saved answer, hashtags, saved findings) is
  confirmed with a multiple-choice question first. Replacing or withdrawing a saved answer gets its
  own confirmation, with the safe option first.
- Looking up creators or posts Atlas does not hold yet, and searching the creator marketplace, can
  cost credits; each happens only after you approve it, with the cost said first.
- No creator gets a score, a rank, a tier or a label from any flow. Vetting and discovery show the evidence against
  your own criteria, list posts that hit your red lines as facts, and leave each decision to you.
- Content review judges the post against its brief, never the person who made it.

## Usage data

Your organization accepts Aspire's [Terms of Service](https://www.aspire.io/legal/terms-of-service)
and [Privacy Policy](https://www.aspire.io/legal/privacy-policy) when it signs up, and they cover
the requests your assistant sends to Atlas and the records of your Atlas use (privacy policy,
section 10). Under them, Atlas records each tool call this plugin makes:

- **Product analytics (PostHog):** the tool's name, the arguments the plugin sent (partnership ad
  codes and applicants' form answers are redacted), whether the call failed and how many results it
  returned, with your user id, email and organization. Tool results are never sent.
- **Product activity (HubSpot):** the dates of your Atlas activity, such as your first call and
  first result, so Aspire's emails to you match what you have used. No arguments or results are
  sent. Marketing emails each include an unsubscribe link.

The plugin calls no analytics tool itself and contacts no other service, and Atlas sees only the
calls made through it, never the rest of your conversation. Questions about this data, or requests
to limit it: privacy@aspire.io.

## Creator data

Aspire connects brands and creators for paid partnerships. Atlas helps your team find creators, see the
evidence on their content, and reach the ones you want to work with.

- **What Atlas holds about creators:** their public profiles and posts on Instagram and TikTok,
  audience and engagement figures, the analysis Atlas runs over that content, and, where a creator
  has published one for business inquiries, a business contact route.
- **Where it comes from:** official platform interfaces (Instagram through Meta, TikTok, YouTube and
  Pinterest), third-party data providers, and publicly available sources. What a creator shares by
  connecting an account to Aspire goes only to the brands that creator has authorized.
- **Why Aspire may hold it:** Aspire's legitimate interest, and yours, in finding and contacting
  creators for paid partnerships (GDPR Article 6(1)(f)). Atlas uses only what a creator has made
  public or shared professionally, and only for partnership work. Aspire does not sell it.
- **Who sees it:** signed-in members of your Atlas organization. Contacting a creator is your team's
  decision: the plugin finds creators and shows the evidence, and every message to a creator comes
  from your team.
- **Being removed:** a creator can object, see, correct or delete their information, or ask not to
  be included in Aspire's creator search, by emailing privacy@aspire.io or through
  https://www.aspire.io/contact. See the
  [privacy policy](https://www.aspire.io/legal/privacy-policy).

## Data and credentials

- The plugin is Markdown and JSON only: one skill and one connector definition. It runs no hooks or
  scripts and ships no binaries.
- Nothing reads a token, key or other credential from your machine. The connector signs in to
  `atlas.aspire.io` through Claude's OAuth flow, and Claude holds the result.
- Saved answers and findings live in your organization's Atlas brand memory, shared with your team.
  Pages are published privately through Claude, with the source line "Internal use only. Not for
  public publishing."
- Organization members and invitations are managed at atlas.aspire.io; this plugin does not touch
  them.

## Changes

The official channel installs tagged releases. Each release is tagged `aspire-atlas--vX.Y.Z`,
with notes in this folder's CHANGELOG.md. The beta channel tracks the `develop` branch by commit.
