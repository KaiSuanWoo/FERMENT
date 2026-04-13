# Skill: Claymorphism

**Invoke:** `swiftui-skills:swiftui-layout-components` (for shape/shadow patterns)

The defining visual system of FERMENT. Every interactive surface must feel pillowy, soft, and physically lifted — like soft clay under light.

---

## Dual-Shadow Formula

All surfaces require **two** `.shadow()` modifiers. One alone gives a flat drop-shadow, not clay.

```swift
// Bottom-right warm shadow (lift effect)
.shadow(
    color: Color(red: 210/255, green: 195/255, blue: 195/255, opacity: 0.4),
    radius: 18, x: 8, y: 8
)
// Top-left white highlight (surface curve)
.shadow(
    color: Color.white.opacity(0.9),
    radius: 18, x: -8, y: -8
)
```

**Why two?** The warm shadow makes the surface appear to cast a shadow downward. The white highlight simulates ambient light from the top-left, creating the illusion of convex curvature — the "clay" look.

---

## Pressed State

When a surface is tapped, it should dent inward (shadows collapse):

```swift
.shadow(color: outerColor,     radius: isPressed ? 4 : 18, x: isPressed ? 2 : 8,  y: isPressed ? 2 : 8)
.shadow(color: .white.opacity(0.9), radius: isPressed ? 4 : 18, x: isPressed ? -2 : -8, y: isPressed ? -2 : -8)
.scaleEffect(isPressed ? 0.92 : 1.0)
```

---

## Surface Border

Add a 2.5pt white stroke overlay to simulate the glossy clay rim:

```swift
Circle()
    .fill(nodeColor)
    .overlay(Circle().stroke(Color.white, lineWidth: 2.5))
```

For rounded rects:
```swift
RoundedRectangle(cornerRadius: 32, style: .continuous)
    .fill(Color.white)
    .overlay(
        RoundedRectangle(cornerRadius: 32, style: .continuous)
            .stroke(Color.white, lineWidth: 2)
    )
```

---

## Shape Tokens

| Element | Radius |
|---------|--------|
| Cards | 32pt (`FermentTheme.Shape.cardRadius`) |
| Buttons / Pills | `.capsule` (`.infinity`) |
| Nodes | Circles (full radius) |
| FAB | Circle, 56pt |
| Mic button | Circle, 120pt |

---

## `claymorphic()` View Modifier

Defined in [Sources/Theme/FermentTheme.swift](../../Sources/Theme/FermentTheme.swift). Applies the card variant automatically:

```swift
someView
    .claymorphic()                // default 32pt radius
    .claymorphic(isPressed: true) // pressed/dented state
    .claymorphic(radius: 999)     // pill shape
```

---

## Design Spec Origin

CSS reference from Stitch: `6px 6px 14px rgba(210,195,195,0.4), -6px -6px 14px rgba(255,255,255,0.9)`

SwiftUI `radius:` ≈ CSS `blur-radius`. Tuned to `radius: 18, offset: 8` after simulator testing (radius: 14 was too subtle).

---

## Common Mistakes

- ❌ Single shadow only → flat, not clay
- ❌ Pure grey shadow color → looks cold/digital, not warm clay
- ❌ Animating `.frame()` instead of `.scaleEffect()` → layout jitter in VStack
- ❌ Missing white stroke overlay → loses the glossy highlight rim
