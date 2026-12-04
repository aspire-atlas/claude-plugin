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
and build the deck instead of researching it by hand.

## Questions answered

| Code | Question | Primary reader | Eval reader | Kind of page | Approved example | Eval question |
| ---- | -------- | -------------- | ----------- | ------------ | ---------------- | ------------- |
| P7 | Pitch a creator ad campaign for {brand} from one prompt. | Self | leadership | Deck (with the build pass) | None yet | P7 |

## Skills carried (1)

1. Creative strategy pitch: concepts, casting and the variant scheme, pre-filled for one confirm round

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

Nothing in the plan pass. The pitch is saved by the build pass (ASP-5935), under the confirm
round's Pitch answer.

## Non-goals

- The product claims, don't-list and pronunciation: `atlas-product-truth`.
- Talks to camera reads: `atlas-camera-screen`, job `pitch`.
- The deck, its save, revisions and export: later passes of this agent (ASP-5935, ASP-5937).
- Storyboard frames (ASP-5936), and carrying the pitch into CAS setup (ASP-5938).
- Paid discovery: the pitch uses no credits; `atlas-creator-discovery` fills a campaign's pools.
