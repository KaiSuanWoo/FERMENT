# FERMENT Design System: Soft Tactile Pastel

> Extracted from Google Stitch project "Soft Tactile Pastel - PRD"

---

## Visual Identity & Philosophy

FERMENT is designed to be a "low-friction, high-comfort" environment for neurodivergent brains. The aesthetic — **Soft Tactile Pastel** — uses claymorphism and pillowy elevations to make the digital interface feel physical, safe, and approachable. There are no sharp edges or harsh shadows, reducing visual anxiety and executive load.

---

## Design Tokens

### Color Palette

The palette uses warm, desaturated pastels that feel "edible" and comforting.

> **Note:** Specific hex values were defined in the Stitch screen designs, not in the DESIGN.md text. The following colors were extracted from the UI screens:

| Role | Hex | Name |
|------|-----|------|
| Primary | `#F8C5C1` | Salmon Pink / Blush Pink |
| Secondary | `#B66D65` | Warm Brown |
| Tertiary | `#00A58D` | Teal |
| Background | Light warm cream/off-white | — |
| Completed | Soft Sage green | — |
| Connector | Buttercream | — |

### Typography

Soft, rounded fonts with high legibility.

- **Headings:** `Quicksand` (Bold / 700). Used for titles and primary calls to action.
- **Body:** `Nunito` (Semi-Bold / 600). Used for all descriptive text and labels.
- **Micro-copy:** `Nunito` (Extra-Bold / 800). Used for tiny labels that need high clarity.

---

## Elevation & Shapes (Claymorphism)

The core of the "Soft Tactile" feel.

- **Radius (Card):** `32px` (Pillowy and rounded).
- **Radius (Pill):** `9999px` (Buttons and circular nodes).
- **Shadow (Outer):** `6px 6px 14px rgba(210, 195, 195, 0.4), -6px -6px 14px rgba(255, 255, 255, 0.9)`.
- **Shadow (Inner/Pressed):** `inset 4px 4px 8px rgba(210, 195, 195, 0.3), inset -4px -4px 8px rgba(255, 255, 255, 0.8)`.
- **Border:** `2px solid #FFFFFF` inset on all primary surfaces to simulate a glossy clay highlight.

---

## Component Guidelines

### 1. Task Nodes (The Dungeon)

Nodes represent micro-steps. They should pulse when active and "dent" (inner shadow) when tapped.

- **Active:** Blush Pink with outer shadow.
- **Completed:** Soft Sage with inner shadow.
- **Connector:** 8px thick dotted line in Buttercream.

### 2. Interaction Surfaces (The Cauldron)

Large, centered targets. The primary mic button is the most tactile element in the app, designed to be "squeezed" (held).

### 3. Sliders (Spicy Level)

Sliders use an "inset track" look. The thumb should be a large, draggable circle that feels like it has physical weight.

### 4. Focused Modals (Micro-Step)

Bottom-aligned cards that blur the background, removing all competing stimuli to help the user focus on exactly ONE action.

---

## Animation Principles

- **Bouncy:** Use spring physics for all transitions (no linear movement).
- **Organic:** Elements should "grow" or "inflate" into view rather than fading.
- **Feedback:** Every tap should result in a physical-feeling change (depression or pop).

---

## Stitch Screen Designs

The following screens were designed in Google Stitch for this project:

1. **The Dungeon** — Dungeon map view with task nodes connected by dotted paths
2. **The Cauldron** — Voice input screen with large central mic button
3. **Spicy Level** — Calibration slider for task difficulty (1–5)
4. **Micro-Step** — Focused task view modal for individual action steps
5. **Prototype** — Interactive flow connecting all screens

> Screenshots of these screens were captured during the Stitch session. The .zip export of the full Stitch project was downloaded to the user's Mac.

### Screen Details (from visual inspection)

**The Dungeon (Map):**
- Light cream/off-white background
- Connected task nodes along a winding dashed path (Buttercream color)
- White circular nodes with icons (hanger, dresser) for incomplete tasks
- Salmon pink/red node for active task ("Sort laundry")
- Sage green node with checkmark for completed tasks
- Large salmon pink "+" floating action button at bottom

**The Cauldron (Voice Input):**
- Clean white background
- "The Cauldron" header, "What's on your mind?" as main heading
- Large salmon pink circle mic button (central, dominant)
- Subtle pink decorative circles in background
- "Hold to start brain-dumping" instruction text below mic
- X close button in top-left

**Spicy Level (Calibration):**
- White/light background with back arrow
- "How spicy?" heading with "Adjust how we break down your goal." subtext
- Large circular face illustration (neutral expression) as visual indicator
- Slider track from "Extra Mild" to "Spicy" with dot stops
- Salmon pink thumb on slider
- Large salmon pink "Brew My Map" CTA button with icon

**Micro-Step (Task View):**
- Blurred sage/green-tinted background (from the dungeon map behind)
- Bottom-aligned white card modal
- "STEP 1 OF 3" overline label
- "Grab a trash bag" as the focused micro-step text
- Large sage green pill "Done!" button with checkmark
- "I can't do this right now" escape text link below

---

## Stitch PRD Overview

**The Pitch:** FERMENT transforms overwhelming goals into approachable micro-steps through voice AI, visualized as a comforting, bouncy dungeon map. It removes the executive dysfunction barrier by doing the breaking-down for you in a low-pressure, tactile environment.

**For:** ADHD and neurodivergent individuals who experience task paralysis and need goals broken down into impossibly small, friction-free steps.

**Device:** Mobile

**Design Direction:** Soft, tactile claymorphism with warm, comforting pastels, pillowy shadows, and generously rounded, bouncy elements that feel safe to touch.
