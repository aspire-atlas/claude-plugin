---
name: Enrollment terms by tier
owner: 19-affiliate-program
---

# Enrollment terms by tier

## What it does

Shows each affiliate's figures beside the program's saved affiliate terms: which tier thresholds they meet, and the commission and code discount each tier carries. The person sets the tier.

## Inputs

- From brand memory: `program:{slug}-terms` for the tiers.
- From brand memory: each creator's newest `roster` and `terms` findings.
- From the launch message: named creators, or every affiliate and hybrid creator.

## Output

Per creator: the thresholds their figures meet, the commission and discount those tiers carry, and the source ("program terms"), with the tier the person chose once they choose it. Anything outside the terms comes back as a question for the person.

## Callable

Never user-callable. Only Affiliate Program runs it.
