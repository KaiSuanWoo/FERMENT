# Skill: Alternating Node Layout

**Invoke:** `swiftui-skills:swiftui-layout-components`

The alternating left/right node layout in "The Ferment" map that creates a winding path feel. Each goal is a `GoalChain` of nodes connected by S-curve bezier paths.

---

## Structure

```
GoalChain (VStack, spacing: 0)
└── ForEach steps:
    ├── HStack [Spacer()?] + NodeWithLabel + [Spacer()?]   ← alternates sides
    ├── .padding(.trailing/.leading, inset)                  ← asymmetric offset
    └── Color.clear.frame(height: 56)                        ← connector gap
    (Connectors drawn via backgroundPreferenceValue — see canvas-connector.md)
```

---

## Alternating Side Logic

```swift
HStack {
    if index % 2 == 0 { Spacer() }   // even → pushed RIGHT
    NodeWithLabel(step: step, ...) { ... }
    if index % 2 != 0 { Spacer() }   // odd  → pushed LEFT
}
.padding(.horizontal, 40)
.padding(rightAligned ? .trailing : .leading, inset)  // asymmetric offset
```

| Index | Side | Spacer position |
|-------|------|----------------|
| 0, 2, 4 … | Right | Before node |
| 1, 3, 5 … | Left | After node |

### Asymmetric Offsets

Nodes use a varying inset pattern so no two consecutive nodes mirror exactly:

```swift
private static let insetPattern: [CGFloat] = [0, 15, 30, 8, 22, 35, 12, 28]
```

This creates an organic, hand-drawn feel rather than a rigid zigzag.

---

## NodeWithLabel

Each node circle has a short text label beneath it, aligned to match the node side:

```swift
private struct NodeWithLabel: View {
    let step: MicroStep
    let index: Int
    let rightAligned: Bool
    let showRemove: Bool
    var interactionDisabled: Bool = false
    let onTap: () -> Void
    let onRemove: () -> Void

    var body: some View {
        VStack(alignment: rightAligned ? .trailing : .leading, spacing: 6) {
            ZStack(alignment: rightAligned ? .topLeading : .topTrailing) {
                TaskNode(step: step, index: index, interactionDisabled: interactionDisabled, onTap: onTap)
                    .background(/* GeometryReader for NodeCenterKey */)

                if showRemove {
                    // xmark.circle.fill badge for edit mode
                }
            }

            Text(step.text)
                .font(FermentTheme.Typography.bodyFallback(12))
                .foregroundColor(FermentTheme.Colors.secondary.opacity(0.75))
                .multilineTextAlignment(rightAligned ? .trailing : .leading)
                .lineLimit(3)
                .fixedSize(horizontal: false, vertical: true)
                .frame(maxWidth: 140, alignment: rightAligned ? .trailing : .leading)
        }
    }
}
```

---

## Node States (TaskNode)

| State | Fill | Icon | Shadow |
|-------|------|------|--------|
| `.pending` | Light grey `#EBEBEB` | Step number (dark grey `#888888`) or custom SF Symbol | Claymorphic (full strength) |
| `.active` | Salmon pink `#F8C5C1` | Step number (brown) or custom SF Symbol + pulse halo | Claymorphic + pulse halo |
| `.completed` | Sage green `#A8C5A0` | `checkmark` (white) | Claymorphic (full strength) |

Custom icons: `MicroStep.icon: String?` — `nil` shows step number, set to any SF Symbol name to override. Changed via icon picker in `MicroStepView`.

### interactionDisabled Flag

`TaskNode` wraps its content in a `Button` for tap feedback. In edit mode, `interactionDisabled: true` removes the button wrapper so the parent long-press-and-drag gesture can receive touches.

---

## Edit Mode

Toggled by pencil FAB. Three capabilities:

1. **Insert steps:** `+` buttons positioned at bezier midpoints of each connector (see [canvas-connector.md](canvas-connector.md))
2. **Remove steps:** `×` badge on each node (top corner)
3. **Reorder steps:** Long-press (0.3s) any node, then drag vertically. Uses `LongPressGesture.sequenced(before: DragGesture)`. Dragged node lifts (scale 1.06 + elevated shadow). Other nodes swap with spring animation and haptic feedback.

A hint banner "Hold & drag a node to reorder" appears below the header in edit mode.

`ScrollView` is disabled during active drag (`isReordering` binding) to prevent scroll interference.

---

## Staggered Entrance

Each `NodeWithLabel` staggered by 60ms per index:

```swift
.scaleEffect(appeared ? 1 : 0.4)
.opacity(appeared ? 1 : 0)
.animation(
    FermentTheme.Animation.inflateSpring
        .delay(appearDelay + Double(index) * 0.06),
    value: appeared
)
```

---

## Marking a Step Complete

```swift
private func markStepDone(goalId: UUID, stepId: UUID) {
    guard let gi = goals.firstIndex(where: { $0.id == goalId }),
          let si = goals[gi].steps.firstIndex(where: { $0.id == stepId }) else { return }
    withAnimation(FermentTheme.Animation.spring) {
        goals[gi].steps[si].state = .completed
        if let next = goals[gi].steps.firstIndex(where: { $0.state == .pending }) {
            goals[gi].steps[next].state = .active
        }
    }
}
```

---

## Common Mistakes

- ❌ Using `.overlayPreferenceValue` for connectors → draws on top of nodes (use `.backgroundPreferenceValue`)
- ❌ Same label alignment for both sides → right-side nodes look wrong with left-aligned text
- ❌ Using array index as `ForEach` id → use `id: \.element.id` (MicroStep.id is a UUID)
- ❌ Not setting `interactionDisabled` in edit mode → Button eats long-press touches, drag gesture never fires
- ❌ Fixed `frame(width: 110)` on labels → clips long titles; use `frame(maxWidth: 140)` with `.fixedSize(horizontal: false, vertical: true)`
