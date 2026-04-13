# CLAUDE.md

This file provides guidance to Claude Code (claude.ai/code) when working with code in this repository.

# FERMENT

Voice-to-action habit stacking app for ADHD/neurodivergent users. Spoken goals → AI micro-step decomposition → "The Ferment" map visualization. iOS native, SwiftUI.

---

## Skills & Agents

Before implementing any feature, check these first:

| Situation | Resource |
|-----------|----------|
| Implementing any SwiftUI UI pattern | [SKILLS.md](SKILLS.md) → pick the relevant skill file |
| Shadows, clay surfaces, pressed states | [skills/claymorphism.md](skills/claymorphism.md) |
| Animations, entrances, spring tokens | [skills/spring-animation.md](skills/spring-animation.md) |
| Path connectors, Canvas, TimelineView | [skills/canvas-connector.md](skills/canvas-connector.md) |
| Node pulse halo, fixed-frame animation | [skills/node-pulse-halo.md](skills/node-pulse-halo.md) |
| Alternating node layout, step labels | [skills/node-layout.md](skills/node-layout.md) |
| Which marketplace skill to invoke | [skills/skill-invocation.md](skills/skill-invocation.md) |
| After any visual code change | [agents/ui-critique.md](agents/ui-critique.md) — build → screenshot → critic → fix |
| Before implementing a new screen | [agents/stitch-reference.md](agents/stitch-reference.md) — pull Stitch spec first |

---

## Tech Stack

- **Platform:** iOS 17+, SwiftUI, MVVM
- **Backend:** Supabase (auth, Postgres, realtime, Edge Functions)
- **Voice AI:** Deepgram Nova-3 (streaming speech-to-text)
- **Task AI:** LLM-powered goal decomposition (Gemini or Claude API)
- **Payments:** RevenueCat (subscriptions, paywall, entitlements)
- **Fonts:** Quicksand (headings), Nunito (body/micro-copy) — bundled as custom fonts

---

## Design System: "Soft Tactile Pastel"

Claymorphic aesthetic — light, warm, pastel. No sharp edges, no harsh shadows. Everything feels pillowy and safe. Full spec in [docs/FERMENT_Stitch_DESIGN.md](../docs/FERMENT_Stitch_DESIGN.md).

> See [skills/claymorphism.md](skills/claymorphism.md) for SwiftUI implementation.

### Colors
| Token | Hex | Usage |
|-------|-----|-------|
| `primary` | `#F8C5C1` | CTAs, active nodes, mic button, FAB |
| `secondary` | `#B66D65` | Warm accents, text emphasis |
| `tertiary` | `#00A58D` | Teal highlights, links |
| `background` | `#FAF7F2` | Warm cream app background |
| `completed` | `#A8C5A0` | Soft sage — completed tasks, "Done" button |
| `connector` | `#F5E6C8` | Buttercream — brew map path lines |

### Typography
- Headings: Quicksand Bold (700)
- Body: Nunito Semi-Bold (600)
- Micro-copy: Nunito Extra-Bold (800), uppercase, 1.5 letter-spacing

### Claymorphism Tokens
> Full detail in [skills/claymorphism.md](skills/claymorphism.md)

- Card radius: 32pt | Pill: capsule | Nodes: circles
- Outer shadow SwiftUI: `radius: 18, x: 8, y: 8` (warm) + `radius: 18, x: -8, y: -8` (white)
- Surface border: 2.5pt solid white overlay (glossy rim)

### Animation Rules
> Full detail in [skills/spring-animation.md](skills/spring-animation.md)

- Spring physics ONLY — no linear/easeInOut (exception: pulse halo heartbeat)
- Elements grow/inflate into view, never fade alone
- Every tap produces physical feedback (depression or pop)
- Connectors: `TimelineView` + Canvas `dashPhase` marching at 8pt/sec

---

## Project Structure

