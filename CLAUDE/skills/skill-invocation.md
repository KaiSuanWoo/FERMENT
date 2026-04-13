# Skill: Marketplace Skill Invocation Map

When to invoke each marketplace SwiftUI skill via the `Skill` tool in Claude Code. Use these before implementing any screen or feature in FERMENT.

---

## When Building a Screen

| Task | Invoke |
|------|--------|
| Layout — stacks, grids, scroll, canvas | `swiftui-skills:swiftui-layout-components` |
| Animations — spring, transitions, entrance | `swiftui-skills:swiftui-animation` |
| State, MVVM, bindings, @Observable | `swiftui-skills:swiftui-patterns` |
| Navigation — stack, sheet, fullscreencover | `swiftui-skills:swiftui-navigation` |
| Gestures — drag, tap, long-press | `swiftui-skills:swiftui-gestures` |
| Accessibility — VoiceOver, Dynamic Type | `swiftui-skills:ios-accessibility` |

## When Building a Feature

| Feature | Invoke |
|---------|--------|
| Voice recording (Deepgram/mic) | `swiftui-skills:avkit` |
| In-app purchases / RevenueCat | `swiftui-skills:storekit` |
| Local data persistence | `swiftui-skills:swiftdata` |
| Push / local notifications | `swiftui-skills:push-notifications` |
| Background task sync | `swiftui-skills:background-processing` |
| Network calls (Supabase, Deepgram) | `swiftui-skills:ios-networking` |
| Async/await / concurrency | `swiftui-skills:swift-concurrency` |
| Haptic feedback | `swiftui-skills:swiftui-gestures` |
| Speech-to-text (alternative to Deepgram) | `swiftui-skills:speech-recognition` |
| Localization | `swiftui-skills:ios-localization` |

## FERMENT Screen → Skill Map

| Screen | Primary skill | Secondary skill |
|--------|--------------|----------------|
| The Ferment (map) | `swiftui-layout-components` | `swiftui-animation` |
| The Cauldron (voice) | `avkit` | `swiftui-gestures` |
| Spicy Level (slider) | `swiftui-layout-components` | `swiftui-animation` |
| Micro-Step (modal) | `swiftui-navigation` | `swiftui-layout-components` |
| Onboarding / paywall | `storekit` | `swiftui-navigation` |

---

## How to Invoke

In Claude Code, use the `Skill` tool:
```
Skill: swiftui-skills:swiftui-layout-components
```

The skill loads reference documentation and code patterns into context. Invoke **before** writing implementation code for that domain — not after.

---

## Notes

- Always check for a marketplace skill match before implementing from scratch
- `swift-core-skills:*` are lower-level equivalents of `swiftui-skills:*` — prefer the swiftui- variants for this project
- Skills are read-only reference — they inform your implementation, they don't write code
