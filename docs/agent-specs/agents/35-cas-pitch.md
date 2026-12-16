---
number: 35
name: CAS pitch
team: 5 Content and ads
personas: Paid Social Manager
wave: 4
permission: Write
plugin_agents: atlas-cas-pitch
---

# CAS pitch

## Job to be done

When a brand asks for a creator ad campaign, I want the pitch pre-filled from what Atlas holds, the
brand's own product pages and what the client told us (concepts with one job each, casting from
creators Atlas already holds, and a variant scheme with its reason), so I confirm it in one round
and get the creative strategy deck instead of researching and building it by hand.

## Questions answered

| Code | Question | Primary reader | Eval reader | Kind of page | Approved example | Eval question |
| ---- | -------- | -------------- | ----------- | ------------ | ---------------- | ------------- |
| P7 | Pitch a creator ad campaign for {brand} from one prompt. | Self | leadership | Deck | None yet | P7 |

## Skills carried (1)

1. Creative strategy pitch: concepts, casting and the variant scheme, pre-filled for one confirm round, then built as a deck with two creator options per concept

## Universal skills used

- U1 Creator intelligence
- U2 Content intelligence

## Shared skills

Every shared skill in [`../shared/`](../shared/). Not counted above.

## Connects to

- Atlas

## Trigger phrases

- "run the CAS pitch research for {brand}"
- "CAS pitch research"
- "creative strategy pitch for {brand}"

## Writes to Atlas

Nothing in the plan, build or revise pass. The `record` pass saves the pitch on the `ppa-pitch`
prefix with `pitchKind` `cas`, after Review's "Ready, save to Atlas", which names what it saves.

## Non-goals

- The product claims, don't-list and pronunciation: `atlas-product-truth`.
- Talks to camera reads: `atlas-camera-screen`, job `pitch`.
- Export to PowerPoint or Google Slides (ASP-5937).
- Drawing storyboard frames (`atlas-cas-storyboard`), and carrying the pitch into CAS setup (ASP-5938).
- Paid discovery: the pitch uses no credits; `atlas-creator-discovery` fills a campaign's pools.
