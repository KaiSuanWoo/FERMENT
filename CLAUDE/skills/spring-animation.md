# Skill: Spring Animation

**Invoke:** `swiftui-skills:swiftui-animation`

FERMENT uses **spring physics exclusively** for all UI motion. No linear, no easeIn/Out — except the node pulse halo (heartbeat metaphor uses easeInOut). Everything else must bounce, inflate, or snap.

---

## Animation Tokens

All defined in `FermentTheme.Animation` ([Sources/Theme/FermentTheme.swift](../../Sources/Theme/FermentTheme.swift)):

| Token | Values | Use case |
|-------|--------|----------|
| `inflateSpring` | `response: 0.55, dampingFraction: 0.55` | Large elements entering the screen |
| `spring` | `response: 0.4, dampingFraction: 0.6` | State changes, node completion |
| `snapSpring` | `response: 0.25, dampingFraction: 0.65` | Tap feedback, quick pops |

---

## Entrance Animation Pattern

Elements grow/inflate into view — never fade in alone:

```swift
// State
@State private var appeared = false

// Apply to each element
.scaleEffect(appeared ? 1 : 0.4)
.opacity(appeared ? 1 : 0)
.animation(FermentTheme.Animation.inflateSpring.delay(0.1), value: appeared)

// Trigger on appear
.onAppear {
    withAnimation(FermentTheme.Animation.inflateSpring.delay(0.1)) {
        appeared = true
    }
}
```

---

## Staggered Node Entrance

Each node in a chain enters 60ms after the previous:

```swift
.animation(
    FermentTheme.Animation.inflateSpring
        .delay(appearDelay + Double(index) * 0.06),
    value: appeared
)
```

Connectors appear 100ms after their preceding node:

```swift
.animation(
    FermentTheme.Animation.spring
        .delay(appearDelay + Double(index) * 0.06 + 0.1),
    value: appeared
)
```

---

## Tap Physical Feedback

Two-phase spring: compress → release:

```swift
@State private var isPressed = false

Button {
    withAnimation(FermentTheme.Animation.snapSpring) { isPressed = true }
    DispatchQueue.main.asyncAfter(deadline: .now() + 0.15) {
        withAnimation(FermentTheme.Animation.snapSpring) { isPressed = false }
    }
    // action
} label: {
    someView.scaleEffect(isPressed ? 0.92 : 1.0)
}
```

---

## Pulse Halo (Exception to Spring Rule)

The active node heartbeat uses `easeInOut` — the only place in FERMENT. Spring physics on a pulse creates an unnatural jitter:

```swift
Circle()
    .scaleEffect(isPulsing ? 1.0 : 0.5)
    .opacity(isPulsing ? 1 : 0)
    .animation(
        .easeInOut(duration: 1.1).repeatForever(autoreverses: true),
        value: isPulsing
    )
```

---

## Sheet / Cover Presentation

```swift
.fullScreenCover(isPresented: $show) { ... }   // Cauldron, SpicyLevel
.sheet(item: $item) { ... }                    // MicroStep (45% height)
    .presentationDetents([.fraction(0.45)])
    .presentationCornerRadius(FermentTheme.Shape.cardRadius)
    .presentationBackground(.ultraThinMaterial)
```

---

## Rules Summary

- ✅ Spring for all entrances, exits, and state changes
- ✅ Stagger multi-item lists by 60ms per item
- ✅ Connectors enter 100ms after their preceding node
- ✅ `easeInOut` only for repeating heartbeat/pulse
- ❌ Never `.linear`, never `.easeIn`, never `.easeOut` for transitions
- ❌ Never fade-in without scale (always pair opacity + scaleEffect)
