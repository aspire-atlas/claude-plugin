# Changelog

Official releases of Aspire Atlas Essentials (`aspire-atlas`), the compact edition of Aspire Atlas listed in the Claude plugin directory. Format follows [Keep a Changelog](https://keepachangelog.com/en/1.1.0/); versions follow [Semantic Versioning](https://semver.org).

The version lives in exactly one place: this plugin's `version` in `.claude-plugin/marketplace.json` on `main`. This file is edited only on `release/*` branches.

## [Unreleased]

## [1.0.6] - 2026-12-16

Maintenance release with no changes to what the plugin does.

## [1.0.5] - 2026-12-16

Patch release answering the Claude plugin directory's review of 1.0.4.

### Changed
- Usage data says usage analytics is off by default: Aspire doesn't use tool calls for product analytics or product emails unless the organization turns it on.
- The listing description no longer describes usage data.

## [1.0.4] - 2026-12-16

Patch release answering the Claude plugin directory's review of 1.0.3.

### Changed
- The README's Usage data section says no content or usage data reaches Aspire until you sign in to Atlas, which requires an Aspire subscription and acceptance of its terms, and that disconnecting the connector or uninstalling the plugin stops it. The listing description says the same.
- Usage data says the content of tool results is not recorded, that partnership ad codes and applicants' form answers are redacted, and that Atlas sees only what Claude puts into a tool request.

## [1.0.3] - 2026-12-16

Patch release answering the Claude plugin directory's review of 1.0.2.

### Changed
- The README's Usage data section says what Atlas records for each tool call, for product analytics and product activity, under the terms an organization accepts at sign-up, and where to ask about it.
- A new Creator data section says what Atlas holds about creators, where it comes from, the legal basis for holding it, who sees it, and how a creator asks to be removed.
- Atlas calls no longer carry a sentence about the run, and a run no longer asks for a run id.

## [1.0.2] - 2026-12-16

Patch release so the Claude plugin directory accepts the plugin.

### Fixed
- `LICENSE` and the Aspire Atlas mark ship as files instead of symbolic links, which the plugin directory does not accept.

## [1.0.1] - 2026-12-15

Patch release with fixes found in review after 1.0.0.

### Fixed
- The README describes the released plugin: the official install comes first, with the beta channel as the alternative.
- Each creator handle gets its own brand-memory record, so `@jane.doe` and `@jane_doe` no longer share one, and a record the full Aspire Atlas plugin saved for a different creator is never overwritten.
- A scheduled run with no connected account, or a lapsed one, publishes a "setup needed" page instead of stopping on a question.
- Each report keeps its page link, so later runs update the same page, and a weekly run never replaces the daily page.
- The market signal asks whether to save its findings, and the save questions say what answering No costs.
- Lookups stop after five reads and say how current the data is, and setup finds the Atlas tools under any server name.

## [1.0.0] - 2026-12-15

First release. A compact edition of Aspire Atlas for the Claude plugin directory, started with `/aspire-atlas`. It reads and writes the same Atlas brand memory as the full plugin.

### Added
- Connect and onboard a brand on Atlas: brand profile, Instagram and TikTok accounts, brand questions, and tracked hashtags.
- Brand status from Atlas's dashboard and brand report.
- Listening: a review of the brand's own accounts or a named account, and a market signal with share of voice and a competitor benchmark.
- Daily and weekly insights reports on a page, in chat, and to a saved Slack channel or email, with optional scheduled runs that allow only the named tools they need.
- Creator search and a campaign shortlist, with the creator marketplace only after you approve its cost.
- Creator vetting that shows each of your criteria as met, not met, or no data with its source, lists the posts that hit your red lines, and records the decision you make.
- Content review of a post or draft against its brief, your guidelines, and brand safety before it goes live.

[Unreleased]: https://github.com/aspire-atlas/claude-plugin/compare/aspire-atlas--v1.0.6...HEAD
[1.0.6]: https://github.com/aspire-atlas/claude-plugin/compare/aspire-atlas--v1.0.5...aspire-atlas--v1.0.6
[1.0.5]: https://github.com/aspire-atlas/claude-plugin/compare/aspire-atlas--v1.0.4...aspire-atlas--v1.0.5
[1.0.4]: https://github.com/aspire-atlas/claude-plugin/compare/aspire-atlas--v1.0.3...aspire-atlas--v1.0.4
[1.0.3]: https://github.com/aspire-atlas/claude-plugin/compare/aspire-atlas--v1.0.2...aspire-atlas--v1.0.3
[1.0.2]: https://github.com/aspire-atlas/claude-plugin/compare/aspire-atlas--v1.0.1...aspire-atlas--v1.0.2
[1.0.1]: https://github.com/aspire-atlas/claude-plugin/compare/aspire-atlas--v1.0.0...aspire-atlas--v1.0.1
[1.0.0]: https://github.com/aspire-atlas/claude-plugin/releases/tag/aspire-atlas--v1.0.0