```
FERMENT/
├── CLAUDE/                 # Claude Code guidance (this folder)
│   ├── CLAUDE.md           # ← you are here
│   ├── SKILLS.md           # Skills index
│   ├── AGENT_WORKFLOWS.md  # Agents index
│   ├── skills/             # Individual skill files
│   └── agents/             # Agent workflow files
├── Sources/
│   ├── App/                # Entry point, RootView (tabs: Map, Roadmaps, Profile)
│   ├── Views/
│   │   ├── Dungeon/        # "The Ferment" map — folder kept for compat
│   │   ├── Cauldron/       # The Navigator (voice input) — file kept as CauldronView.swift
│   │   ├── SpicyLevel/     # Pace Level (calibration) — file kept as SpicyLevelView.swift
│   │   ├── MicroStep/      # Micro-Step (focused task modal)
│   │   ├── Roadmaps/       # RoadmapsView — filterable list, archive flow
│   │   ├── Profile/        # ProfileView, ArchiveView, PointShopView, ShopItemCard, PurchaseConfirmationView
│   │   └── Commitment/     # CommitmentView, DeletionConfirmationView, CountdownTimerView, CompletionCelebrationView
│   ├── Components/         # TaskNode, MicButton, ClaymorphicCard, ClaymorphicButton, CompanionView
│   ├── Theme/              # FermentTheme.swift, ThemeOverride.swift — colors, typography, tokens, dynamic theme system
│   ├── Models/             # Goal, MicroStep, NodeState, AppState, UserProfile, ShopModels, ShopCatalog
│   └── Services/           # Supabase, Deepgram, TaskDecomposition, RevenueCat
├── docs/                   # Design docs (Stitch design spec, problem statement)
└── Tests/
```

---

## Key Screens

1. **The Ferment / Your Map** (`Views/Dungeon/DungeonView.swift`) — Home map. Header shows the active roadmap name as a large heading (no "Your Map" label) with a `chevron.down` Menu to switch between roadmaps and a `pencil` button to inline-rename. Rotating tips row + `?` help icon. Nodes on animated dashed S-curve connectors via preference-key–based `ConnectorCanvas`. Light grey=pending (step number), pink=active (step number + pulse halo), vivid green=completed (`checkmark`). Users can set custom SF Symbol icons per node. Asymmetric node offsets for organic feel.
   - **Drafting phase**: edit mode is permanently on (pencil FAB hidden), Lock In FAB floats at bottom-center, Done button disabled in Micro-Step modal.
   - **Committed phase**: pencil FAB toggles edit mode; Lock In FAB hidden. Done button enabled.
   - **Edit mode** (pencil FAB): `+` insert buttons at connector midpoints, `×` remove badges, long-press-and-drag to reorder. Tapping a node in edit mode opens Micro-Step modal (Done still disabled while drafting). Plus FAB adds new goals.
   - **`effectiveEditingMode`** computed var: `drafting || isEditingMode` — drives all edit UI.
   - **Cross-tab navigation**: `AppState.pendingGoalId` is set by RoadmapsView; `DungeonView.onChange` picks it up and scrolls to the goal.

2. **The Navigator** (`Views/Cauldron/CauldronView.swift`, struct `NavigatorView`) — Voice input. Large salmon pink mic button. Press-and-hold triggers Deepgram streaming. Transcription is editable via `TextEditor`. Specificity guide shown below placeholder: prompts user to mention timeline, obstacles, and success criteria.

3. **Pace Level** (`Views/SpicyLevel/SpicyLevelView.swift`, struct `PaceLevelView`) — Pace slider 1–5: Baby Steps / Easy / Steady / Brisk / Full Sprint. SF Symbol icons per level (tortoise → flame). Slider uses a full 5-color gradient (teal → green → yellow → orange → red); thumb color matches current level. Pace guide hint below slider. **Roadmap Name field** (empty default, placeholder "Name your Roadmap") — user-entered short name becomes the goal title shown in the Map dropdown. Callback: `(Int, String) -> Void`.

4. **Micro-Step** (`Views/MicroStep/MicroStepView.swift`) — Bottom sheet. "STEP X OF Y", editable title (`TextField`), notes field (`TextEditor`), icon picker (horizontal scroll of SF Symbol options). `isDoneDisabled: Bool` param — when `true` (drafting phase), Done button is greyed out with hint "Lock In your roadmap to mark steps done". "Skip for now" link, "Remove step" destructive action.

5. **Roadmaps** (`Views/Roadmaps/RoadmapsView.swift`) — Filterable list of all roadmaps. Three filter pills: Active (brown), Completed (vivid green `#72C462`), Archived (grey `#A0A0A0`). Each row: title, phase badge, progress bar (red→orange→green gradient for active/completed; flat grey for archived), step count, date string (Created · Due/Done). Tapping an active row sets `AppState.pendingGoalId` and switches to Map tab. Swipe-left on active rows reveals Archive action → opens `ArchiveConfirmationSheet` with warning card + mandatory checkbox barrier.

