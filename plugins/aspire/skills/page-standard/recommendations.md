# Recommendations: what each one costs, and both readings of a two-sided effect

Step 3c of the build loop in `SKILL.md` (section 4) and the storyline's bullets (`storyline.md`)
point here. Two rules, both from a real affiliate report and a real competitive read. "Raise
commission 5 points" gave the person who holds the budget nothing to budget for. A finding that
could have helped or hurt the brand was written up as a win, which sent the team after the wrong
response.

## Contents

- [What a recommendation costs](#what-a-recommendation-costs)
- [A two-sided effect is a trend to watch](#a-two-sided-effect-is-a-trend-to-watch)
- [Markup the script reads (R5)](#markup-the-script-reads-r5)
- [What is judged](#what-is-judged)
- [In the result](#in-the-result)

## What a recommendation costs

A recommendation is anything the page asks its reader to do or approve: every decision (part 5),
every next step (part 4), and every recommendation a flow lists in a section of its own (a
your-call card, a renewal row, a positioning move). Each one ends with a cost line. Write the cost
line as you write the recommendation, from figures this run read.

| What it costs | `data-cost` | The cost line holds | Example |
| ------------- | ----------- | ------------------- | ------- |
| Money, once | `money` | The amount with its currency, and the arithmetic behind it in the same line | "Cost: about USD 1,320: 11 kits at USD 120 each (estimate, from the catalog's unit cost)." |
| Money, again and again: a promotion, a raise, a recurring deal | `money`, with `data-cost-period="month"` | The cost per month, worked from the last period's figures, the word "estimate", and what it is based on. A fee the saved terms set says "fixed" and names the terms instead: "Cost: USD 800 a month, fixed by the program's ambassador terms." | "Cost: +5 points on USD 3,240 a month is about USD 162 a month (estimate, from October's revenue)." |
| Time only | `none` | "No spend" | "Cost: no spend, time only." |
| Money the run cannot work out | `unpriced` | "Cannot be priced", the figure that is missing, and who has it | "Cannot be priced: the kit's unit cost is missing, and the operations lead has it." |
| Money the flow keeps out of the page (`SKILL.md`, section 1, **Money stays where the flow keeps it**) | `team` | "Cost: in the team view", with the amount and its arithmetic in the team view | "Cost: in the team view." |
| Nothing to the brand: a step the outside reader takes themselves, on a page shared outside the team | `reader` | No cost line | "Reply by Nov 12 to accept." on a terms summary shared with a creator |

- **Every figure in a cost line is one the run read:** a fee from the fee calculator or the
  program's saved terms, revenue from the store or the export, a unit cost from the catalog. Never
  price from a typical rate. With a figure missing, the recommendation is `unpriced`.
- **A recurring cost is an estimate, and says so.** It uses the last closed period ("from
  October's revenue"), never a forecast, and a partial month is named as partial.
- **Costs keep their currency.** Never add amounts across currencies and never convert one. A
  recommendation with costs in two currencies shows one amount for each.
- **A recommendation that covers several creators or items** shows the total and its parts: "about
  USD 293 a month (USD 162 plus USD 131)".
- **A headline that names a recommendation that spends money** carries the cost with it: "Invite
  two affiliates to Tier 3 for about USD 293 a month".
- **A step that only waits or watches** costs no money, and says "No spend" like any other.
- **On a page shared outside the team** (the shared audience line), a step the reader does
  themselves is marked `reader` and shows no cost line: a creator's page never shows the brand's
  costs or points at the team view. What the page asks a client to approve or pay for is still a
  recommendation with its cost, so a decision is never `reader`.
- **In a storyline bullet and in chat,** a recommendation carries its cost in the same sentence.

Good: "Decide whether to move @creator_a from 10% to 15%: USD 3,240 in October, over the USD 2,500
a month your terms set for 15%. Cost: +5 points on USD 3,240 a month is about USD 162 a month
(estimate, from October's revenue)." A change for a named person is the reader's decision, shown
with the evidence against the brand's own terms, never the agent's call.

Bad: "Raise commission 5 points for the top affiliates." It names no amount, no period, and no
basis, so nobody can approve it against a budget.

## A two-sided effect is a trend to watch

When a finding could plausibly help or hurt the brand, and the run's data cannot tell which, the
page takes no side. Ask of every insight before it is written as a win or a risk: is there a
reading of the same numbers that points the other way? When there is, the insight becomes a trend
to watch (`blocks.md`, 3.23):

1. **The label "Trend to watch"** and the finding with its numbers.
2. **Both readings, one line each:** what it means if it helps, and what it means if it hurts.
3. **One to three signals that would settle it.** Each names what to look for, where Atlas would
   see it (a report, a section of a page, a count the next run makes), and the date it would show
   by.
4. **Its only next step is to watch those signals.** A trend to watch is never a decision, asks
   for no approval, and recommends no spend. When a signal settles it, the next run writes the
   finding as an insight with its "So:" line.

A trend to watch counts as one of the page's three insights. A finding with one plausible reading
is an insight, not a trend: never use the label to avoid a conclusion the data supports.

Good: "Trend to watch: creators call the starter kit 'the cheap one' in 14 of 61 posts. If it
helps: the low price is why new buyers try the kit first. If it hurts: 'cheap' becomes what people
say about the whole brand. Watch: comments that mention quality, in the weekly report's comment
themes, by Nov 25."

Bad: "Creators love the low price: lean into 'the cheap one' in the next brief." One reading,
taken before any signal, with spend behind it.

## Markup the script reads (R5)

The markup is on the blocks agents build from (`blocks.md`): the decisions block (3.5), the next
steps table (3.6), and the trend to watch block (3.23). `SKILL.md`, section 5, shows a decision and
a next step.

- A next step is each list item, or each table row with a `td`; a table's heading cells are
  `th`. When the section has neither, each block directly inside it is a step, headings aside. A
  section with nothing to do says "No next steps".
- `data-recommend` goes on the element that holds the whole recommendation: the decision, the
  list item or table row of a next step, or a flow's own recommendation card. `data-cost-line`
  goes on the element that shows the cost, inside it. In a next steps table the row carries
  `data-recommend` and the Cost cell `data-cost-line`.
- A recurring cost adds `data-cost-period="month"`; a one-time cost carries no period. An
  `unpriced` recommendation adds `data-cost-missing` (the figure) and `data-cost-holder` (who has
  it), both shown in its cost line.
- A trend to watch is `data-trend`, with `data-reading="helps"` and `data-reading="hurts"`, and
  each `data-signal` with its `data-where` and its `data-by` date, both shown.
- When R5 fails, the script's problems name each element and what it lacks. Fix what they name.
- A page with no decision, no next steps section, and nothing marked gets R5 `unmarked`: read it
  for a recommendation. R5 is never N/A through `data-na`.

## What is judged

The script reads only the cost line's shape. Judge the rest by reading, as part of R5:

- Whether the arithmetic is on the line and is right, and whether its figures are ones the run
  read.
- Whether a recommendation marked `none` really spends nothing. A raise, a promotion, a paid
  usage request, a product send, and a move to another kind of deal all change what the brand pays.
- Whether amounts in different currencies were added or converted.
- A recommendation the markup missed: read the headline, each insight's "So:" line, and every
  flow section for "raise", "promote", "pay", "renew", "invite", "boost", and "move to".
- Whether an insight written as a win or a risk has a second plausible reading, and so should be a
  trend to watch; and whether a trend's two readings really point in opposite directions.

## In the result

Each entry of the result's `openItems` carries the recommendation's cost as the page shows it, and
a trend to watch is one of them. The fields are set in
`${CLAUDE_PLUGIN_ROOT}/skills/aspire/references/orchestration.md`, **6**.
