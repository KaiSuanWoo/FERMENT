# Agent: Stitch Design Reference

**Type:** Direct MCP tool calls (no subagent needed — use in parent conversation)  
**Purpose:** Pull the canonical Stitch design spec for any FERMENT screen before implementing it.

**When to run:** At the start of any screen implementation or visual redesign. Always check Stitch before writing UI code.

---

## Workflow

```
1. List screens in the FERMENT Stitch project
2. Get the target screen (HTML + screenshot URL)
3. WebFetch the HTML for layout/CSS details
4. Compare to docs/FERMENT_Stitch_DESIGN.md for token reference
```

---

## Step 1: Get Screen List

```
Tool: mcp__stitch__list_screens
projectId: "6660927489444798818"
```

---

## Step 2: Get Target Screen

```
Tool: mcp__stitch__get_screen
name: "projects/6660927489444798818/screens/<SCREEN_ID>"
projectId: "6660927489444798818"
screenId: "<SCREEN_ID>"
```

Returns:
- `screenshot.downloadUrl` — render of the design
- `htmlCode.downloadUrl` — full HTML/CSS implementation

---

## Step 3: Fetch HTML Details

```
Tool: WebFetch
url: <htmlCode.downloadUrl>
prompt: "Extract layout, CSS, colors, component sizes, animation values, and any interaction states."
```

---

## Screen ID Reference

| Screen | ID |
|--------|----|
| The Ferment (map) | `707366b0cc49436ab82a851a072357d1` |
| The Cauldron (voice input) | `676edffc31a143ed88fc83d9e0113f10` |
| Spicy Level (calibration) | `906bb28e429a4ebb958ca059283fe857` |
| Micro-Step (task modal) | `dc06f2456cf94153805a4591b5ca2aa4` |

---

## Design Source Priority

```
Stitch (MCP) > FERMENT_Stitch_DESIGN.md > Figma
```

- **Stitch MCP** — canonical, always current
- **[docs/FERMENT_Stitch_DESIGN.md](../../docs/FERMENT_Stitch_DESIGN.md)** — written summary, may lag Stitch
- **Figma** (file `r0DqLC47Oi6DfJx5qEYym8`) — layout reference only; **ignore its colors** (outdated dark theme)

---

## What to Extract from Stitch HTML

Look for these in the HTML/CSS:

| Token | Where to find |
|-------|--------------|
| Node sizes | `.frame()` or `width`/`height` on circles |
| Shadow values | `box-shadow` CSS |
| Colors | CSS custom properties or inline styles |
| Font sizes | `font-size`, `font-weight` |
| Animation | `animation`, `transition`, `stroke-dasharray` |
| Corner radius | `border-radius` |
| Spacing | `padding`, `margin`, `gap` |

---

## Figma Alternative

If Stitch is unavailable:
```
Tool: mcp__claude_ai_Figma__get_design_context
fileKey: "r0DqLC47Oi6DfJx5qEYym8"
```
Reminder: ignore Figma colors — they reflect an outdated dark "spice" theme. Use only for structure/layout.
