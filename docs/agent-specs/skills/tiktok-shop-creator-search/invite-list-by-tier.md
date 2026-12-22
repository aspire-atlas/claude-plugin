---
name: Invite list by tier
owner: 10-tiktok-shop-creator-search
---

# Invite list by tier

## What it does

Lists the creators beside the program's saved commission tiers their Shop figures meet, and the targeted or open invite each tier's terms allow; the person picks who to invite.

## Inputs

- From brand memory: `program:{slug}-terms` for commission by tier, when saved.
- From the launch message: how many creators to invite.

## Output

The Shortlist page's tier table, with each creator's Shop figures, the saved thresholds they meet, and sample rate, in the order the person picks. It is handed to TikTok Shop Campaigns (21) as the `invite-list` block. It proposes no commission of its own.

## Callable

Never user-callable. Only TikTok Shop Creator Search runs it.
