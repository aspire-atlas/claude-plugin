---
name: UGC creator pick
owner: 23-ugc-commissioner
---

# UGC creator pick

## What it does

Picks program creators whose own posts show they can make the missing asset, and found creators
24 Organic to Ads handed over: creators whose post the brand found and ran, or could run, who have
no deal with the brand yet.

## Inputs

- From brand memory: the roster (stage Agreed or later, not Dropped, Declined or Paused, not a
  `creator:*` reject), deliverables from the last 90 days, the creators' library assets, and saved
  creator rejects, and 25 Partnership Ads Launcher's `ad-learning` findings, for which creators'
  ads won for the brand.
- From the launch message: the gaps, and any found creators 24 handed over, each with the post,
  its hook score and its path. Until 24's spec names that hand-off, the person names them.

## Output

At most two creators per gap and one request per creator per run, each with the post that shows they
can make it, their delivery record, and their median ad readiness. An ambassador whose monthly posts
could cover the asset is raised as a your-call question: inside the deal, or a paid extra. A found
creator whose post reached Winning in 25's `ad-learning`, or ranks in the top quarter of 24's found
list, and who has no offer from the brand, no saved reject and a route, goes first for the gap that
post shows. The request is an invitation to the program: once the person approves it, the creator
joins the roster at Approved with `source` `found` (a value the build adds to the roster's `source`
in `program.md`). From Approved a found creator follows the program's usual path: 13 Outreach and
Brief reaches them and 14 Negotiator agrees the deal, which sets the pay. Once they reach Agreed
they are on the roster this skill reads, and the next run picks them for the gap their post showed.
23 never sets pay for a found creator before 14's deal does.

## Callable

Never user-callable. Only the agent that owns it, or every agent for a shared or universal skill,
runs it.
