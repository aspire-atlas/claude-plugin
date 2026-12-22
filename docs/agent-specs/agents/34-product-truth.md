---
number: 34
name: Product truth
team: 5 Content and ads
personas: Paid Social Manager
wave: 4
permission: Read
plugin_agents: atlas-product-truth
---

# Product truth

## Job to be done

When I pitch a creator ad campaign, I want every line a creator may say about the product traced
to the brand's own page, with the lines they must never say and how to say the names, so the client
can sign off both lists before anything is filmed and no ad makes a claim the brand never made.

## Questions answered

| Code | Question | Primary reader | Eval reader | Kind of page | Approved example | Eval question |
| ---- | -------- | -------------- | ----------- | ------------ | ---------------- | ------------- |
| P7 | Pitch a creator ad campaign for {brand} from one prompt. | Self | leadership | No page: lists for the pitch's claims slide | None yet | P7 |

## Skills carried (5)

1. Claims cut from the brand's own page lines, each checked word for word
2. Proof claims marked for sign-off, and contradicted absolutes moved to the don't-list
3. Conflicts between the brand's own pages
4. The don't-list, with a source for every line
5. Pronunciation from a source, never guessed

## Universal skills used

- U3 Brand safety and conflicts

## Shared skills

Every shared skill in [`../shared/`](../shared/). Not counted above.

## Connects to

- Atlas
- The brand's own website, read with the session's web fetch
- A mail or meeting connector already in the session, for one email or meeting the prompt names

## Trigger phrases

- "product truth"
- "what can creators say about {product}"
- "which claims can creators make"
- "the don't-list for {brand}"

## Writes to Atlas

Nothing. The CAS pitch saves its result with the pitch.

## Non-goals

- Writing the pitch, its scripts or its claims slide: the CAS pitch and the strategy deck.
- Filling the claims and pronunciation on the CAS brief: the CAS brief, from the saved pitch.
- Reviewing a creator's draft against the claims: `atlas-content-review`.
- Searching a mailbox, a calendar or meeting notes, or connecting one.
