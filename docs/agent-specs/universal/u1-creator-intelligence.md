---
name: Creator intelligence
owner: universal
code: U1
---

# U1 Creator intelligence

## What it does

Answers who these creators are, how they measure against the saved criteria, and whether their posts drive action, with the evidence and no call on the creator.

## Inputs

- From brand memory: the saved criteria (vetting criteria, a campaign's brief and criteria, or a creator ad lane), `brand:summary` and the goal, and the team's saved notes and earlier vetting and discovery findings on the creator.
- From Atlas: the creator's account fields and demographics, and their recent posts (the last 90 days, or 180 when there are fewer than 5; up to 100 for a full profile).
- From the launch message: the handle or list, and the reader.

## Output

For each creator: each saved criterion as met, not met, or no data, naming the field or post behind it and its source, with nothing weighted, added up, or scored. A criterion Atlas holds nothing for is "no data", never a miss, and an account with no recent posts says so as a fact. Beside the criteria: the audience panel (gender, age bands, top locations), median engagement and view rates, cadence, the posts with the most and the fewest views, the post to cite to the creator, each post that hits a brand red line with its link, and the paid track record (past paid partners and partnership readiness) as figures. In a program it also returns engagement lift against the creator's own baseline, judged only with 2 or more program posts and 5 or more of their own posts.

## Callable

Never user-callable. Agents that list U1 under **Universal skills used** run it, and it is never
counted in an agent's own skills.
