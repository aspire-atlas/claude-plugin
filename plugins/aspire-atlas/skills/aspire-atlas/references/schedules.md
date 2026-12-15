# Schedules

How a flow sets up its scheduled tasks, and the Atlas tools those tasks need allowed. Only
**Reports** and **Listening** are scheduled. A bold section name is another part of this skill
(`SKILL.md`, **Sections**).

## Contents

- [1. Creating the tasks](#1-creating-the-tasks)
- [2. The prompts](#2-the-prompts)
- [3. Tools a scheduled run needs](#3-tools-a-scheduled-run-needs)

## 1. Creating the tasks

1. Setup must be saved first (**Reports**, Setup; **Listening**, Market signal setup).
2. Read the times and timezone from the cadence record (`policy:readout-cadence` or
   `marketsignal:cadence`) and write the cron in that timezone with the `CRON_TZ={IANA timezone}`
   prefix (daily `M H * * *`, weekly `M H * * D`, 0 is Sunday), so the time follows daylight
   saving. Where the scheduled-task tool takes UTC only, convert (shift the weekday when the
   conversion crosses midnight) and tell the user the time moves an hour when daylight saving
   changes.
3. Use the session's scheduled-task tools (in the Claude app and Cowork, `create_trigger`; load it
   with `ToolSearch`). Never local cron: it dies with the session. With no scheduled-task tool, give
   the steps in **2** for the user to create the task by hand, and stop.
4. List the existing tasks first. A task with the same name is updated in place, never doubled.
5. Show the block in **3**, then confirm with one `AskUserQuestion` naming each task, its local
   time and its destinations: "Create {n} scheduled task(s)?" Create them (the scheduled-run tools
   are allowed) (Recommended) / Not now. Create only on the first option.
6. Say once: the tasks run in fresh sessions, so Aspire Atlas (and Slack or email when routed) must
   be on for scheduled tasks; each can be paused or edited from the scheduled tasks list.

## 2. The prompts

Names: "Atlas daily insights report: {brand}", "Atlas weekly insights report: {brand}", "Atlas
market signal: {brand}". `{brand}` is the profile's exact Atlas name, so the run finds it. A prompt
never states a date: the run reads it from the shell clock.

```
/aspire-atlas report daily. Run the Atlas daily insights report for {brand} (handles: {@handle on instagram}).
Find {brand}'s Atlas profile by its exact name across your organizations and use its saved report
setup. Do not ask questions. If no profile or more than one has that name, setup is incomplete, or
Atlas needs a fresh sign in, publish the setup-needed page and stop. Deliver only to the saved
destinations.
```

The weekly prompt is the same with `report weekly` and "weekly insights report". The market
signal's starts `/aspire-atlas listen weekly.`, says "use its saved market signal setup", and adds
"Do not start any discovery."

## 3. Tools a scheduled run needs

A scheduled run has nobody to approve a tool call, so an Atlas tool still set to ask stops the run
at that call. Each connector tool has its own permission: allow only the tools below, never every
action of the task, and leave every other Atlas tool on Needs approval. In a chat nothing needs
allowing ahead; approve each prompt as it comes.

| Group | Tools |
| ----- | ----- |
| Find the brand | `get_status`, `list_my_profiles`, `list_channels`, `mint_run_id` |
| Read brand memory | `get_brand_context`, `search_calibrations`, `get_brand_theme` |
| Read posts, accounts and findings | `search_posts`, `search_creators`, `search_insights`, `list_post_search_fields`, `list_hashtag_posts` |
| Save the run's findings | `append_insights` |

Say it like this, with the setup confirmation:

```
Scheduled reports need a few Aspire Atlas tools allowed ahead of time, because nobody is there to
approve them. Only these, nothing else:

1. Open Settings, then Connectors, then Aspire Atlas, then tool permissions.
2. Set these to Always allow: get_status, list_my_profiles, list_channels, mint_run_id,
   get_brand_context, search_calibrations, get_brand_theme, search_posts, search_creators,
   search_insights, list_post_search_fields, list_hashtag_posts, append_insights.
3. Leave every other Atlas tool on Needs approval.

On a Team or Enterprise plan your workspace admin may set connector permissions. Without these,
a scheduled run stops at its first Atlas step and waits.
```

- **Claude Code:** in `/permissions`, add one Allow rule per tool above under the prefix the user's
  own Atlas tools show in `/permissions` or `/mcp` (for example
  `mcp__plugin_aspire-atlas_Aspire_Atlas__get_status`), saved to user settings. Never a server-wide
  rule, and never guess the prefix.
- **Slack:** allow posting a message only. **Email:** allow creating drafts, and sending only when
  reports are routed to email. Delete and every other tool stay on Needs approval.

Allowing these tools changes nothing about what the plugin may write: a run with someone present
still confirms each Atlas write, and a scheduled run writes only what its saved setup approved.
