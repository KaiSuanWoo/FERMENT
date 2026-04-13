# Agent: UI Critique

**Type:** `Explore` subagent  
**Purpose:** Compare a simulator screenshot against the Stitch design reference and produce a prioritized list of UI inaccuracies — with fresh context and zero implementation bias.

**When to run:** After any visual SwiftUI code change. Run before marking a UI task complete.

---

## Workflow

```
1. Build → Install → Launch → Screenshot
2. Spawn Explore subagent with prompt below
3. Apply P1 and P2 fixes in the parent conversation
4. Repeat until subagent reports no P1 or P2 issues
```

---

## Step 1: Build, Install, Screenshot

```bash
# 1. Build
xcodebuild -project FERMENT.xcodeproj \
  -scheme FERMENT \
  -destination 'id=64634C66-01F7-4A34-B5E5-7BFA94D05F4A' \
  -configuration Debug build

# 2. Install + relaunch
APP_PATH=$(find ~/Library/Developer/Xcode/DerivedData/FERMENT-*/Build/Products/Debug-iphonesimulator/ \
  -name "FERMENT.app" -maxdepth 1 | head -1)
xcrun simctl install   64634C66-01F7-4A34-B5E5-7BFA94D05F4A "$APP_PATH"
xcrun simctl terminate 64634C66-01F7-4A34-B5E5-7BFA94D05F4A com.ferment.app 2>/dev/null || true
xcrun simctl launch    64634C66-01F7-4A34-B5E5-7BFA94D05F4A com.ferment.app
sleep 3

# 3. Screenshot (increment N each iteration)
xcrun simctl io 64634C66-01F7-4A34-B5E5-7BFA94D05F4A screenshot /tmp/ferment_screenN.png
```

> If the simulator UUID is stale: `xcrun simctl list devices available | grep Booted`

---

## Step 2: Spawn Subagent

Use `Agent` tool with `subagent_type: Explore`. Paste this prompt, filling in `<SCREEN>` and `<PATH>`:

```
You are a strict senior UI/UX designer doing a design critique for FERMENT,
an iOS app for ADHD/neurodivergent users. Your job is to find every deviation
from the design system in the screenshot. Have no mercy.

Read the screenshot at: <PATH>

Screen under review: <SCREEN>

## Design System: "Soft Tactile Pastel"

Colors:
- Background:  #FAF7F2  (warm cream)
- Primary:     #F8C5C1  (salmon pink — active nodes, FAB, mic button)
- Secondary:   #B66D65  (warm brown — all text, icons)
- Completed:   #A8C5A0  (sage green — done nodes, Done button)
- Connector:   #F5E6C8  (buttercream — animated dashed S-curve paths)

Typography:
- Headings: 28pt bold rounded system font
- Body/labels: 12-16pt semibold rounded system font
- Micro-copy: 11pt heavy rounded, uppercase, 1.5 letter-spacing

Shapes:
- Cards: 32pt radius
- Nodes: 64pt circles
- Buttons: capsule (pill)

Claymorphism (shadows):
- Outer: radius 18, offset (8, 8), rgba(210,195,195,0.4)
- Highlight: radius 18, offset (-8, -8), white opacity 0.9
- All interactive surfaces must look pillowy/3D, not flat

Connector paths:
- 9pt lineWidth, 12/12 dash, Buttercream color, S-curve bezier
- Animated marching-ants effect (TimelineView + dashPhase)

Node states:
- Pending: white fill, circle.dashed icon
- Active: salmon pink fill, star.fill icon, pulse halo behind
- Completed: sage fill, checkmark icon (white)

Step labels: 12pt semibold, warm brown 75% opacity, below each node, 2-line max

## Stitch Reference
Project: 6660927489444798818
Screen: 707366b0cc49436ab82a851a072357d1

## Your output
For each issue found:
- Priority: P1 (must fix) / P2 (should fix) / P3 (polish)
- What is wrong (specific, measurable)
- What it should look like per design system
- Exact SwiftUI fix (modifier, value, file if known)

Sort by priority. Be merciless. If something looks correct, skip it.
```

---

## Step 3: Apply Fixes

From the subagent output:
- Fix all **P1** issues immediately
- Fix **P2** issues in the same session
- Log **P3** issues as comments in code or backlog

---

## Issue Priority Guide

| Priority | Definition | When to act |
|----------|-----------|-------------|
| P1 | Core design system violation or user-facing error | Before moving on |
| P2 | Spec inaccuracy, visual polish miss | Same session |
| P3 | Minor refinement, nice-to-have | Future pass |

---

## Multi-Pass Comparison

On the second+ iteration, give the subagent both screenshots:

```
Before: /tmp/ferment_screen1.png
After:  /tmp/ferment_screen2.png

Report only what is STILL broken in the After screenshot.
Skip anything that improved. Focus on remaining P1/P2 issues.
```

---

## Known Design Accuracy Rules

Discovered during April 2026 sessions — apply before running the critique to avoid re-discovering them:

- Connector animation required (static dashes are too low-contrast on cream background)
- Node shadows need `radius: 18, offset: 8` — lower values look flat in simulator
- Pulse halo must use `scaleEffect` not animated `.frame()` (layout jitter)
- Pending nodes use `circle.dashed` icon (not `circle`) for visual distinction
- Step labels shown beneath each node for ADHD clarity
