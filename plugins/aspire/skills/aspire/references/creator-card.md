# Creator card

The one layout this plugin uses when a creator is drawn: on a published page (a shortlist, a
brief, a review, an account analysis) and, in chat, only when the user asks to see cards. A
chat reply names creators in text first (**Visual output**). The layout is the compact Aspire
creator card; only the placeholders change. The one larger view, a single creator's full
profile page, embeds this same card (**Creator profile**).

The main thread's part of this flow lives here. A bold section name in it (**Readouts**, **Guardrails**, Phase 5) is found through `SKILL.md`'s **Sections** index.

## Contents

- [Visual output (posts and creators)](#visual-output-posts-and-creators)
- [Creator card actions](#creator-card-actions)
- [Where it renders](#where-it-renders)
- [Page rendering](#page-rendering)
- [Images](#images)
- [Data: what fills each section](#data-what-fills-each-section)
- [Actions](#actions)
- [Style block](#style-block)
- [Card template](#card-template)
- [Icons](#icons)
- [Markdown fallback](#markdown-fallback)
- [Rules](#rules)

## Visual output (posts and creators)

**The chat reply is the answer.** When the user asks to find, list, rank, compare, vet, or
review posts or creators, answer in text:

- Up to three points, each naming the creator or post and the number behind it.
- The next step, in one line.
- One link: the page, when the flow published one. With no page, the top creator's profile
  or the top post.

Text is the default on every host. A card, an image, or a chart appears in chat only when the
user asks to see it ("show me the cards", "show the posts", "show me @handle's card", "chart
it"). An ask to find, list, or rank is not an ask to see. Never draw one unasked, and never
build a page the user did not ask for just to show results.

**No image data in the conversation.** Never put a data URI in a reply, a tool call, a widget,
or an agent's summary, and never fetch an image to show it in chat. Images are embedded on
published pages only (**Images**).

**The cards offer and the saved choice.** Whether a reply that lists creators or posts ends with
the one "show cards" offer, or is followed by cards unasked, and how "always show cards" is
saved, is **Orchestration contract** **12**. This file says how the cards are drawn.

**When the user asks to see cards or posts:**

- The host draws Atlas's tool widgets: call `lookup_creators` for the chosen creators, or
  `lookup_posts` for the chosen posts, per **Where it renders**, **Cards in chat**. The
  host draws Atlas's own card, its thumbnails never enter the conversation, and the reply says
  the readout and stops.
- The host draws no widget: the **Markdown fallback**, with post links and no images.
- A single named creator ("show me @handle") → one card from what Atlas holds. If it holds
  nothing, say so and offer an account review (Phase 6, mode `handle`); never fetch an account
  just to draw a card.
- A single creator's full profile or portfolio → the page in **Creator profile**,
  built by the `atlas-creator-profile` agent (**Creator profile**), the only other creator layout.

**When a search tool draws its own card.** On a server where `search_creators`,
`search_creator_marketplace`, `search_posts`, or `list_hashtag_posts` still draws cards under the
call, the reply is the same: lead with the text answer and treat it as the readout under the
host's card. Build nothing beside the card and repeat none of its numbers.

**Pages.** Build a page when the user asks for one, asks for a chart, or wants seven or more
creators kept. Its shapes:

- 1 to 12 posts → **cards**: media, handle with profile picture, format chip, date, caption
  excerpt, metric row (likes, comments, views or saves and shares), one-line takeaway, link to
  the post. Rank number when the request is a ranking.
- More than 12 items, or any question about trends, cadence, or format mix → a **chart**
  first (bar for ranking, line over time, small multiples for format or theme), then cards for
  the top 3 to 5.
- Creators → the creator card in this file, which sets the fields to pull, the sections, and
  the leave-out rules. Three or more add a bar chart of the comparison metric above.
- Posts carry `media.mediaUrl` (else `media.thumbnailUrl`) and the author's picture
  (`instagram.account.profilePictureUrl` or `tiktok.account.profileImage`), projected in
  `search_posts`. Project them only when a page will be built.

**Page mechanics:**

- Build a single self-contained HTML page and publish it with the Artifact tool when the
  session has it (load `artifact-design`, and `dataviz` for any chart, first). Apply the saved
  theme to the page, its charts, and its creator cards per **Theme**, **Applying
  the theme**. With no Artifact tool, fall back to `SendUserFile` with the rendered HTML, or
  to the text answer with post links.
- Media URLs come from `cdn.aspire.io`, which a published page cannot load. Embed every page
  image as a data URI with the snippet in this file, **Images**, which sizes each image to its
  rendered box at 2x from the full-size source and sets its `width` and `height`. Give every image an `alt` of
  the caption excerpt, and keep an `onerror` placeholder tile with the format chip for images
  the snippet could not fetch. Note once in the page footer that images are a snapshot. Every page
  carries the mark and footnote per **Artifact standard**.
- Never fabricate an image: a post with no media fields gets the placeholder tile.
- The chat reply beside a page is the same text answer: up to three points, the next step, and
  the page link.

## Creator card actions

Messages the user types after a creator is named or shown; the Markdown fallback lists them.
Each message is a request, never an approval: every write below is confirmed with
`AskUserQuestion` first, and unattended runs never act on them. Resolve the creator with
`search_creators` on the handle and network (never `lookup_creators`); if Atlas does not hold
it, say so and stop.

**"Draft outreach to @handle on {network}"**

1. Read `brand:summary`, `brand:business-context`, `guideline:voice`, any `competitor` and
   brand red lines (**Atlas tools**, Calibration kinds), and any campaign the creator is in
   (`search_insights` on the `creator-discovery-{profile}` prefix, newest record for the
   creator's `entityId`).
2. Draft one message in chat: a subject line and a body under 120 words, in the brand's voice,
   naming one specific post of theirs from Atlas and the campaign when there is one. A fee is
   only the open offer from the fee calculator (**Fee calculator**) for the campaign's
   platforms, or the channel the card shows; when it cannot be computed, write `[fee]`. Never
   state a date or a product the calibrations do not hold; leave a bracketed blank.
3. Name the contact route Atlas holds (`instagram.email`, `youtube.youtubeBusinessEmail`,
   Instagram partnership messages when `isPaidPartnershipMessagesEnabled`), or say there is
   none.
4. Never send. If a mail tool is connected and an email is known, offer with
   `AskUserQuestion`: "Keep it here (Recommended)" / "Save as an email draft". Only the second
   option creates the draft.
5. A brand red line that blocks AI-written copy: give talking points instead of a draft and say
   why. A `competitor` handle: say it is saved as a competitor and ask before drafting.

**"Add @handle on {network} to a campaign shortlist"**

1. Instagram and TikTok only: discovery and the insights store take no other network. For
   YouTube, say so and stop before asking anything.
2. Find the campaigns: `campaign:*-brief` keys in `search_calibrations`. None: offer creator
   discovery setup and stop. Several: ask which one with `AskUserQuestion`.
3. Read the creator's newest record for that campaign (`search_insights` on the
   `creator-discovery-{profile}-{campaign}` prefix, the creator's `entityId`):
   - Already accepted: say so and stop.
   - Already undecided: say it is on the shortlist as #{number} and stop.
   - Rejected before: say when and why, then offer only "Accept onto the active list" and
     "Leave it rejected (Recommended)". A rejected creator cannot come back as a candidate,
     because discovery never re-surfaces one.
   - Not in the campaign: ask how, "Add to the active list (Recommended)" (`went_well`,
     accepted) or "Add as a candidate" (`action_item`, undecided, priority `medium`; the next
     discovery run scores it).
4. Write one finding with `append_insights` under that campaign's runKey for today, following
   **Creator discovery**, **State written to Atlas** and **Added by the team**,
   with `tier` `manual`, `source` `creator card`, and `idempotencyKey`
   `card-add-{campaign}-{entityId}-{YYYY-MM-DD}`. A new verdict never edits the old one.
   Republishing the shortlist page is the discovery agent's job on its next run; say so.

**"Save @handle on {network} to the watch list"**

The watch list is the brand's saved creators, outside any campaign.

1. Confirm with `AskUserQuestion`: "Save @handle to {brand}'s watch list?" Options: "Save
   (Recommended)" / "Cancel".
2. Write one finding with `append_insights`: runKey `creator-watchlist-{profile}-{YYYY-MM-DD}`,
   role `account_review`, `schema` = network, `entityKind` `account`, `entityId` = the
   network's account id from the search hit, `kind` `action_item`, `priority` `low`, rationale
   "Saved from a creator card", `detail.watching: true`, `detail.changedAt` = the current UTC
   time, and `idempotencyKey` `watchlist-{entityId}-save-{changedAt}`. Instagram and TikTok
   only; the insights store takes no other network, so say that for YouTube and stop.
3. **"Show my watch list"**: `search_insights` on the `creator-watchlist-{profile}` prefix,
   newest record per `entityId` (by `detail.changedAt`) wins, keep `watching: true`, list them
   in text (handle, network, date saved); cards only when the user asks (**Cards in chat**). Removing someone writes a new finding with `watching: false` after the same
   kind of confirmation, with its own `changedAt` and `idempotencyKey`
   `watchlist-{entityId}-remove-{changedAt}`, so a save and a removal on the same day never
   collide; never a destructive tool.

## Where it renders

In chat the answer is text (**Visual output**). The table is where a card is drawn once the user
asks to see one, or a flow publishes a page.

| Surface | How | Images |
| ------- | --- | ------ |
| Main thread, the user asked to see cards, and the host draws Atlas's tool widgets | `lookup_creators` with the chosen handles (**Cards in chat**). The host draws Atlas's own card; the plugin builds nothing | The host loads them; none enter the conversation |
| Main thread, the user asked to see cards, and the host draws no widget (a terminal, a plain-text host) | The **Markdown fallback** below | None; post links only |
| Main thread, 7 or more creators the user wants kept, or the user asks for a page | Published page (**Visual output**, Pages); more than 12 leads with a chart | Embedded, **Images** |
| Agents (brief, discovery) | Inside the agent's published page | Embedded, **Images** |
| One creator's full profile or portfolio view | Published page: the creator and the fit call, with the evidence below (**Creator profile**) | Embedded, **Images** |
| The CAS campaign page (**CAS campaign** **1d**) | Published page, one card per creator, with the concept as the first flow chip and the "Hook post" and "Paid partnership" marks on its thumbnails; the same card, without thumbnails, sits in the creator viewer's **Profile**, after the match and the concept (**CAS campaign**, **Creator Selection**, **The creator viewer**) | Embedded, **Images** |

The plugin never builds a creator card as an inline widget, and never calls `show_widget` for
one. Agents never call `lookup_creators` or `lookup_posts` to draw a card; only the main thread
does, and only when the user asks.

### Cards in chat

When the user asks to see cards ("show cards", "show me the cards", "show me @handle's card"),
or their saved cards choice is `always` (**Orchestration contract** **12**), and the host draws
Atlas's tool widgets:

1. Pick the creators: the ones the reply just named, the ones the user names, or the entries
   of an agent's `creator-cards` block. At most twelve per call, in the reply's order.
2. Confirm Atlas holds each one. A hit from `search_creators` or `search_posts` in this session
   is held. An entry from an agent's block, a marketplace result, or a handle the user typed
   may not be: check it with `search_creators` on the handle and network (for a post,
   `search_posts` on its link), and leave out any Atlas does not hold.
3. Call `lookup_creators` with one item per creator (`schema` = the network, `entityKind`
   `account`, `identifier` = the handle), `asProfileId` set, `creatorDeepAnalysis` `false`, and
   `forceRefresh` left off.
   Posts work the same way, at most twelve: `lookup_posts` with one item per post (`schema` =
   the network, `entityKind` `post`, `identifier` = the post's link), `creatorDeepAnalysis`
   `false`.
4. The host draws Atlas's card from the result. Say its line from **Atlas tools**, **After a
   widget**, then the readout, and stop: at most three points
   the card cannot show (why this creator, what is missing, the next step). Never repeat the
   card's numbers, never build a plugin card beside it, and never fetch or embed an image.

A call for a creator or post Atlas holds starts no discovery, which is why step 2 comes first.
Name any creator left out in step 2, say Atlas does not hold them, and offer an account review
(Phase 6, mode `handle`); never fetch an account to draw its card. A result that comes back
`fetching` or empty for an item is not polled or retried: say that creator's card is not ready
and give their line from the **Markdown fallback** instead.

When you cannot tell whether the host draws widgets, make the call. If the user says nothing
appeared, give the **Markdown fallback** from the same result and use it for the rest of the
session. Claude Code's terminal and plain-text hosts draw none: go straight to the fallback.

### Agent hand-off

An agent that names creators the user may want to see ends its summary with a fenced JSON block
labelled `creator-cards`: an array, at most six entries (twelve from a quick run), one per person,
holding the values already worked out under the rules below, with omitted sections left out as keys
rather than set to null.

```json
[{"handle":"…","network":"instagram","name":"…","descriptor":"…","avatarUrl":"…",
  "topics":["…","…"],"topicsMore":2,"audience":"…","fit":92,
  "channels":[{"network":"instagram","followers":"3.1K","primary":true,
    "stats":[{"value":"3.1K","label":"Followers"}],
    "posts":[{"url":"…","thumbUrl":"…","video":true,"alt":"…"}]}],
  "flowChips":["#1","Tier 3"],"badges":["…"],"safety":{"title":"Brand safe","note":"No flags","tone":"ok"},
  "sentiment":{"pct":88,"tone":"ok"}}]
```

The main thread does not show the block. It names these creators in its text reply from the
block's values, without querying Atlas again, and keeps the block for two later uses: the
handles for `lookup_creators` when the user asks to see the cards, and the values for the
**Markdown fallback** or a page. `avatarUrl` and `thumbUrl` stay remote URLs; `thumbUrl` is the
post's `media.mediaUrl` and `media.thumbnailUrl` joined by `|`, largest first, exactly as the
**Images** snippet takes them. Only a flow that builds a page embeds them. Neither an agent's
summary nor the main thread's reply ever carries a data URI.
## Page rendering

Put the style block in the page `<head>` once and the cards wherever the page structure calls
for them, inside `<div class="ac-grid">`. A page the main thread publishes for 7 or more creators
carries the full animated Aspire Atlas mark at the top right and the full footnote at the end, per
**Artifact standard**; a page another flow publishes takes them from that flow's reference. The page's own tokens are not used by the card; the
card carries Aspire's, unless the brand has a saved theme: then add the card override from
**Theme**, **Creator card**, right after the style block. Embed images with the **Images** snippet: `avatar` and `thumb` at their
default boxes fit the card at 2x. Flow-specific detail goes in the `{DETAILS}` slot, never in
extra markup around the card.

## Images

Images are embedded on published pages only. Every image on a page (a card, a post card, a
page panel) is a data URI, because a published page allows no outside images and cannot load
`cdn.aspire.io`. Nothing in chat carries image data: the main thread never runs this snippet
for a reply, and never puts a data URI in a reply, a tool call, or a widget. This section is
the one set of rules for fetching, sizing, compressing, and placing page images; every flow
that builds a page uses it.

**Size to the rendered box, at 2x.** Pass each image's rendered CSS size and the snippet
targets twice that in device pixels, so it stays sharp on retina screens. It never upscales:
a source smaller than the target is embedded at its own size and CSS scales it (`native:
true` in the output). Each kind has a default box, a largest box, and a largest data URI:

| Kind | Use | Default CSS box | Largest box | Largest data URI |
| ---- | --- | --------------- | ----------- | ---------------- |
| `avatar` | Profile pictures, square crop | 56x56 | 192x192 | 32KB |
| `thumb` | Card thumbnails, cropped to the box (square by default) | 120x120 | 480x480 | 120KB |
| `post` | Post cards, aspect ratio kept, fit to the width | 360 wide | 1080x1920 | 450KB |
| `detail` | Hero and detail panels (a tall post panel, the post under review), fit inside the box | 480x1000 | 1440x2560 | 800KB |

The snippet has one profile, `page`. A `--profile=` flag is accepted and ignored.

Write the kind as `kind@W` or `kind@WxH` with the CSS size when the layout differs from the
default, for example `detail@480x1000=` for a tall panel 480px wide. Add `+text` for a post that
is mostly text or graphics (carousel slides with copy, infographics, screenshots):
`detail+text@480x1000=`.

**Source: the largest one available.** Pass `media.mediaUrl` first and `media.thumbnailUrl`
after it, joined by `|`: `post=<mediaUrl>|<thumbnailUrl>`. On image posts the base media URL is
the full-size image and the `/thumbnail` route often returns 404; on video posts the base URL
is the video file, which the snippet skips without downloading, and the `/thumbnail` route is
the full-size poster frame. A lone `/thumbnail` URL is retried at the base URL. For a
carousel, the first entry in `media` is the cover slide.

**Encoding.** LANCZOS resampling. WebP at quality 85 when the Python install supports it,
otherwise JPEG at quality 85 with 4:4:4 chroma (no subsampling). `+text` images are JPEG at
quality 90 with 4:4:4 chroma, or PNG when that is at most 1.2 times the size. EXIF rotation
is applied and transparency is flattened onto white. An image over its largest data URI
drops to quality 80 once, then steps down in pixels; it never goes below quality 80.
`--quality=` (80 to 95) sets the starting quality for every image in the call, and
`--format=jpeg` writes JPEG in place of WebP.

**Placing it.** The output carries `width` and `height` (the embedded pixels) and `cssWidth`
and `cssHeight` (half of them). Use them so the browser never stretches the image:

- Set `width="{cssWidth}" height="{cssHeight}"` on the `<img>`, with
  `style="max-width:100%;height:auto"`, so it can shrink on a narrow screen but never grows
  past its sharp size. Never set a CSS width or height larger than `cssWidth` x `cssHeight`.
- Fixed boxes (card thumbnails, avatars) use `object-fit:cover` on an image cropped to the
  box's shape (`thumb`, `avatar`, or `thumb@WxH`), so cover never has to zoom in.
- Panels whose shape differs from the image (a tall media panel) use `object-fit:contain`,
  centred on the panel background, never `cover`: cover would zoom a 4:5 post to fill a 1:2
  panel and blur it.
- With `native: true`, show the image at `cssWidth` x `cssHeight` centred in its box rather
  than stretching it to fill.
- Add `decoding="async"` to every page image, and keep `loading="lazy"` below the fold.

**Budgets.** Cut the number of images before cutting quality.

- Published page: all images under 8MB of data URIs and the whole page under 10MB (the
  artifact limit is 16MB). Over 8MB, in this order: two thumbnails per creator card instead
  of three; `post` cards past the first five as `thumb`; drop images from collapsed or
  secondary sections (rejected lists, passed checks); then rerun with `--quality=80`; then one
  thumbnail per creator card; then no thumbnails past card 60 (on a lanes page, past the first
  60% of each lane's cards, so no lane loses all of its thumbnails). Never drop the image of a
  post that is the subject of the page (the post under review, a top post).
- A page filled from data (`skills/page-standard/templates.md`) draws card thumbnails in an 80 px
  square, so embed them as `thumb@80x80`, not at the 120 px default.
- The snippet's output is large. Redirect it to a file in the scratch folder (`python3
  embed_media.py … > media.jsonl`), read only the small fields (`ok`, `format`, `width`,
  `height`, `cssWidth`, `cssHeight`, `native`, `bytes`), and put each `dataUri` into the page
  from that file as you assemble the HTML. Never retype a data URI, and never print or read a
  `dataUri` field back into the conversation.

**The CAS campaign page** embeds each post it shows once, as `post@360`, and uses that one image
for the card's thumbnail and the creator viewer, in place of `thumb`; its order for dropping
images past 8MB is in **CAS campaign**, **Creator Selection**, **The creator viewer**, **How the media reaches the
viewer**. No surface embeds a video: the snippet never downloads one.

**Failures.**

- The CDN returns 403 to Python's default User-Agent, so the snippet sends its own. Any
  other code that reads from the CDN must set one too.
- A video with no poster, a 404, or any other failure comes back `ok: false`: initials for the
  avatar, the cell left out for a thumbnail, the placeholder tile for a post. Never substitute
  another image.
- Keep the `onerror` handlers in the template as a second line of defense. They are not the
  fix.
- No code execution in the session: leave every image out (initials, no thumbnails) rather
  than use a remote URL.

Save this to a scratch file (for example `embed_media.py` in the session's temp directory) and
run it with one `kind=url` argument per image, fallbacks after a `|`. It needs Python 3 and
Pillow. It prints one JSON line per image, in argument order: `{"kind","url","ok","src",
"format","srcWidth","srcHeight","width","height","cssWidth","cssHeight","native","bytes",
"dataUri"}` or `{"kind","url","ok":false,"error"}`.

```bash
python3 embed_media.py [--quality=85] 'avatar=<url>' \
  'thumb=<mediaUrl>|<thumbnailUrl>' 'post@320=<mediaUrl>|<thumbnailUrl>' \
  'detail+text@480x1000=<mediaUrl>|<thumbnailUrl>' > media.jsonl
```

Quote each argument, as above, so the shell does not read `|` as a pipe.

```python
import base64, io, json, math, re, sys, time, urllib.error, urllib.request
from PIL import Image, ImageOps, features

# kind: (default CSS box w, h; h 0 = keep the aspect ratio), crop to the box's shape
KINDS = {"avatar": ((56, 56), True), "thumb": ((120, 120), True),
         "post": ((360, 0), False), "detail": ((480, 1000), False)}
# profile -> kind: (largest box in device px, largest data URI in characters)
PROFILES = {"page": {"avatar": ((192, 192), 32_000), "thumb": ((480, 480), 120_000),
                     "post": ((1080, 1920), 450_000), "detail": ((1440, 2560), 800_000)}}
UA = {"User-Agent": "Mozilla/5.0 (compatible; aspire-atlas-plugin)"}
MAX_READ = 30_000_000
WEBP = features.check("webp")
ITEM = re.compile(r"^(avatar|thumb|post|detail)(\+text)?(?:@(\d+)(?:x(\d+))?)?$")


def fetch(url, tries=4):
    for attempt in range(tries):  # the CDN rate-limits bursts with 429: back off and retry
        try:
            return fetch_once(url)
        except urllib.error.HTTPError as e:
            if e.code not in (429, 503) or attempt == tries - 1:
                raise
            time.sleep(2 ** attempt + 1)


def fetch_once(url):
    req = urllib.request.Request(url, headers=UA)
    with urllib.request.urlopen(req, timeout=20) as r:
        ctype = r.headers.get("Content-Type", "")
        if not ctype.startswith("image/"):  # a video file or an error page: never download it
            raise ValueError("not an image: " + (ctype or "unknown type"))
        data = r.read(MAX_READ + 1)
    if len(data) > MAX_READ:
        raise ValueError("image over 30MB")
    return data


def load(urls):
    errors = []
    for url in urls:  # highest resolution first; the caller lists fallbacks after it
        tries = [url]
        if url.rstrip("/").endswith("/thumbnail"):
            tries.append(url.rstrip("/")[: -len("/thumbnail")])
        for u in tries:
            try:
                im = ImageOps.exif_transpose(Image.open(io.BytesIO(fetch(u))))
                if im.mode in ("RGBA", "LA", "P"):
                    im = im.convert("RGBA")
                    bg = Image.new("RGB", im.size, (255, 255, 255))
                    bg.paste(im, mask=im.getchannel("A"))
                    im = bg
                return u, im.convert("RGB")
            except Exception as e:
                errors.append(str(e)[:80])
    raise ValueError("; ".join(errors) or "no url")


def encode(im, text, q):
    if text:  # text and graphics: no chroma subsampling, or lossless when that is not much bigger
        buf = io.BytesIO()
        im.save(buf, "JPEG", quality=max(q, 90), subsampling=0, optimize=True, progressive=True)
        best = ("jpeg", buf.getvalue())
        buf = io.BytesIO()
        im.save(buf, "PNG", optimize=True)
        if len(buf.getvalue()) <= len(best[1]) * 1.2:
            best = ("png", buf.getvalue())
        return best
    buf = io.BytesIO()
    if WEBP:
        im.save(buf, "WEBP", quality=q, method=6)
        return "webp", buf.getvalue()
    im.save(buf, "JPEG", quality=q, subsampling=0, optimize=True, progressive=True)
    return "jpeg", buf.getvalue()


def embed(key, urls, profile, q):
    m = ITEM.match(key)
    if not m:
        raise ValueError("unknown kind: " + key)
    kind, text = m.group(1), bool(m.group(2))
    (dw, dh), crop = KINDS[kind]
    (capw, caph), cap = PROFILES[profile][kind]
    cw = int(m.group(3) or dw)
    ch = int(m.group(4)) if m.group(4) else ((cw if crop else 0) if m.group(3) else dh)
    src, im = load(urls)
    sw, sh = im.size
    if crop:  # centre crop to the box's shape, so object-fit:cover never enlarges it
        ratio = cw / ch
        w, h = (min(sw, round(sh * ratio)), min(sh, round(sw / ratio)))
        left, top = (sw - w) // 2, (sh - h) // 2
        im = im.crop((left, top, left + w, top + h))
    tw, th = min(2 * cw, capw), min(2 * ch, caph) if ch else caph
    scale = min(tw / im.width, th / im.height, 1.0)  # never upscale
    native = min(tw / im.width, th / im.height) > 1  # smaller than the box: CSS scales it
    while True:
        size = (max(1, round(im.width * scale)), max(1, round(im.height * scale)))
        out = im if size == im.size else im.resize(size, Image.LANCZOS)
        fmt, data = encode(out, text, q)
        uri = "data:image/%s;base64,%s" % (fmt, base64.b64encode(data).decode())
        if len(uri) <= cap:
            break
        if q > 80:  # one quality step, then smaller pixels, never below quality 80
            q = 80
            continue
        scale *= 0.85
    return {"src": src, "format": fmt, "srcWidth": sw, "srcHeight": sh,
            "width": out.width, "height": out.height,
            "cssWidth": math.ceil(out.width / 2), "cssHeight": math.ceil(out.height / 2),
            "native": native, "bytes": len(uri), "dataUri": uri}


profile, q, items = "page", 85, []
for arg in sys.argv[1:]:
    if arg.startswith("--profile="):
        pass  # one profile; the flag is accepted so older commands still run
    elif arg.startswith("--quality="):
        q = max(80, min(95, int(arg.split("=", 1)[1])))
    elif arg.startswith("--format="):
        WEBP = WEBP and arg != "--format=jpeg"  # JPEG even where Pillow writes WebP
    else:
        key, urls = arg.split("=", 1)
        items.append((key, urls.split("|")))
for key, urls in items:
    out = {"kind": key, "url": urls[0]}
    try:
        out.update(ok=True, **embed(key, urls, profile, q))
    except Exception as e:
        out.update(ok=False, error=str(e)[:200])
    print(json.dumps(out))
```

## Data: what fills each section

Pull the account with `search_creators` (`terms` on `username`, `fields: ["username",
"instagram.biography","instagram.creatorEngagedAccountsBreakdowns","tiktok.bioDescription",
"tiktok.audienceGenders","tiktok.audienceAges","youtube.bioDescription",
"youtube.youtubeTopicCategories","instagram.email","instagram.isPaidPartnershipMessagesEnabled",
"youtube.youtubeBusinessEmail"]`); the card's header, stats and picture fields come back on
every hit without being listed. A hit is one person;
`channels` holds one entry per network Atlas has linked for them. Pull the last 12 posts per
channel with `search_posts` (`terms` on `author.username`, `exists mediaKind` to drop stories,
sort `postedAt` desc) projecting the post fields of the "Creator picks or vetting" row of the
required metrics (`${CLAUDE_PLUGIN_ROOT}/skills/page-standard/SKILL.md`, section 8), plus `instagram.mediaProductType`,
`instagram.permalink`, `analysis.brandSafety`, `analysis.commentSentimentBreakdown`, and
`analysis.aestheticTags`.

**A section with no data behind it is left out.** Never estimate, never show a dash, never
fill in from web copy. The one exception is the header row, which always shows.

| Section | Placeholder | Source | Rule |
| ------- | ----------- | ------ | ---- |
| Profile picture | `{AVATAR}` | `instagram.profilePictureUrl`, `tiktok.profileImage`, `youtube.profileImageUrl` of the primary channel | Missing or failed load: `{INITIALS}` on a muted circle |
| Network badge on the picture | `{NET_ICON}` | Primary channel's `network` | Icon from the icon table |
| Handle | `{HANDLE}` | `username` | No `@` in the card; escape HTML |
| Subtitle | `{SUBTITLE}` | Name · descriptor, per **Subtitle** below | No name and no descriptor: leave the line out |
| Topics | `{TOPICS}`, `{TOPICS_MORE}` | Top two `analysis.aestheticTags` by post count across the 12 posts, or `youtube.youtubeTopicCategories` | Count tags case-insensitively and show each in its most common spelling. A tag must appear on 3 or more posts. `+N` counts the other tags that pass; omit when zero |
| Audience | `{AUDIENCE}` | Instagram: `instagram.creatorEngagedAccountsBreakdowns` (engaged accounts, top gender share, top age band). TikTok: `tiktok.audienceGenders` and `tiktok.audienceAges` with the follower count | Only when a gender or age breakdown has results; they are often empty. Format `33.4K, Female 79%, 25-34` |
| Fit ring | `{FIT}` | The fit score the current flow computed or read from Atlas (discovery `fitScore`); in a CAS campaign, the stored match score (**CAS campaign**, **Creator Selection**, **The match score**) | Only a 0 to 100 score from a stated rubric. Flows without one leave the ring out; the brief shows its Strong or Partial read as a badge instead |
| Network chips | `{CHIPS}` | One chip per entry in `channels` with its `followersCount` | Only when there are two or more channels. The primary one is `aria-selected="true"` |
| Badges | `{BADGES}` | See **Badges** below | Flow chips, then up to two card badges, then an outline `+N` chip |
| Brand safety tile | `{SAFETY}` | `analysis.brandSafety` on the posts, plus the flow's **safety** risk flags only | Needs 3 or more analyzed posts, or a safety flag. See **Brand safety** below |
| Sentiment tile | `{SENTIMENT}` | Sum of `commentSentimentBreakdown.positive.count` over the sum of positive, neutral, and negative counts, across the posts | Needs 20 or more classified comments. Label "{pct}% positive" / "Comments". Success tone at 70% and up, neutral from 40% to 69%, warning below 40% |
| Stats | `{STATS}` | Per network, below | Two or three cells; drop a cell with no data |
| Thumbnails | `{THUMBS}` | Three posts: the flow's evidence posts first, then the most recent | `media.mediaUrl`, falling back to `media.thumbnailUrl` (the full-size poster on video), per **Images**. Play glyph on video. Each links to its permalink |
| Details | `{DETAILS}` | The calling flow | Empty by default |

**Badges.** Two kinds, in this order:

1. **Flow chips**, which never count toward the limit: the discovery shortlist number (`#12`)
   and tier (`Tier 3`, or `Added by team`), the brief's `Strong fit` / `Partial fit`, or
   `Accepted`. Source goes in `{DETAILS}`, not a chip.
2. **Card badges**, at most two shown: "Competitor" (only when the user asked about a
   `competitor` handle; one is never carded as a candidate), "Repeat partner" (a `partner`
   calibration names the handle, or discovery tier 1), "Verified", then `instagram.badges`.
   Atlas spells some badges two ways (`high_hook` and "Strong hooks"): turn snake_case into
   words, then drop case-insensitive duplicates. The rest go into the `+N` chip, whose
   `title` lists them.

**Brand safety.** The tile answers one question: is this creator's content safe for the brand?

- Count **n** = the Atlas categories rated anything but `Low Risk` on any of the posts, plus the
  flow's safety flags: a brand red line match, a competitor mention, and on a content review
  page only, a hard-rule hit (`review:` keys never count anywhere else).
- n = 0 with 3 or more analyzed posts: "Brand safe" / "No flags", success tone.
- n ≥ 1: "{n} flag" or "{n} flags" / the first one's short name (≤ 4 words, e.g. "Profanity",
  "Competitor mention"), warning tone. All of them go in `{DETAILS}` under "Flags".
- Fewer than 3 analyzed posts and no safety flag: leave the tile out.
- Every other risk flag (dormant, no contact route, near the follower ceiling, an engagement
  pattern) is not a safety question. It goes in `{DETAILS}` under "Notes" and never in the tile.

**Subtitle.** `{name} · {descriptor}`, both taken from Atlas text, never written fresh.

- Name: the display name (`instagram.name`, `tiktok.displayName`, `youtube.displayName`). When
  it contains `|`, `•` or `·`, the part before is the name and the part after is the
  descriptor. A display name that is only the handle counts as no name.
- Descriptor, when the display name gave none: the bio's first phrase if it is 2 to 4 words
  that describe the person ("Forager & cook", "UGC Creator"); otherwise none.
- Drop the descriptor when the name already contains it, case-insensitively, so the line never
  repeats itself.

Stats per network, in order:

| Network | Cell 1 | Cell 2 | Cell 3 |
| ------- | ------ | ------ | ------ |
| Instagram | Followers (`followersCount`) | Eng. rate: mean of (likes + comments) / followers over the 12 posts; with fewer than 3 usable posts, `instagram.reelsInteractionRate` labeled "Reel eng." | Avg. eng.: mean of likes + comments over the 12 posts |
| TikTok | Followers | Eng. rate (`tiktok.engagementRate`) | Median views (`tiktok.medianViews`) |
| YouTube | Subscribers | Avg. views over the 12 posts | Eng. rate: mean of (likes + comments) / views |

A post with a null `likeCount` (hidden likes) is not usable for engagement: leave it out of
the means rather than counting it as 0. Cell 3 needs 3 usable posts too, or it is dropped.

Number format: whole numbers under 1,000 (`43`, `143`); one decimal from 1K to under 100K
(`3.1K`, `33.4K`); none from 100K (`134K`); millions the same way (`1.2M`, `12M`). Rates one
decimal (`4.6%`).

**Several networks.** Render one `.ac-net` block per channel, each with its own stats and
thumbnails; the header, badges, and tiles are the person's and show once. The primary channel
is the one the user asked about or the flow searched; its block is shown and the others carry
`hidden`. The chip script switches blocks. With one channel, leave the chips out and render
one `.ac-net` block with no `hidden`.

## Actions

The card has no buttons. The three actions are messages the user types, and the Markdown
fallback ends with a line that names them. Each message is a request, not an approval: whatever
it leads to follows the normal confirmation rules in SKILL.md.

| Action | Message | Handled by |
| ------ | ------- | ---------- |
| Draft outreach | `Draft outreach to @{HANDLE} on {NETWORK}` | **Creator card actions** above |
| Add to a shortlist | `Add @{HANDLE} on {NETWORK} to a campaign shortlist` | **Creator card actions** above |
| Save to the watch list | `Save @{HANDLE} on {NETWORK} to the watch list` | **Creator card actions** above |

## Style block

Once per page. Colors follow the host theme in light and dark mode where the host
defines the variable, and fall back to the Aspire tokens where it does not. A saved brand
theme replaces the surfaces, text, borders, brand color, corners, and fonts; the ok and warn
tiles keep their semantic colors (**Theme**, **Creator card**).

```html
<style>
.ac-grid{display:grid;grid-template-columns:repeat(auto-fill,minmax(300px,1fr));gap:16px;align-items:start}
.ac-card{--ac-card:var(--surface-2,#fff);--ac-fg:var(--text-primary,#09090b);--ac-muted:var(--text-secondary,#52525c);--ac-border:var(--border,#e4e4e7);--ac-soft:var(--secondary,#f9fafb);--ac-tile:#f5f5f5;--ac-brand:#1e4945;--ac-on-brand:#fff;--ac-ok-bg:#dcfce7;--ac-ok-fg:#166534;--ac-warn-bg:#fef9c3;--ac-warn-fg:#854d0e;--ac-neutral-bg:#f3f4f6;--ac-neutral-fg:#1f2937;
  max-width:360px;background:var(--ac-card);color:var(--ac-fg);border:1px solid var(--ac-border);border-radius:12px;box-shadow:0 1px 2px 0 rgb(0 0 0/.05);padding:20px;box-sizing:border-box;display:flex;flex-direction:column;gap:16px;font-family:Inter,ui-sans-serif,system-ui,-apple-system,"Segoe UI",Roboto,sans-serif;font-size:13px;line-height:18px}
@media screen and (prefers-color-scheme:dark){.ac-card{--ac-card:var(--surface-2,hsl(222 47% 9%));--ac-fg:var(--text-primary,hsl(210 40% 98%));--ac-muted:var(--text-secondary,hsl(215 20% 65%));--ac-border:var(--border,hsl(217 33% 20%));--ac-soft:hsl(217 33% 17%);--ac-tile:hsl(217 33% 17%);--ac-brand:#7ab19f;--ac-on-brand:#0b1f1d;--ac-ok-bg:hsl(143 64% 24%);--ac-ok-fg:hsl(142 77% 73%);--ac-warn-bg:hsl(40 70% 20%);--ac-warn-fg:hsl(48 96% 70%);--ac-neutral-bg:hsl(217 33% 17%);--ac-neutral-fg:hsl(210 40% 80%)}}
@media screen{:root[data-theme="dark"] .ac-card,.dark .ac-card{--ac-card:var(--surface-2,hsl(222 47% 9%));--ac-fg:var(--text-primary,hsl(210 40% 98%));--ac-muted:var(--text-secondary,hsl(215 20% 65%));--ac-border:var(--border,hsl(217 33% 20%));--ac-soft:hsl(217 33% 17%);--ac-tile:hsl(217 33% 17%);--ac-brand:#7ab19f;--ac-on-brand:#0b1f1d;--ac-ok-bg:hsl(143 64% 24%);--ac-ok-fg:hsl(142 77% 73%);--ac-warn-bg:hsl(40 70% 20%);--ac-warn-fg:hsl(48 96% 70%);--ac-neutral-bg:hsl(217 33% 17%);--ac-neutral-fg:hsl(210 40% 80%)}}
:root[data-theme="light"] .ac-card{--ac-card:var(--surface-2,#fff);--ac-fg:var(--text-primary,#09090b);--ac-muted:var(--text-secondary,#52525c);--ac-border:var(--border,#e4e4e7);--ac-soft:#f9fafb;--ac-tile:#f5f5f5;--ac-brand:#1e4945;--ac-on-brand:#fff;--ac-ok-bg:#dcfce7;--ac-ok-fg:#166534;--ac-warn-bg:#fef9c3;--ac-warn-fg:#854d0e;--ac-neutral-bg:#f3f4f6;--ac-neutral-fg:#1f2937}
.ac-card *{box-sizing:border-box}
.ac-card svg{flex-shrink:0}
.ac-head{display:flex;align-items:flex-start;gap:14px}
.ac-av{position:relative;width:56px;height:56px;flex-shrink:0}
.ac-av img,.ac-av .ac-ini{width:56px;height:56px;border-radius:999px;object-fit:cover;display:block;background:var(--ac-tile)}
.ac-ini{place-content:center;font-weight:600;font-size:18px;color:var(--ac-muted)}
.ac-av .ac-ini{display:none}.ac-av.ac-noimg .ac-ini{display:grid}.ac-av.ac-noimg img{display:none}
.ac-netbadge{position:absolute;right:-3px;bottom:-3px;width:22px;height:22px;border-radius:999px;background:var(--ac-card);border:1px solid var(--ac-border);display:grid;place-content:center}
.ac-id{flex:1;min-width:0;display:flex;flex-direction:column;gap:6px;padding-top:2px}
.ac-handle{font-size:14px;font-weight:600;line-height:20px;overflow:hidden;text-overflow:ellipsis;white-space:nowrap}
.ac-sub{color:var(--ac-muted);overflow:hidden;text-overflow:ellipsis;white-space:nowrap}
.ac-line{display:flex;align-items:center;gap:6px;min-width:0}
.ac-line>svg{color:var(--ac-muted)}
.ac-line .ac-clip{overflow:hidden;text-overflow:ellipsis;white-space:nowrap}
.ac-line .ac-more{color:var(--ac-muted);flex-shrink:0}
.ac-fit{width:44px;height:44px;border-radius:999px;border:2px solid var(--ac-brand);color:var(--ac-brand);display:flex;flex-direction:column;align-items:center;justify-content:center;flex-shrink:0}
.ac-fit b{font-size:14px;font-weight:600;line-height:16px}
.ac-fit span{font-size:9px;font-weight:500;line-height:10px;text-transform:uppercase;letter-spacing:.02em}
.ac-chips{display:flex;align-items:center;gap:6px;flex-wrap:wrap}
.ac-chip{display:inline-flex;align-items:center;gap:6px;height:28px;padding:0 10px;border-radius:999px;border:1px solid var(--ac-border);background:var(--ac-card);color:var(--ac-fg);font:inherit;font-size:12px;font-weight:500;cursor:pointer}
.ac-chip[aria-selected="true"]{background:var(--ac-brand);border-color:var(--ac-brand);color:var(--ac-on-brand)}
.ac-badges{display:flex;align-items:center;gap:6px;flex-wrap:wrap}
.ac-badge{display:inline-flex;align-items:center;height:22px;padding:0 8px;border-radius:6px;background:var(--ac-soft);border:1px solid transparent;font-size:12px;font-weight:600;line-height:16px;white-space:nowrap}
.ac-badge.ac-outline{background:transparent;border-color:var(--ac-border)}
.ac-tiles{display:grid;grid-auto-flow:column;grid-auto-columns:minmax(0,1fr);gap:8px}
.ac-tile{display:flex;align-items:center;gap:8px;padding:8px 10px;border:1px solid var(--ac-border);border-radius:8px;min-width:0}
.ac-tile i{width:28px;height:28px;border-radius:999px;display:grid;place-content:center;flex-shrink:0;background:var(--ac-ok-bg);color:var(--ac-ok-fg)}
.ac-tile.ac-warn i{background:var(--ac-warn-bg);color:var(--ac-warn-fg)}
.ac-tile.ac-neutral i{background:var(--ac-neutral-bg);color:var(--ac-neutral-fg)}
.ac-tile div{display:flex;flex-direction:column;min-width:0}
.ac-tile b{font-weight:500;overflow:hidden;text-overflow:ellipsis;white-space:nowrap}
.ac-tile span{font-size:12px;line-height:16px;color:var(--ac-muted);overflow:hidden;text-overflow:ellipsis;white-space:nowrap}
.ac-net{display:flex;flex-direction:column;gap:16px}
.ac-net[hidden]{display:none}
@media print{.ac-net[hidden]{display:flex!important}.ac-net[data-net]::before{content:attr(data-net);font:600 11px/1 ui-monospace,monospace;letter-spacing:.06em;text-transform:uppercase;color:var(--ac-muted)}.ac-card{break-inside:avoid}}
.ac-stats{display:grid;grid-auto-flow:column;grid-auto-columns:minmax(0,1fr);border-top:1px solid var(--ac-border);border-bottom:1px solid var(--ac-border);padding:12px 0}
.ac-stat{display:flex;flex-direction:column;gap:2px;align-items:center;text-align:center;padding:0 8px}
.ac-stat+.ac-stat{border-left:1px solid var(--ac-border)}
.ac-stat b{font-size:18px;font-weight:600;line-height:24px;letter-spacing:-.01em}
.ac-stat span{font-size:12px;line-height:16px;color:var(--ac-muted)}
.ac-thumbs{display:grid;grid-template-columns:repeat(3,minmax(0,1fr));gap:8px}
.ac-thumb{position:relative;display:block;aspect-ratio:1;border-radius:8px;overflow:hidden;background:var(--ac-tile)}
.ac-thumb img{position:absolute;inset:0;width:100%;height:100%;object-fit:cover}
.ac-play{position:absolute;left:50%;top:50%;transform:translate(-50%,-50%);width:28px;height:28px;border-radius:999px;background:rgb(0 0 0/.45);display:grid;place-content:center;color:#fff;pointer-events:none}
.ac-details{border-top:1px solid var(--ac-border);padding-top:12px;display:flex;flex-direction:column;gap:6px;color:var(--ac-fg)}
.ac-details:empty{display:none}
.ac-details dt{font-size:12px;color:var(--ac-muted)}
.ac-details dd{margin:0 0 4px}
.ac-chip:focus-visible,.ac-thumb:focus-visible{outline:2px solid var(--ac-brand);outline-offset:2px}
</style>
```

## Card template

Optional sections are marked with `<!-- if … -->` comments; drop the whole element when its
rule in the data table says so, and drop the comments themselves. Repeat `.ac-net` per channel.

```html
<article class="ac-card" aria-label="Creator {HANDLE} on {NETWORK}">
  <div class="ac-head">
    <div class="ac-av">
      <img src="{AVATAR}" alt="" width="56" height="56" loading="lazy" decoding="async" onerror="this.parentNode.classList.add('ac-noimg')">
      <span class="ac-ini" aria-hidden="true">{INITIALS}</span>
      <span class="ac-netbadge" title="{NETWORK}">{NET_ICON}</span>
    </div>
    <div class="ac-id">
      <div>
        <div class="ac-handle">{HANDLE}</div>
        <!-- if subtitle --><div class="ac-sub">{SUBTITLE}</div>
      </div>
      <!-- if topics --><div class="ac-line">{ICON_TAG}<span class="ac-clip">{TOPICS}</span><span class="ac-more">{TOPICS_MORE}</span></div>
      <!-- if audience --><div class="ac-line">{ICON_USERS}<span class="ac-clip">{AUDIENCE}</span></div>
    </div>
    <!-- if fit --><div class="ac-fit" title="Fit score"><b>{FIT}</b><span>fit</span></div>
  </div>

  <!-- if 2+ channels -->
  <div class="ac-chips" role="tablist" aria-label="Creator profiles" data-print="hide">
    <button type="button" class="ac-chip" role="tab" aria-selected="true" data-net="instagram" onclick="var c=this.closest('.ac-card');c.querySelectorAll('.ac-chip').forEach(function(b){b.setAttribute('aria-selected',b===this)},this);c.querySelectorAll('.ac-net').forEach(function(n){n.hidden=n.dataset.net!==this.dataset.net},this)">{ICON_INSTAGRAM}<span>{FOLLOWERS}</span></button>
    <!-- one button per channel; only the primary has aria-selected="true", the rest "false" -->
  </div>

  <!-- if badges -->
  <div class="ac-badges">
    <span class="ac-badge">{BADGE_1}</span>
    <span class="ac-badge">{BADGE_2}</span>
    <span class="ac-badge ac-outline">+{BADGE_MORE}</span>
  </div>

  <!-- if safety or sentiment -->
  <div class="ac-tiles">
    <div class="ac-tile {SAFETY_TONE}"><i>{ICON_SAFETY}</i><div><b>{SAFETY_TITLE}</b><span>{SAFETY_NOTE}</span></div></div>
    <div class="ac-tile {SENTIMENT_TONE}"><i>{ICON_SMILE}</i><div><b>{SENTIMENT_PCT}% positive</b><span>Comments</span></div></div>
  </div>

  <div class="ac-net" data-net="instagram">
    <!-- if stats -->
    <div class="ac-stats">
      <div class="ac-stat"><b>{STAT_1}</b><span>{STAT_1_LABEL}</span></div>
      <div class="ac-stat"><b>{STAT_2}</b><span>{STAT_2_LABEL}</span></div>
      <div class="ac-stat"><b>{STAT_3}</b><span>{STAT_3_LABEL}</span></div>
    </div>
    <!-- if thumbnails -->
    <div class="ac-thumbs">
      <a class="ac-thumb" href="{POST_URL}" target="_blank" rel="noopener" aria-label="{POST_ALT}"><img src="{THUMB}" alt="" loading="lazy" decoding="async" onerror="this.remove()"><!-- if video --><span class="ac-play">{ICON_PLAY}</span></a>
      <!-- three thumbs; fewer than three posts leaves the empty cells out -->
    </div>
  </div>

  <!-- when the flow has detail -->
  <dl class="ac-details">{DETAILS}</dl>
</article>
```

`{SAFETY_TONE}` and `{SENTIMENT_TONE}` are empty for success, `ac-warn`, or `ac-neutral`.
`{ICON_SAFETY}` is `{ICON_SHIELD_CHECK}` when brand safe and `{ICON_SHIELD_ALERT}` otherwise.
`{DETAILS}` is `<dt>`/`<dd>` pairs, for example `<dt>Angle</dt><dd>…</dd>`.

### Creator-ads details

A creator ad campaign's discovery card (**Creator discovery**, **Creator-ads mode**) puts the
ad figures in `{DETAILS}`, one `<dt>`/`<dd>` pair each, in this order and with these labels:

| Label | Value |
| ----- | ----- |
| Hook rate | Rate, one decimal |
| Talks to camera | From `detail.adFigures.talksToCamera`, which `atlas-camera-screen` writes: "{score}/100 ({n} posts)"; "Not enough analysed posts ({n})" when its `score` is null (under the campaign's minimum, `minPosts` in `match.talksToCamera`, default 20); "—" with no read |
| Reels interaction rate | Rate, one decimal |
| Past paid partners | Up to five names, comma separated |
| Partnership readiness | Ready, Partly, or Not yet |
| Views (Meta) | Number, card number format |
| Interactions (Meta) | Number, card number format |
| Reach (Meta) | Number, card number format |
| Engaged accounts (Meta) | Number, card number format |
| Category | One chip; add "matches your interest filter" or "outside your interest filter" when the search sent one |
| Contact route | Email on profile, Partnership messages on, or No route in Atlas |
| Meta recommends | One chip per ranking: High ad performance, Most ads experience, Similar brands. Leave the pair out when there are none |

Chips inside a `<dd>` are `<span class="ac-badge ac-outline">` in a `<span class="ac-badges">`.
Talks to camera aside, a figure Atlas does not hold reads "Not in Atlas", never a guess. Never add a period to views or
interactions ("30-day", "lifetime"): Atlas reports none. A TikTok card shows one line instead of the hook rate,
"Hook rate is not available on TikTok.", and still shows Talks to camera, which the camera screen
reads on every network. These labels are the only words the card shows; the
field names stay in the references.

## Icons

Paste as-is. 24px viewBox, stroke icons, `currentColor`.

| Placeholder | Size | SVG |
| ----------- | ---- | --- |
| `{ICON_INSTAGRAM}` (also `{NET_ICON}` at 13px) | 14 | `<svg width="14" height="14" viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="1.75" stroke-linecap="round" stroke-linejoin="round" aria-hidden="true"><rect x="2" y="2" width="20" height="20" rx="5"/><circle cx="12" cy="12" r="4"/><path d="M17.5 6.5h.01"/></svg>` |
| `{ICON_TIKTOK}` | 14 | `<svg width="14" height="14" viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="1.75" stroke-linecap="round" stroke-linejoin="round" aria-hidden="true"><path d="M16 3a5 5 0 0 0 5 5"/><path d="M16 3v12a5 5 0 1 1-5-5"/></svg>` |
| `{ICON_YOUTUBE}` | 14 | `<svg width="14" height="14" viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="1.75" stroke-linecap="round" stroke-linejoin="round" aria-hidden="true"><rect x="2" y="5" width="20" height="14" rx="4"/><path d="m10 9 5 3-5 3z"/></svg>` |
| `{ICON_TAG}` | 14 | `<svg width="14" height="14" viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="1.5" stroke-linecap="round" stroke-linejoin="round" aria-hidden="true"><path d="M12.586 2.586A2 2 0 0 0 11.172 2H4a2 2 0 0 0-2 2v7.172a2 2 0 0 0 .586 1.414l8.704 8.704a2.426 2.426 0 0 0 3.42 0l6.58-6.58a2.426 2.426 0 0 0 0-3.42z"/><circle cx="7.5" cy="7.5" r=".5"/></svg>` |
| `{ICON_USERS}` | 14 | `<svg width="14" height="14" viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="1.5" stroke-linecap="round" stroke-linejoin="round" aria-hidden="true"><path d="M16 21v-2a4 4 0 0 0-4-4H6a4 4 0 0 0-4 4v2"/><circle cx="9" cy="7" r="4"/><path d="M22 21v-2a4 4 0 0 0-3-3.87"/><path d="M16 3.13a4 4 0 0 1 0 7.75"/></svg>` |
| `{ICON_SHIELD_CHECK}` | 14 | `<svg width="14" height="14" viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="1.5" stroke-linecap="round" stroke-linejoin="round" aria-hidden="true"><path d="M20 13c0 5-3.5 7.5-7.66 8.95a1 1 0 0 1-.67-.01C7.5 20.5 4 18 4 13V6a1 1 0 0 1 1-1c2 0 4.5-1.2 6.24-2.72a1.17 1.17 0 0 1 1.52 0C14.51 3.81 17 5 19 5a1 1 0 0 1 1 1z"/><path d="m9 12 2 2 4-4"/></svg>` |
| `{ICON_SHIELD_ALERT}` | 14 | `<svg width="14" height="14" viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="1.5" stroke-linecap="round" stroke-linejoin="round" aria-hidden="true"><path d="M20 13c0 5-3.5 7.5-7.66 8.95a1 1 0 0 1-.67-.01C7.5 20.5 4 18 4 13V6a1 1 0 0 1 1-1c2 0 4.5-1.2 6.24-2.72a1.17 1.17 0 0 1 1.52 0C14.51 3.81 17 5 19 5a1 1 0 0 1 1 1z"/><path d="M12 8v4"/><path d="M12 16h.01"/></svg>` |
| `{ICON_SMILE}` | 14 | `<svg width="14" height="14" viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="1.5" stroke-linecap="round" stroke-linejoin="round" aria-hidden="true"><path d="M7.9 20A9 9 0 1 0 4 16.1L2 22Z"/><path d="M8 13s1.5 2 4 2 4-2 4-2"/><path d="M9 9h.01"/><path d="M15 9h.01"/></svg>` |
| `{ICON_PLAY}` | 12 | `<svg width="12" height="12" viewBox="0 0 24 24" fill="currentColor" aria-hidden="true"><polygon points="6 3 20 12 6 21 6 3"/></svg>` |

`{NET_ICON}` is the primary network's icon at `width="13" height="13"` and `stroke-width="2"`.

## Markdown fallback

For a host that draws no widget, when the user asks to see cards. One block per creator, same
leave-out rules, post links and no images:

```markdown
**@{HANDLE}** · {SUBTITLE} · Fit {FIT}
{NETWORK} {FOLLOWERS} · {STAT_2_LABEL} {STAT_2} · {STAT_3_LABEL} {STAT_3}
{SAFETY_TITLE} ({SAFETY_NOTE}) · {SENTIMENT_PCT}% positive comments
{BADGE_1} · {BADGE_2} · Recent: [post 1]({POST_URL}) · [post 2]({POST_URL}) · [post 3]({POST_URL})
```

Then offer the three actions as one line: "Reply 'draft outreach', 'add to a shortlist', or
'save' for any of these."

## Rules

- Never fabricate a number, badge, or image. A missing field removes its section; the rules
  above are the only derivations allowed.
- Never show an internal id, slug, field name, or tool name on a card. Flow text copied into
  `{DETAILS}` (rationale, risk flags) often quotes field names: rewrite them as plain words
  ("past brand partners list", not `instagram.pastBrandPartnershipPartners`).
- On a page, every image is embedded as a data URI (see **Images**), and a remote CDN URL never
  appears in page HTML. Pages note once in the footer that images are a snapshot.
- In chat, no image data: never a data URI in a reply, a tool call, or an agent's summary. Cards
  in chat are drawn by the host from Atlas's own tools, or written as the Markdown fallback.
- One card per person, not per channel. Two hits that are the same person (the same
  `channels` entry) render once.
- Escape every value that comes from Atlas or the web (`&`, `<`, `>`, `"`, `'`) before placing
  it in the template.
