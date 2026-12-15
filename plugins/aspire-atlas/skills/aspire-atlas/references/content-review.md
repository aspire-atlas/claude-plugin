# Content review

Checks one post or draft against its brief, the brand's guidelines and brand safety, before it
goes live or after it is published. It judges the content, never the person who made it.
Interactive only: with no `AskUserQuestion`, say a review needs a person to supply the post, and
stop. A bold section name is another part of this skill (`SKILL.md`, **Sections**).

## Contents

- [1. Setup](#1-setup)
- [2. Per review](#2-per-review)
- [3. The checks](#3-the-checks)
- [4. Seeing the video](#4-seeing-the-video)
- [5. Verdict](#5-verdict)
- [6. Feedback](#6-feedback)
- [7. Findings](#7-findings)

## 1. Setup

Read brand memory once (`get_brand_context`, `includeSuperseded: true`). Setup is done when
`review:verdict-rule` and `review:disclosure` are saved and `review:brand-rules` and
`review:safety-scope` are saved or declined. Ask the missing ones, one per call, then confirm once:
"Save this review setup for {brand}? Every teammate's reviews will use it." Write each as
`guideline`, `concern: "requirement"`, `appliesTo: ["content-review"]`, `provenance: "interview"`.

| # | Question | Options | key |
| - | -------- | ------- | --- |
| C1 | When should a review stop a post? | A red line or a missed must-include blocks it (Recommended) / Only red lines block / Never block; I decide | `review:verdict-rule` |
| C2 | How must paid content be disclosed? | Paid-partnership label plus #ad in the caption's first line (Recommended) / The label only / Our own wording (type it) | `review:disclosure` |
| C3 | Beyond what's saved, what brand rules should every review check? | The saved guidelines only (Recommended) / Research our public brand guidelines on the web / I'll list them | `review:brand-rules` |
| C4 | How strict is the brand safety screen? | Standard: the industry categories, block only on our red lines (Recommended) / Family-safe: also alcohol, mild profanity and risky stunts / Our own list | `review:safety-scope` |

C1 says so when no brand red line (**Atlas tools**, Calibration kinds) is saved. C4: call
`get_brand_instruction` with `agentType: "brand_safety"` first and offer a saved instruction as the
first option. C3 and C4 may be declined (kind `decline`, same key).

## 2. Per review

1. "Which brief should the post be checked against?" A campaign saved in Atlas (when a
   `campaign:*-brief` exists) / Paste or attach the brief. A campaign's brief is its `-brief` and
   `-criteria` records.
2. "What are we reviewing?" A creator's draft (attach the media, paste the caption) / A published
   post (paste the link). A pasted link only picks the post: `search_posts` on its `url` first. When
   Atlas does not hold it, ask before any fetch, header "Fetch": "Atlas doesn't hold this post yet.
   Fetch it now? Fetching it may use Atlas credits." Fetch / Paste the caption and media instead /
   Stop. Only Fetch is the approval: one `lookup_posts` with that item and `creatorDeepAnalysis`
   `false`.
3. "Review {post} against {deliverable}? Findings are saved to {brand}'s Atlas memory." Run the review
   (Recommended) / Change the brief or the post. Run only on the first option.

The brief becomes one deliverable: `format`, `angle`, `mustInclude[]`, `avoid[]`, `hashtags[]`,
`mentions[]`, `cta`, `link`, `postWindow`, `disclosure`, `successTarget`. A field the brief does
not give is "not specified", never filled from memory.

## 3. The checks

Each check is Pass, Flag, Fail or Can't check, with its evidence (a quoted caption line, a frame
and its time, or a field and its value); each Flag and Fail carries one suggested fix; a Can't check
says what would make it possible.

1. **The brief**, one check per field given: format and length; the angle in the first 3 seconds or
   the first caption line; each must-include and each avoid item; hashtags and mentions spelled
   right; the CTA and link (a link in an Instagram feed caption is a Flag); the post window
   (published posts); rights (always Can't check); the success target (published posts 72 hours old
   or more).
2. **Brand guidelines.** Each `guideline` whose `appliesTo` is empty or names content or
   `content-review` (never the flow-owned keys **Atlas tools**, Calibration kinds, lists), one check
   each; `review:brand-rules`, one per line; the brand's voice fact; saved competitors in the
   caption, mentions, on-screen text or in frame (a Fail); claims (health, safety, price, "best",
   "#1", before and after) are a Flag unless the brief backs them; every `review:lesson-*`, marked on
   the call it changed.
3. **Brand safety.** Each brand red line and `review:rule-*` hard rule as its own check: `block`
   fails the post, `flag` flags it, `escalate` flags it and names the primary contact. C4's scope
   and the saved brand safety instruction. The industry categories (as **Vetting**, The checks,
   lists them), citing `analysis.brandSafety` beside your own read. Disclosure against
   `review:disclosure`, visible without tapping "more"; a paid post with none is always a Fail. The
   creator's own posts from the last 30 days that hit a `block` rule (one semantic `search_posts`
   per rule, limit 5) are listed apart, as facts with links; they do not change the post's verdict.

## 4. Seeing the video

Visual checks rest on frames you viewed yourself; a cover image is one frame, not the clip. Work in
a folder of the review's own. A published post's video is saved from its `media` URL; a draft uses
the attached file. Take frames with `ffmpeg` (`-ss {t} -frames:v 1`, 540px wide) or, when it is
missing, OpenCV in Python; with neither, view the cover only and every visual check past it is
"Can't check (no frame extractor)". Frames: every 3 seconds from 0.5, 30 at most, one a second
before the end, plus 0.5, 1.5 and 2.5 seconds for the opening and ±1.5 seconds around each Fail or
Flag. List the times viewed. Spoken checks rest on `analysis.transcript` ("per Atlas transcript")
or a transcript the user gave; with neither, Can't check. `analysis.overlayText` cross-checks
on-screen text; the frames win when they disagree. A bleeped word still counts as profanity.

## 5. Verdict

C1 decides, or its first option when none is saved.

| Verdict | When |
| ------- | ---- |
| Do not post | A `block` red line or hard rule fails, whatever C1 says |
| Revise and resubmit | Something C1 blocks on failed, or a paid post lacks its disclosure |
| Approve with edits | Flags only, or fails C1 treats as advice |
| Approve | Every check passes or is Can't check for a stated reason |

Over a third of checks Can't check: the verdict is at most "Approve with edits", and the first edit asks
for what was missing. When rules disagree, red lines win, then disclosure, the brief, lessons,
guidelines; name the conflict. Each Flag, Fail and Can't check carries a severity: Critical (a
`block` rule or missing disclosure), High (another Fail), Medium (a Flag), Unknown (Can't check on a
safety check), Low (other Can't check). The answer in chat: the verdict, the required edits, what
could not be checked, and an offer to draft the edit notes for the creator.

## 6. Feedback

| # | Question | Options |
| - | -------- | ------- |
| F1 | What's your call on this post? Your answer is saved to Atlas so future reviews learn from it. | Agree with the review / Approve it anyway (too strict) / It needs more changes (too lenient) / The review missed something |
| F2 | Which calls were off? (multiSelect, after any F1 but "Agree") | Up to four checks, each with one line of evidence |
| F3 | Save this for future reviews: *"{lesson}"*? | Save as a review lesson (Recommended) / Just this post / Propose it as a hard rule |
| F4 | Apply any of these to every content review? Hard rules apply to every review in {organization}, for every brand, and can block a post. (multiSelect) | Up to four proposed rules, each with its action (blocks or flags) |

- F1 saves a `feedback` finding (7). The lesson is written by you in one sentence and shown in F3.
- F3: `guideline`, key `review:lesson-{slug}`, `concern` `preference` when it relaxes a check and
  `requirement` when it tightens one, the lesson with its `runKey` and one evidence line. A lesson
  that contradicts a saved one replaces it, with the supersede confirmation.
- F4 proposals come from brief items that are brand policy, the user's "always" or "never"
  corrections, and F3's third option; never one already saved. Each picked rule is saved as kind
  `red_line`, key `review:rule-{slug}`, `detail` `{action, severity: "hard", appliesTo:
  ["content-review"], body}`. <!-- red-line-check: writes content review's own hard rules -->
- A correction to a red line, a hard rule or the disclosure rule is never a lesson: offer the
  supersede or retract confirmation (**Atlas tools**, Destructive tools) on that record instead.

## 7. Findings

`append_insights`, `runKey` `content-review-{profile}-{handle}-{YYYY-MM-DD}-{ref}` (`{ref}` the post's
shortcode, or `draft-{HHMM}`), role `account_review`. A published post anchors on the post
(`entityKind` `post`, its `externalId`); a draft on the creator's account, or the brand's own when
Atlas does not hold the creator (never fetched for this). Findings: the verdict (`went_well` for
Approve, else `needs_improvement`, `findingType` `verdict`, with `verdict`, `counts`,
`openEdits`, `hardRuleHits[]`, `reviewedAt`, `permalink`); each Fail and Flag (`needs_improvement`,
`check`); each required edit (`action_item`, `high` for a Fail and `medium` for a Flag, `edit`); an
earlier edit this post now passes (`went_well`, `close`, `detail.closes` its `idempotencyKey`); F1
(`feedback`, with `userVerdict` and the user's words). `reviewedAt` is one UTC time from the shell
clock for every finding of the review.
