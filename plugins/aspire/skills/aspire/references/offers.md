# Offers other flows make

Read at the moments SKILL.md's **Offers** lists: the theme and fee calculator offers at the end
of Phase 5 and before or after the flows named below, and the quality review offer when a page
is published.

## Theme offer (**Theme**, Offers)

Offer the theme at most once per session. Never offer it when `get_brand_theme`
returns any `source` but `default` for the brand (it already has a look; without the tool,
when the brand's `theme:brand-{profileId}` or the organization's `theme:brand` is in the
calibrations read), when the
brand's `decline:theme-{profileId}` or the organization's `decline:theme` exists, when the user
is already running the theme, or in an unattended run.
Agents never offer it.

- At the end of Phase 5, before Phase 6.
- Before the first page-producing flow the user starts in a session: the creator brief,
  creator discovery, a content review, a readout, or a page the user asked for under **Visual
  output**.

Ask with `AskUserQuestion`: "Put Atlas's pages in {brand}'s colors? It takes about two
minutes." Options: "Set it up now (Recommended)", "Not now", "Don't ask again". "Not now" goes
on with the Aspire default. "Don't ask again" writes the brand's `decline:theme-{profileId}`
record (**Theme**, **The record**), and the answer counts as its confirmation, as with Phase 5
declines. It declines the offer for this brand only.

## Fee calculator offer (**Fee calculator**, Offers)

Offer the fee calculator at most once per session. Never offer it when `fees:rate-card` or
`decline:fees` exists, when the user is already running it, or in an unattended run. Agents
never offer it.

- At the end of Phase 5, after the theme offer, before Phase 6.
- The first time in a session a flow shows the user a creator fee from the Aspire recommended
  rates: after that flow's reply, not before it.

Ask with `AskUserQuestion`: "Set {brand}'s creator rates? Fees on creator profiles, briefs,
shortlists and outreach will use them. It takes about two minutes." Options: "Set them up now
(Recommended)", "Later", "Don't ask again". "Later" goes on with Aspire's recommended rates.
"Don't ask again" writes the `decline:fees` record, and the answer counts as its confirmation,
as with Phase 5 declines.

## Quality review offer (**Quality review**, The offer)

When an agent's page or a main-thread page (not a sample, review, audit, guide, or "setup needed"
card) is published, ask "Run a quality review on {page title} before you share it?" once per page
per session, after the flow's own questions and with the decision audit offer in the same call
(**11.3**). Never in an unattended run.

## Decision audit offer (**Decision audit**, The offer)

When an agent's real work (never a sample) ends in a published page (a deck, a brief, a shortlist, a
review, a readout, a profile), and after the flow's own follow-up questions, ask once, as the second
question in the quality review offer's call when that offer is made (**Quality review**, The offer), with
`AskUserQuestion`, header "Audit": "Would you like an audit of the decisions and tools behind
{page title}?" Options: "Build the audit page (Recommended)" / "Not now". Ask again after a later
revision or export of the same work only if the user built an audit for it; then the update
option is "Update the audit page". Never ask in an unattended run; scheduled runs keep no log. Never
offer an audit of a quality review's own page.