6. **Profile** (`Views/Profile/ProfileView.swift`) — Points card with shop button (storefront icon, bottom-right corner), Completed count (`.completed` + `.archived` phases), Active count. No archive link (archive is accessed via Roadmaps tab).

7. **Point Shop** (`Views/Profile/PointShopView.swift`) — Sheet presented from Profile tab's shop button. 4 tabbed categories via horizontal capsule pills (same pattern as RoadmapsView filters). Uses `@Environment(AppState.self)` for purchase/equip actions. Purchase flow: tap purchasable item → `PurchaseConfirmationView` sheet (`.fraction(0.4)`) → confirm → points deducted, item equipped. Equip flow: tap "Equip" on owned item → instant swap, no confirmation.
   - **Palettes tab** — `ShopCatalog.themes` (6 color themes). Each card shows 3 mini color circles (accent/background/connector preview). Purchasing auto-equips. Swapping updates `appState.activeThemeOverride` which propagates via `@Environment(\.themeOverride)`.
   - **Buddies tab** — `ShopCatalog.companions` (4 pets). Each has unique message pools (greetings, completions, nudges, overdue). Active companion renders as `CompanionView` on the Map screen.
   - **Flair tab** — `ShopCatalog.flair` (5 celebration styles). Custom particle color arrays override `CompletionCelebrationView.particleColor()`.
   - **Boosts tab** — `ShopCatalog.boosts` (3 consumables). Buyable multiple times. `BoostCard` shows owned count + "Use" button. Active boosts checked in `AppState.completeStep()` (Double Brew: 2× points), `applyOverduePenalty()` (Streak Shield: blocks one penalty), `addGoal()` (Head Start: +25 bonus).

8. **Companion Pet** (`Components/CompanionView.swift`) — Small floating character anchored bottom-left of DungeonView (opposite FABs). Speech bubble triggers: map appear (greeting), step completion (`.onChange` on `totalPoints`), 30s inactivity (`Timer`), overdue goal detection, tap for random nudge. One bubble at a time, auto-dismisses after 4s. Breathing idle animation (1.05× scale pulse). Companion swaps animate with scale-in spring.

## Color System

| Token | Value | Usage |
|-------|-------|-------|
| `primary` | `#F8C5C1` | CTAs, active nodes, mic button, FAB |
| `secondary` | `#B66D65` | Warm brown — text, buttons, active filter pill |
| `tertiary` | `#00A58D` | Teal — "Active" badge on committed goals |
| `completed` | `#72C462` | Vivid green — done nodes, Done button, completed filter pill, Done badge |
| `background` | `#FAF7F2` | Warm cream |
| `connector` | `#F5E6C8` | Buttercream — map path lines, progress track |
| `urgency` | `#E85D5D` | Overdue accents; also left anchor of progress bar gradient |

**Pace colors** — use `FermentTheme.Colors.pace(_ level: Int)`:
| Level | Label | Color |
|-------|-------|-------|
| 1 | Baby Steps | `#5BBFAD` teal |
| 2 | Easy | `#72C462` vivid green (same as `completed`) |
| 3 | Steady | `#F5C843` golden yellow |
| 4 | Brisk | `#F5A623` orange |
| 5 | Full Sprint | `#E85D5D` red |

**Progress bar gradient** (active/completed roadmaps): `urgency → #F5A623 → completed` (red → orange → green), rendered as full-width gradient clipped to progress width so color position always reflects true progress regardless of bar length.

## Dynamic Theme System

3 color tokens are overridable at runtime via `@Environment(\.themeOverride)`:

