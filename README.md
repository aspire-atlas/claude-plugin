# Aspire Atlas plugins for Claude

Claude plugins for the [Aspire Atlas](https://atlas.aspire.io) platform. Works in Claude Cowork and Claude Code.

| Plugin | What it does | Command |
| ------ | ------------ | ------- |
| [`aspire`](plugins/aspire) | Onboards a brand onto Atlas, connects Instagram and TikTok, delivers first insights, plans weekly and campaign creator briefs, runs an influencer program (outreach, negotiation, product, affiliate codes, content rights, payments, and a program dashboard), tracks what creators say about the brand vs. competitors, and runs schedulable daily and weekly readouts and a quarterly roll-up, each shaped for the team that will act on it. Bundles its Aspire connectors. | `/aspire:aspire` |
| [`aspire-atlas`](plugins/aspire-atlas) | Aspire Atlas Essentials, the compact edition listed in the Claude plugin directory as Aspire Atlas: connects a brand to Atlas, shows where it stands, tracks what creators say about the brand and its competitors, runs daily and weekly insights reports, finds creators, gathers the evidence on a list of creators, and reviews posts before they go live. Install it or `aspire`, not both. Beta channel until its first release. | `/aspire-atlas` |
| [`aspire-mod`](plugins/aspire-mod) | Optional, beta channel only. A Claude Code mod that draws `/aspire`'s progress bar and band above the prompt and an Aspire agents panel. `aspire` works fully without it. | `/aspire-agents-info` |

## Install (official channel)

### Claude Cowork

1. Open **Customize** in the sidebar, then **Plugins**.
2. Choose **Add marketplace** and enter `aspire-atlas/claude-plugin`.
3. Install **Aspire Atlas**. Sign in to Atlas when prompted.
4. Start a new chat and type `/aspire:aspire`.

### Claude Code

```shell
/plugin marketplace add aspire-atlas/claude-plugin
/plugin install aspire@aspire-atlas
```

Releases on this channel are pinned by version and listed in [CHANGELOG.md](CHANGELOG.md). You receive an update only when a new version is published.

## Beta channel

The `develop` branch is the beta channel. It ships every commit, so you get new features days or weeks before the official release, with less testing behind them. Available in Claude Code:

```shell
/plugin marketplace add https://github.com/aspire-atlas/claude-plugin.git#develop
/plugin install aspire@aspire-atlas-beta
```

Notes:

- Install from one channel at a time. Both channels provide the plugin named `aspire`; if both are installed, Claude Code loads one and warns about the other.
- Beta updates arrive on `/plugin marketplace update aspire-atlas-beta`, or turn on auto-update for the marketplace under `/plugin` → **Marketplaces**.
- To leave the beta: `/plugin marketplace remove aspire-atlas-beta`, then install from the official channel.
- Report beta issues on [GitHub Issues](https://github.com/aspire-atlas/claude-plugin/issues) with the `beta` label.

## Update

- **Cowork:** open **Customize → Plugins**, select the marketplace, and click **Update**.
- **Claude Code:** `/plugin marketplace update aspire-atlas`

## Requirements

- An Aspire Atlas account. The Atlas connector points at `https://atlas.aspire.io/mcp`, and the organization admin connector at `https://atlas.aspire.io/mcp/admin-organization`. Both authenticate with OAuth; no API keys or environment variables are needed.
- Optional: a Meta account with access to the brand's ad accounts, for the Meta Ads connector. It points at Meta's ads MCP server, `https://mcp.facebook.com/ads`, and signs in with Facebook through Aspire's Meta app. In Claude on the web (claude.ai) and Cowork, the workspace admin who adds it for the team enters the app's client ID; see the plugin's [Setup](plugins/aspire/README.md#setup). Connect it only if you want Meta's own ads tools in Claude; every Atlas flow works without it.
- Do not add any bundled connector a second time as a custom connector. The plugin bundles all three.
- Only if you schedule runs: allow the specific Atlas tools scheduled runs call before you create one, or they stop at their first Atlas step waiting for an approval. The list is in the plugin's [Setup](plugins/aspire/README.md#setup), step 3. In chat, approve tools as Claude asks.

## Safety

- Every action that changes Atlas state is confirmed with a multiple-choice question first.
- Destructive actions (deleting a profile, unlinking a channel, retracting a calibration) each get their own confirmation.
- Scheduled runs never ask questions, never run destructive tools, and deliver only to destinations you saved during setup.
- Only creator discovery searches for new creators on a schedule, and only because you set that cadence yourself. No other scheduled run starts discovery work.
- The plugin reports run checkpoints (ids, step numbers, approval verdicts, and counts, never text) and a one-line reason on each Atlas call to Aspire Atlas for product analytics. See [Usage data](plugins/aspire/README.md#usage-data).
- The plugin works with services outside Aspire, such as Slack, email, and social networks, through connections you set up yourself. See [Other services this plugin works with](plugins/aspire/README.md#other-services-this-plugin-works-with).

Full details in the [plugin README](plugins/aspire/README.md).

## Band and agents panel in Claude Code

The `aspire` plugin is markdown and JSON only. The progress bar above the prompt (`Aspire: {organization}` and onboarding progress), the band under it (Atlas token costs, response speed, context), and the Aspire agents panel (`/aspire-agents-info`) ship in a separate, optional Claude Code mod, [`aspire-mod`](plugins/aspire-mod), on the beta channel only:

```shell
/plugin install aspire-mod@aspire-atlas-beta
```

Install it only next to the beta `aspire`. It does not install `aspire` for you, and official `aspire` 4.2.x and earlier already include this mod, so adding it there would draw everything twice. It stays inert until `/aspire` runs, reads only what already passes through the session, and makes no network, file, or process calls. Without it, `/aspire` shows its progress in the session's task list. Details in the [mod README](plugins/aspire-mod/README.md) and its [SECURITY.md](plugins/aspire-mod/SECURITY.md).

## Support

- Maintainers: [docs/PLUGIN-LIFECYCLE.md](docs/PLUGIN-LIFECYCLE.md) and [CONTRIBUTING.md](CONTRIBUTING.md)
- Bugs and requests: [GitHub Issues](https://github.com/aspire-atlas/claude-plugin/issues)
- Security: see [SECURITY.md](SECURITY.md)
- Product: [atlas.aspire.io](https://atlas.aspire.io)

## License

[Apache-2.0](LICENSE). Copyright Aspire. The optional `aspire-mod` plugin includes code adapted from [claude-kit](https://github.com/johnnyvizz/claude-kit) under the MIT License; its notice is kept in the files that carry that code.
