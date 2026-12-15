---
name: Criteria evidence per candidate
owner: 05-creator-search
---

# Criteria evidence per candidate

## What it does

Checks each candidate against the saved criteria and shows the evidence for each one: met, not met, or no data, with the field or post behind it. It gives no score, rank, or call.

## Inputs

- From brand memory: the campaign criteria, saved competitors and red lines, the team's saved
  decisions on single creators, and the saved rate card for the fee estimate.
- From the launch message: the brand profile and the campaign; for a creator ad campaign, the
  lane and its criteria.

## Output

Per candidate: each saved criterion as met, not met, or no data, with the field or post behind
it and its source. A criterion Atlas holds nothing for is "no data", never a miss. Each post that
hits a red line or names a competitor is listed as a fact with its link; nothing is added up,
weighted, or turned into a score. An estimated fee range comes from the fee calculator when it
gives one. Undecided candidates are checked again every run before new ones are added. The
candidates are listed in the order the person picks, never by a computed fit.

## Callable

Never user-callable. Only the agent that owns it, or every agent for a shared or universal skill,
runs it.
