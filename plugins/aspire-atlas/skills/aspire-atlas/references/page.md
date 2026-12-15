# Page

The one page this plugin publishes: a report page for **Reports** and **Listening**, and, when the
user asks for one, a page of a **Discovery** or **Vetting** list. Every other answer stays in chat.
Write the page by hand from the template below; no script fills or checks it. A bold section name is
another part of this skill (`SKILL.md`, **Sections**).

## Contents

- [1. What every page carries](#1-what-every-page-carries)
- [2. Parts](#2-parts)
- [3. Publishing](#3-publishing)
- [4. Template](#4-template)

## 1. What every page carries

- **The mark.** Paste the `<svg>` inside the fence of
  `${CLAUDE_PLUGIN_ROOT}/assets/aspire-animated-small.svg.md` (read the file) inline, unchanged, once,
  40px square at the top right of the header, keeping its `role="img"` and `aria-label`. Never load
  it from a URL, recolor it, or let the brand theme touch it.
- **The source line** at the end, the footer paragraph in the template, with:
  - `{networks}`: the networks the page's data came from, "Instagram and TikTok" or one of them.
  - `{asOfDate}`: when the numbers were read, from the shell clock (`date -u '+%Y-%m-%d %H:%M UTC'`),
    new on every republish.
  - `{audienceLine}`: "Internal use only. Not for public publishing."
- **The other placeholders** in the template: `{title}` (the browser tab, "{brand}: {report name}"),
  `{pageTitle}` (the print footer, the same text cut to 40 ASCII characters with every `"` and `\`
  removed, since it sits inside a CSS string), and `{asOfIso}` (the same moment as `{asOfDate}`,
  ISO 8601 UTC, `date -u '+%Y-%m-%dT%H:%M:%SZ'`). A page never ships with a `{…}` left in.
  - The freshness paragraph above it: one entry per account the page cites (**Atlas tools**,
    Freshness); left out when the page cites no account.
- **No names.** Never name Claude, a model or an assistant, and never the requester's name, email or
  id. People on the page are shown by handle.
- **The setup-needed page** (an unattended run with setup missing): the header, one card listing
  what is missing and "Run /aspire-atlas to finish setup.", and "No Atlas data on this page." in
  place of the source line.
- **Plain ASCII** in the page source, and no image loaded from Atlas's CDN: link a post instead of
  showing it.

## 2. Parts

In this order, leaving out a part with nothing to show:

1. **Header**: the title as the question the page answers ("How did {brand}'s week of {week} go?"),
   a "Prepared for {reader}" chip, and the mark.
2. **Answer**: one sentence with the headline number and what it is compared with.
3. **Figures**: two to four tiles, each a number, its label and its comparison ("+12% vs prior week").
4. **Insights**: the three bullets the chat gave, same words and order, each with its evidence
   (post links, counts, quotes).
5. **Tables**: posts, share of voice, a benchmark, or a list of creators, each with a caption saying
   what it holds and its order.
6. **Actions**: the next steps, each tied to a number above; trends to watch with both readings.
7. **Method and gaps**: the window, the baseline, what was capped or missing, and that Atlas holds no
   paid label on posts.
8. **Footer**: freshness and the source line.

A list of creators follows `SKILL.md`, **Evidence, no verdicts**: the order the user chose, said in
the caption, and each criterion's status with what it rests on.

## 3. Publishing

1. Read the brand's look with `get_brand_theme` (`asProfileId`); it returns the saved theme or the
   default. Set `--brand` and `--brand-ink` from it and the fonts when it names them; nothing else.
2. Fill the template, then check: the mark once at the top right, the source line with the shell
   clock's time and the right networks, no names, ASCII only, every number on the page also in the
   chat or the data read.
3. Publish with the Artifact tool, title "{brand} Daily Insights Report", "{brand} Weekly Insights
   Report", "{brand} Market Signal" or the list's name.
4. **Keep the link.** The three recurring pages keep one link each, in brand memory: `policy` key
   `policy:readout-daily-page`, `policy:readout-weekly-page` or `marketsignal:page`, `{area:
   "routing", body: "url: {link}; title: {page title}"}`, `appliesTo` the flow (`readout` or
   `market-signal`), `provenance: "interview"`. A run publishes to the saved `url`, so the link
   stays the same. With none saved, an interactive run writes the record once after publishing,
   whether or not it saves findings: on the run's Save answer, or on Page only after one question,
   "Keep this page's link so later reports update the same page?" Keep the link (Recommended) / Not
   now. A scheduled run never writes brand memory: with no record it publishes to the newest
   `detail.pageUrl` on the same report's findings (prefix `readout-daily-{profile}-`,
   `readout-weekly-{profile}-` or `market-signal-{profile}-`, never another report's), or a new page, and puts the link on its own first
   finding as `detail.pageUrl`. A saved link the Artifact tool refuses is replaced only with the
   supersede confirmation; unattended, publish a new page and leave the record as it is.

## 4. Template

```html
<!doctype html>
<html lang="en"><head><meta charset="utf-8"><meta name="viewport" content="width=device-width,initial-scale=1">
<title>{title}</title>
<style>
:root{--bg:#F7F9F9;--card:#FFFFFF;--text:#14201F;--muted:#56656A;--border:#D8E0E1;--brand:#3B8A82;--brand-ink:#FFFFFF;--accent:#C8E36B;--up:#1E7A46;--down:#B3261E;--font-body:system-ui,-apple-system,"Segoe UI",sans-serif}
@media screen and (prefers-color-scheme:dark){:root:not([data-theme="light"]){--bg:#0F1716;--card:#172221;--text:#E8EEEE;--muted:#9AAAAD;--border:#2A3A39}}
@media screen{:root[data-theme="dark"]{--bg:#0F1716;--card:#172221;--text:#E8EEEE;--muted:#9AAAAD;--border:#2A3A39}}
*{box-sizing:border-box}
body{margin:0;background:var(--bg);color:var(--text);font:15px/1.5 var(--font-body)}
main{max-width:960px;margin:0 auto;padding:24px 16px 48px}
header{display:flex;gap:12px;align-items:flex-start;justify-content:space-between;border-bottom:3px solid var(--accent);padding-bottom:12px}
header h1{font-size:24px;line-height:1.25;margin:0}
.chip{display:inline-block;margin-top:8px;padding:2px 10px;border-radius:999px;background:var(--brand);color:var(--brand-ink);font-size:12px}
.mark svg{width:40px;height:40px;border:1px solid var(--border);border-radius:8px;flex:none}
.answer{font-size:18px;margin:20px 0}
.tiles{display:grid;grid-template-columns:repeat(auto-fit,minmax(160px,1fr));gap:12px}
.tile,.card{background:var(--card);border:1px solid var(--border);border-radius:10px;padding:14px}
.tile b{display:block;font-size:24px}.tile small{color:var(--muted)}
.up{color:var(--up)}.down{color:var(--down)}
h2{font-size:17px;margin:28px 0 10px}
ul{padding-left:20px}li{margin:6px 0}
.ev{color:var(--muted);font-size:13px}
.scroll{overflow-x:auto}
table{width:100%;border-collapse:collapse;font-size:14px}
th,td{text-align:left;padding:8px;border-bottom:1px solid var(--border);vertical-align:top}
th{background:var(--card)}caption{text-align:left;color:var(--muted);padding:6px 0}
a{color:var(--brand)}
footer{margin-top:32px;color:var(--muted);font-size:12px}
</style>
<style>
@page{margin:14mm 14mm 18mm;@bottom-left{content:"{pageTitle}";font:8pt sans-serif}@bottom-right{content:"Page " counter(page) " of " counter(pages);font:8pt sans-serif}}
@media print{*{-webkit-print-color-adjust:exact;print-color-adjust:exact}h2{break-after:avoid}tr,li,.tile,.card{break-inside:avoid}thead{display:table-header-group}.scroll{overflow:visible}}
</style></head>
<body><main>
<header><div><h1>{question}</h1><span class="chip">Prepared for {reader}</span></div><div class="mark">{mark svg}</div></header>
<p class="answer">{answer}</p>
<section class="tiles"><div class="tile"><small>{label}</small><b>{value}</b><span class="up">{comparison}</span></div></section>
<h2>What stood out</h2>
<ul><li>{insight}<div class="ev">{evidence with links}</div></li></ul>
<h2>{table title}</h2>
<div class="scroll"><table><caption>{what it holds; its order}</caption><thead><tr><th>{column}</th></tr></thead><tbody><tr><td>{cell}</td></tr></tbody></table></div>
<h2>Next steps</h2>
<ul><li>{action}<div class="ev">{the number it rests on}</div></li></ul>
<h2>Method and gaps</h2>
<div class="card"><p>{window, baseline, caps, gaps}</p></div>
<footer class="atlas-footnote" data-updated="{asOfIso}">
  <p data-freshness>{freshnessLine}</p>
  <p>Source: Aspire Atlas cross-platform indexing ({networks}). Data compiled via proprietary AI brand memory as of {asOfDate}. {audienceLine}</p>
</footer>
</main></body></html>
```
