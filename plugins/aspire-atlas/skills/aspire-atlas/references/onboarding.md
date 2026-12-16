# Onboarding

A new organization, a profile with no connected account, or the `setup` argument. Steps run in
order; a step already done is skipped. Every question and write follows `SKILL.md`, **Questions
and writes**. A bold section name is another part of this skill (`SKILL.md`, **Sections**).

## Contents

- [1. The brand profile](#1-the-brand-profile)
- [2. Connect accounts](#2-connect-accounts)
- [3. Brand questions](#3-brand-questions)
- [4. Hashtags](#4-hashtags)
- [5. Close](#5-close)

## 1. The brand profile

1. Ask the brand name: "What is the brand name, as customers know it?" Options: the organization's
   name without a trailing "'s Organization" or emoji; the user's company when known; "Test brand".
2. Ask the website: "What is {name}'s website? Type the domain." Options: Find it on the web / No
   website yet. "Find it on the web" runs one or two searches and shows the site with its source;
   it is used only once the user confirms. In an agency's organization, never offer the
   organization's own site.
3. Confirm: "Create a profile for **{name}** ({domain}) in {organization}?" Options: Yes, create it
   (Recommended) / Change the name / Change the website. Only on Yes, call `create_profile` with
   `name`, `asOrganizationId` and `website` when there is one. The same name again returns the
   existing profile, so a retry is safe. A slug with a number suffix means another profile held the
   plain one: say so in one line.
4. A profile with no `website` (from `get_brand_context`'s `website`, `source` `profile`): ask step 2,
   then save it with `update_profile` after its confirmation. Owners and admins can; for anyone else
   use it for this run only and say why.

## 2. Connect accounts

1. Ask (multiSelect): "Which accounts do you want to connect to {brand}?" Options: Instagram
   (Recommended) (channel `meta`, a Meta sign in) / TikTok (channel `tiktok`). Atlas searches
   Instagram and TikTok; other networks are connected at atlas.aspire.io.
2. Per channel, call `connect_channel` with `channel` and `asProfileId`. Where it draws its connect
   panel, say its line (**Atlas tools**, **After a widget**). Where it draws none, give the
   `connectUrl` on its own line as plain text: "Open this link to sign in to {network}, then come
   back here."
3. Call `connect_channel` again with only `elicitationId`. Each call waits about 30 seconds; keep
   calling until the status is final or its `message` says to stop and check with the user. Never
   restart with `channel` on a timeout: that issues a second link. Say nothing while waiting but
   one "Still waiting on the {network} sign in." after a timeout. Ask no other question meanwhile.
4. Awaiting selection: give the `resultUrl` the same way. Final statuses:
   - `complete`: name each linked account by handle. `none-linked` means nothing was connected;
     `partially-linked` names each failed account and its reason.
   - An account with error `already-linked` belongs to another profile (`alreadyLinkedTo` names
     it). Say so; it can be moved at atlas.aspire.io. Nothing here disconnects an account.
   - `denied-at-provider`: the network declined. Offer a fresh link (start again with `channel`).
   - Anything else: the network's reason, then offer to retry or go on with the other channels.
5. Ask no brand question before one channel is `complete` with a linked account. With none, ask:
   Try connecting again (Recommended) / Connect later. "Connect later" ends with "Run /aspire-atlas
   setup when you're ready."

## 3. Brand questions

1. Read brand memory once: `get_brand_context` with `asProfileId` and `includeSuperseded: true`
   (paged with `search_calibrations` when `truncated`). A question is handled, and skipped, when the
   read holds a record on its key (any `competitor:`, `redline:` or `partner:` key for 3, 5 and 6),
   `decline:{slug}`, or `gap:{slug}`. Never call `get_onboarding_form`.
2. Ask each open question, one per call, and save the answer right away with `append_calibration`,
   `provenance: "interview"`; the answer to the question is its confirmation, because each question
   says "Saved to {brand}'s Atlas memory." in its text. "web" questions add "Research it on the
   web": show 3 to 6 findings with sources, then ask Record / Edit / Discard; record with
   `provenance: "web"` and `sourceRef`, an edited version with `"interview"`.

| # | slug | Question | Options | web | kind, key |
| - | ---- | -------- | ------- | --- | --------- |
| 1 | `brand-summary` | What does {brand} sell, and to whom? | Consumer or DTC brand / B2B software or service / Skip | yes | `brand_fact` `brand:summary`, section `brand_summary` |
| 2 | `relationship` | What is your relationship to {brand}? | In-house marketer / Agency for the brand / Founder or owner | no | `user_fact` `user:primary-contact` |
| 3 | `competitors` | Which competitors should Atlas watch most closely? | I'll type their handles / Not sure yet / Skip | yes | `competitor` `competitor:{handle}` per handle, tier `a` |
| 4 | `goal` | Main goal for social over the next 90 days? | Awareness and reach / Creator partnerships / Campaign measurement / Competitive tracking | no | `brand_fact` `brand:business-context`, section `business_context` |
| 5 | `hard-nos` | Any hard no's Atlas should enforce: topics, creators or content to block or escalate? | I'll describe them / Standard brand safety only / Skip | no | `red_line` `redline:{slug}` per rule, with its action <!-- red-line-check: writes the brand's own red lines --> |
| 6 | `partners` | Which creators already work with {brand}? | I'll type their handles / Find them in {brand}'s posts / None yet / Skip | yes | `partner` `partner:{handle}` per handle |
| 7 | `tracking` | Which hashtags should Atlas always track? | I'll type them / The brand name and handle only / Skip | yes | `brand_fact` `brand:tracking-scope`, section `brand_context`, plus **4** |

- "Skip" saves kind `decline`, key `decline:{slug}`. "Not sure yet", "Standard brand safety only" and
  "None yet" save kind `brand_fact`, key `gap:{slug}`, section `limits_and_gaps`, `provenance:
  "known-absent"`.
- Handles are saved lowercase without the `@` in keys, and shown with the `@`.
- 6, "Find them": `search_posts` on the brand's own posts for tagged accounts and collab words;
  show the list and save only the handles the user picks.

## 4. Hashtags

On question 7's tags, or when asked: confirm "Track {tags} on {networks} for {brand}?", then call
`add_hashtags` with `hashtags` and `networks` (`instagram`, `tiktok`). TikTok tracks only tags it
offers the account, matched exactly: read `list_available_hashtags` (`network: tiktok`) first, name
any tag it does not offer, and send TikTok its own spelling in a call of its own. Report each row's
`state` in plain words: `registered` tracking now; `pending`, `cap-blocked`, `ineligible` saved and
starting on their own (with `no-creator-auth`, `no-account` or `no-username`, once the account is
reconnected); `no-channel` saved until an account on that network is connected;
`search-window-full` not saved, try again after its `retryAfter` date; `error` with `invalid-input`
not saved. Any other `error`: read `list_hashtags`; add it again once only when it is not listed.

## 5. Close

One line on what was saved, then one `AskUserQuestion`, header "Next": Review {brand}'s accounts
(Recommended) (**Listening**, Account review) / Set up the insights reports (**Reports**) / Track
competitors (**Listening**) / Done for now.
