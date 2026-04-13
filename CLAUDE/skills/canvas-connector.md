# Skill: Canvas Bezier Connector

**Invoke:** `swiftui-skills:swiftui-layout-components`

The animated S-curve paths connecting task nodes in "The Ferment" map. Implemented in [Sources/Views/Dungeon/DungeonView.swift](../../Sources/Views/Dungeon/DungeonView.swift) as `ConnectorCanvas`.

---

## How It Works

Connectors are drawn by a **single `ConnectorCanvas`** overlay that reads actual node center coordinates via `PreferenceKey`. `TimelineView` drives per-frame redraws at 20fps. `Canvas` draws cubic bezier paths with an animating `dashPhase`, creating marching-ants movement along the buttercream dashes.

### Preference Key System

Each `TaskNode` reports its center in the `"goalChain"` coordinate space:

```swift
private struct NodeCenterKey: PreferenceKey {
    static var defaultValue: [Int: CGPoint] = [:]
    static func reduce(value: inout [Int: CGPoint], nextValue: () -> [Int: CGPoint]) {
        value.merge(nextValue()) { _, new in new }
    }
}

// Inside NodeWithLabel, on the TaskNode:
TaskNode(step: step, ...)
    .background(
        GeometryReader { geo in
            Color.clear.preference(
                key: NodeCenterKey.self,
                value: [index: CGPoint(
                    x: geo.frame(in: .named("goalChain")).midX,
                    y: geo.frame(in: .named("goalChain")).midY
                )]
            )
        }
    )
```

### ConnectorCanvas

A single canvas draws all connectors between captured node centers:

```swift
private struct ConnectorCanvas: View {
    let centers: [Int: CGPoint]
    let stepCount: Int
    let appeared: Bool
    let appearDelay: Double

    var body: some View {
        TimelineView(.animation(minimumInterval: 1 / 20)) { timeline in
            Canvas { context, size in
                let elapsed = CGFloat(timeline.date.timeIntervalSinceReferenceDate)
                let phase = (elapsed * 8).truncatingRemainder(dividingBy: 24)

                for i in 0..<(stepCount - 1) {
                    guard let from = centers[i], let to = centers[i + 1] else { continue }

                    var path = Path()
                    path.move(to: from)
                    path.addCurve(
                        to: to,
                        control1: CGPoint(x: from.x, y: from.y + (to.y - from.y) * 0.45),
                        control2: CGPoint(x: to.x,   y: from.y + (to.y - from.y) * 0.55)
                    )

                    context.stroke(
                        path,
                        with: .color(FermentTheme.Colors.connector),
                        style: StrokeStyle(lineWidth: 9, lineCap: .round, dash: [12, 12], dashPhase: -phase)
                    )
                }
            }
        }
    }
}
```

---

## Z-Order: Connectors Behind Nodes

Connectors use `.backgroundPreferenceValue` so they render **behind** nodes. Insert buttons use a separate `.overlayPreferenceValue` so they sit on top and remain tappable:

```swift
VStack { /* node rows */ }
    .coordinateSpace(name: "goalChain")
    .backgroundPreferenceValue(NodeCenterKey.self) { centers in
        ConnectorCanvas(centers: centers, ...)
            .allowsHitTesting(false)
    }
    .overlayPreferenceValue(NodeCenterKey.self) { centers in
        if isEditingMode {
            ConnectorInsertButtons(centers: centers, ...)
        }
    }
```

---

## Insert Buttons at Connector Midpoints

In edit mode, `+` insert buttons appear at the exact midpoint of each bezier curve:

```swift
private struct ConnectorInsertButtons: View {
    let centers: [Int: CGPoint]
    let stepCount: Int
    var onInsertStep: (Int) -> Void

    private func bezierMid(from: CGPoint, to: CGPoint) -> CGPoint {
        let cp1 = CGPoint(x: from.x, y: from.y + (to.y - from.y) * 0.45)
        let cp2 = CGPoint(x: to.x,   y: from.y + (to.y - from.y) * 0.55)
        let t: CGFloat = 0.5; let u: CGFloat = 0.5
        return CGPoint(
            x: u*u*u*from.x + 3*u*u*t*cp1.x + 3*u*t*t*cp2.x + t*t*t*to.x,
            y: u*u*u*from.y + 3*u*u*t*cp1.y + 3*u*t*t*cp2.y + t*t*t*to.y
        )
    }

    var body: some View {
        ZStack {
            ForEach(0..<max(0, stepCount - 1), id: \.self) { i in
                if let from = centers[i], let to = centers[i + 1] {
                    InsertNodeButton { onInsertStep(i) }
                        .position(bezierMid(from: from, to: to))
                }
            }
        }
    }
}
```

---

## Asymmetric Node Placement

Nodes use a varying inset pattern so no two consecutive nodes mirror exactly:

```swift
private static let insetPattern: [CGFloat] = [0, 15, 30, 8, 22, 35, 12, 28]
```

Each node row applies `.padding(rightAligned ? .trailing : .leading, inset)` for organic placement. The connectors automatically follow because they read real geometry, not computed positions.

---

## Performance Notes

- `minimumInterval: 1/20` caps updates at 20fps — sufficient for smooth marching dashes
- Single canvas draws all connectors (not one per segment)
- Phase derived from `Date` avoids animation state management
- Preference keys update lazily — no per-frame geometry reads

---

## Common Mistakes

- ❌ Using `.overlayPreferenceValue` for connectors → draws on top of nodes
- ❌ Hardcoding node X positions → breaks when asymmetric insets are applied
- ❌ Adding `.padding()` to the connector canvas → shifts coordinate space
- ❌ One canvas per segment → wasteful; single canvas is more efficient
- ❌ Control points at 30%/70% → creates sharp kink at midpoint, not an S-curve
