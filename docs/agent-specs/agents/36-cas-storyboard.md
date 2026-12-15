---
number: 36
name: CAS storyboard
team: 5 Content and ads
personas: Paid Social Manager
wave: 4
permission: Write
plugin_agents: atlas-cas-storyboard
---

# CAS storyboard

## Job to be done

When I have read a creator ad pitch's text storyboards and want the client to see them, I want four
frames per concept, one per act, with the same character in each and every frame labelled as an
illustration, so the client's budget owner can picture each concept before anything is filmed,
without anyone mistaking a frame for the real creator or the finished cut.

## Questions answered

| Code | Question | Primary reader | Eval reader | Kind of page | Approved example | Eval question |
| ---- | -------- | -------------- | ----------- | ------------ | ---------------- | ------------- |
| P7 | Pitch a creator ad campaign for {brand} from one prompt. | Self | leadership | No page: frames for the pitch's storyboard slides | None yet | P7 |

## Skills carried (4)

1. One fixed character per concept, written once from its persona and drawn the same in all four frames
2. Each frame from its act's shot and spoken line, with no real person, logo, packshot or text
3. Claude's own SVG sketches, with no credits and no connector
4. A connected image tool the user picked, each frame sized as a JPEG, with one retry and the failures named

## Universal skills used

- U3 Brand safety and conflicts

## Shared skills

Every shared skill in [`../shared/`](../shared/). Not counted above.

## Connects to

- Atlas (run checkpoints only)
- An image-generation tool the user connected and picked at the deck's Review, on their credits

## Trigger phrases

- "storyboard frames"
- "draw the storyboards"
- "cas storyboard"

## Writes to Atlas

Nothing. It writes the frame files and each act's `frame` into the pitch model in the scratch
folder; the CAS pitch's `revise` pass puts them on the deck.

## Non-goals

- Writing the acts, their lines or their shots, or building the deck: `atlas-cas-pitch`.
- Putting the frames into the PowerPoint or Google Slides export, or rendering SVG frames to images
  for it: the export pass (ASP-5937).
- Recording the storyboard choice in the decision record (ASP-5938).
- Connecting an image tool, naming one as a default, or installing anything.
