# Skill: Node Pulse Halo

**Invoke:** `swiftui-skills:swiftui-animation`

The breathing pulse ring around active task nodes in "The Ferment" map. Signals to the user "this is where you are" without demanding attention.

---

## Implementation

The halo is a fixed-size `Circle` behind the node surface, animated with `scaleEffect` and `opacity` — **never** with an animated `.frame()`.

```swift
// Inside TaskNode ZStack, behind the node surface:
Circle()
    .fill(FermentTheme.Colors.primary.opacity(0.28))
    .frame(
        width:  FermentTheme.Shape.nodeSize + 24,   // 88pt — fixed, never changes
        height: FermentTheme.Shape.nodeSize + 24
    )
    .scaleEffect(isPulsing ? 1.0 : 0.5)
    .opacity(step.state == .active ? (isPulsing ? 1 : 0) : 0)
    .animation(
        .easeInOut(duration: 1.1).repeatForever(autoreverses: true),
        value: isPulsing
    )
```

Start the pulse on appear:
```swift
.onAppear {
    if step.state == .active { isPulsing = true }
}
.onChange(of: step.state) { _, new in
    isPulsing = (new == .active)
}
```

---

## Why Fixed Frame + scaleEffect

**Wrong approach — animating `.frame()` directly:**
```swift
// ❌ This causes layout jitter — the VStack recalculates on every animation frame
Circle()
    .frame(width: nodeSize + (isPulsing ? 20 : 8))
```

**Correct approach — fixed frame, animated via scale:**
```swift
// ✅ Layout is stable; only the render transform changes
Circle()
    .frame(width: nodeSize + 24)   // always 88pt
    .scaleEffect(isPulsing ? 1.0 : 0.5)
```

SwiftUI layout only responds to `.frame()` changes. Using `scaleEffect` applies a render-time transform that doesn't affect the layout pass — the surrounding VStack sees a constant 88pt element and never jitters.

---

## Why easeInOut (Exception to Spring Rule)

A spring animation on a repeating pulse creates an unnatural "boing" every 1.1 seconds. The heartbeat metaphor requires a smooth, organic swell — easeInOut with `autoreverses: true` is the correct choice here.

This is the **only** place in FERMENT where easeInOut is used.

---

## Sizing

- Node circle: `64pt` (`FermentTheme.Shape.nodeSize`)
- Halo ring: `64 + 24 = 88pt` fixed frame
- Scale range: `0.5 → 1.0` (appears to grow from ~44pt to 88pt)
- Fill opacity: `0.28` (subtle, not distracting for ADHD users)
- Pending nodes: light grey `#EBEBEB` with step number (no halo)
- Active nodes: salmon pink with step number or custom icon (halo active)
- Completed nodes: sage green with checkmark (no halo)

---

## State Transitions

The halo must only show for `.active` nodes and immediately stop when a node completes:

```swift
.opacity(step.state == .active ? (isPulsing ? 1 : 0) : 0)
```

When `step.state` changes to `.completed`, `isPulsing` becomes `false` via `onChange`. The `opacity` also becomes `0` via the state condition — double guard for instant hide.
