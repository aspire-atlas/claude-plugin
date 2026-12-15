---
name: Group by criteria
owner: 07-creator-list-review
---

# Group by criteria

## What it does

Groups the vetted list by the team's own decisions and the criteria's audiences, in a neutral order the person picks, and numbers the whole page.

## Inputs

- From brand memory: the team's saved decisions, and the criteria's audiences and how many
  creators each needs when the criteria name them.
- From the launch message: the criteria source, the reader lens, and the order the person picked
  (name, follower count, or date added).

## Output

Groups numbered from 1 across the whole page, since those numbers are what the person replies
with: creators the team has decided on, by the decision they recorded, then undecided creators.
Inside a group, creators follow the order the person picked, never a computed score. When the
criteria name audiences, a group is split by audience with a subtotal, and an audience short of
its need names the open slot. Creators Atlas holds too little on are listed as "Not enough data",
one row each with the reason.

## Callable

Never user-callable. Only the agent that owns it, or every agent for a shared or universal skill,
runs it.