| Environment Key | Default | Resolves from |
|----------------|---------|---------------|
| `resolvedAccent` | `FermentTheme.Colors.primary` (#F8C5C1) | `themeOverride.accent` |
| `resolvedBackground` | `FermentTheme.Colors.background` (#FAF7F2) | `themeOverride.background` |
| `resolvedConnector` | `FermentTheme.Colors.connector` (#F5E6C8) | `themeOverride.connector` |

- **Defined in** `Theme/ThemeOverride.swift` — `ThemeOverride` struct + `EnvironmentKey` + computed `EnvironmentValues` accessors.
- **Injected at root** in `FERMENTApp.swift`: `.environment(\.themeOverride, appState.activeThemeOverride)`.
- **Views read** `@Environment(\.resolvedAccent) private var accent` (and `resolvedBackground`, `resolvedConnector`).
- **All other tokens** (`secondary`, `completed`, `tertiary`, `urgency`, pace colors) remain static.
- **Sheet propagation**: SwiftUI sheets don't auto-inherit custom environment keys — each `.sheet`/`.fullScreenCover` needs `.environment(\.themeOverride, ...)` explicitly if theme-aware colors are used inside.

### Theme Catalog

| Name | Accent | Background | Connector | Cost |
|------|--------|------------|-----------|------|
| Default (free) | `#F8C5C1` | `#FAF7F2` | `#F5E6C8` | 0 |
| Sunset | `#F5A623` | `#FFF8F0` | `#FFE4C4` | 100 |
| Ocean | `#5BBFAD` | `#F0FAFA` | `#C8E6E6` | 100 |
| Lavender | `#C4A6E8` | `#FAF5FF` | `#E8D8F5` | 100 |
| Matcha | `#72C462` | `#F5FAF2` | `#D4E8C8` | 150 |
| Midnight | `#8B9DC3` | `#F2F4FA` | `#D0D8E8` | 200 |

---

## Point Shop Data Model

- **`ShopModels.swift`** — `ShopCategory` (enum: palettes/buddies/flair/boosts), `PurchasableTheme`, `Companion`, `CelebrationFlair`, `Boost`, `ActiveBoost`.
- **`ShopCatalog.swift`** — Static arrays of all items + lookup helpers (`ShopCatalog.theme(id:)`, `.companion(id:)`, `.flairItem(id:)`, `.boost(id:)`).
- **`UserProfile`** — Tracks `purchasedThemeIds`, `activeThemeId`, `purchasedCompanionIds`, `activeCompanionId`, `purchasedFlairIds`, `activeFlairId`, `ownedBoosts: [String: Int]`, `activeBoosts: [ActiveBoost]`.
- **`AppState`** — Shop methods: `purchaseTheme()`, `equipTheme()`, `purchaseCompanion()`, `equipCompanion()`, `purchaseFlair()`, `equipFlair()`, `purchaseBoost()`, `activateBoost()`, `hasActiveBoost()`. Computed: `activeThemeOverride`, `activeCompanion`, `activeFlairColors`.

---

## Core User Flow

The Navigator (voice + specificity guide, editable transcription) → Pace Level (name roadmap + choose pace) → AI decompose → Your Map (drafting: always edit mode, Lock In FAB) → Lock In → Commitment sheet (deadline) → Committed map (pencil FAB, Done enabled) → Tap node → Micro-Step modal → Complete all steps → Celebration → Archive via Roadmaps tab swipe

---

## Build & Test

**After every code change**, build, install, and relaunch on the simulator:

```bash
# Build + install + relaunch (run this sequence after every change)
xcodebuild -project FERMENT.xcodeproj \
  -scheme FERMENT \
  -destination 'id=64634C66-01F7-4A34-B5E5-7BFA94D05F4A' \
  -configuration Debug build \
&& xcrun simctl terminate 64634C66-01F7-4A34-B5E5-7BFA94D05F4A com.ferment.app 2>/dev/null; \
   xcrun simctl install 64634C66-01F7-4A34-B5E5-7BFA94D05F4A \
     /Users/kai/Library/Developer/Xcode/DerivedData/FERMENT-fnsmhcaphmqpkkfuwipxwnedljob/Build/Products/Debug-iphonesimulator/FERMENT.app \
&& xcrun simctl launch 64634C66-01F7-4A34-B5E5-7BFA94D05F4A com.ferment.app

# Check simulator UUID if stale
xcrun simctl list devices available | grep Booted
```

> **Rule:** Never leave the simulator stale after editing code. Always rebuild + relaunch so the running app reflects the latest changes.

- Tests: `swift test` or Xcode test navigator
- Dependencies: Swift Package Manager only (no CocoaPods)

---

## MCP Servers & Design Sources

**Priority: Stitch MCP > docs/FERMENT_Stitch_DESIGN.md > Figma**

- **Stitch MCP** — `projects/6660927489444798818`. Always pull here first. See [agents/stitch-reference.md](agents/stitch-reference.md).
- **Figma MCP** — file `r0DqLC47Oi6DfJx5qEYym8`. Layout reference only — **ignore colors** (outdated dark theme).
- **Supabase MCP** — DB migrations, Edge Functions.

---

## UI Iteration Workflow

> Full commands and prompt template: [agents/ui-critique.md](agents/ui-critique.md)

1. Make visual code changes
2. Build → install → launch → screenshot (`xcrun simctl io <UUID> screenshot /tmp/screenN.png`)
3. Spawn `Explore` critic subagent — fresh context, zero bias
4. Apply P1 + P2 fixes, re-screenshot
5. Repeat until no P1/P2 issues remain

---

## Important Notes

- Solo developer — keep scope tight, ship MVP fast
- ADHD/neurodivergent audience — minimize cognitive load at every interaction
- Voice is the primary entry point, not typing
- Broken streaks must NEVER reset progress — the ferment map persists
- **"The Dungeon" → "The Ferment"** everywhere user-facing. `Views/Dungeon/` folder kept for build compat.
- **"The Cauldron" → "The Navigator"** — struct renamed to `NavigatorView`, file stays `CauldronView.swift`.
- **"Spicy Level" → "Pace Level"** — struct renamed to `PaceLevelView`, model field renamed to `paceLevel`. Labels: Baby Steps / Easy / Steady / Brisk / Full Sprint.
- **No "Your Map" heading** — roadmap name IS the heading in `BrewMapHeader`. Inline rename via pencil button next to the name (not inside the Menu).
- **"Brew My Map" → "Draw My Map"** — CTA in `PaceLevelView`.
- **Node icons** — pending/active nodes show step number by default (dark grey on light grey / brown on pink). `MicroStep.icon: String?` allows custom SF Symbol override via icon picker in `MicroStepView`.
- **Connector z-order** — `ConnectorCanvas` uses `.backgroundPreferenceValue` (behind nodes). Insert buttons use separate `.overlayPreferenceValue` (above nodes, tappable).
- **Edit mode** — drafting goals are always in edit mode (`effectiveEditingMode`). Pencil FAB only shown for committed goals. In edit mode: insert `+` at connector midpoints, `×` remove badges, long-press-and-drag to reorder. Tapping a node opens Micro-Step for editing even in edit mode. `TaskNode.interactionDisabled = true` in edit mode — uses `.onTapGesture` instead of Button so drag gesture still works.
- **Archiving** — users archive via swipe-left on Roadmaps list. Requires confirmation sheet with mandatory checkbox. `AppState.archiveGoal(id:)` sets phase to `.archived`. Not reversible.
- **`Goal.createdAt`** — set at init time (`Date()`). Used in Roadmaps row date strings.
- **`AppState.pendingGoalId`** — bridge for Roadmaps→Map tab navigation. Set by `RoadmapsView`, consumed and cleared by `DungeonView.onChange`.
- **Project file** — managed by XcodeGen (`project.yml`). Run `xcodegen generate` after adding new Swift files to a new folder.
- **ClaymorphicButton** — default warm brown (`secondary`), white text, breathing pulse animation (1.03× scale, 1.4s easeInOut repeat).
- **Point Shop** — 4 tabs: Palettes (themes), Buddies (companions), Flair (celebrations), Boosts (power-ups). Points-only economy, no real money. `ShopItemCard` has 4 states: locked, purchasable, owned, equipped. Purchase requires confirmation sheet; equip is instant.
- **Dynamic theme tokens** — Only `accent`, `background`, `connector` are runtime-swappable via `@Environment(\.resolvedAccent/resolvedBackground/resolvedConnector)`. All other tokens (`secondary`, `completed`, `tertiary`, etc.) remain static on `FermentTheme.Colors`.
- **CompanionView** — lives in DungeonView's ZStack overlay at `.bottomLeading`. Speech bubble: one at a time, latest wins, 4s auto-dismiss. Triggers: appear greeting, step completion, 30s idle nudge, overdue empathy, tap for random message.
- **Boosts** — consumable items. `Double Brew` doubles step points for 24h (checked in `completeStep()`). `Streak Shield` blocks one overdue penalty (checked in `applyOverduePenalty()`). `Head Start` adds +25 to next new goal (checked in `addGoal()`). `ActiveBoost.isExpired` handles time-based expiry.
- **`ShopItemCard`** — reusable across all tabs. Takes `ShopItemState` enum, optional `previewContent: AnyView` for custom previews (theme color dots, flair particle dots). Uses `_onButtonGesture` for press feedback.
