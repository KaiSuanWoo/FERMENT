# FERMENT — Problem Statement

## The Problem

People with ADHD and neurodivergent brains know what they *should* do. They can articulate goals clearly — "I need to clean my apartment," "I should start exercising," "I want to work on my portfolio." The failure isn't knowledge. It's the gap between intention and action.

This gap has a name in clinical literature: **executive function deficit**. It manifests as an inability to break abstract goals into concrete steps, estimate how much effort those steps require, initiate the first one, and sustain momentum through the rest. The result is a cycle that looks like this:

1. **Overwhelm** — A goal feels monolithic. "Clean the apartment" registers as a single, enormous task rather than a sequence of small ones.
2. **Paralysis** — Without a clear first step, the brain refuses to start. This isn't laziness; it's a neurological bottleneck where the prefrontal cortex cannot prioritize or sequence actions.
3. **Shame spiral** — Failure to start compounds into guilt, which drains the motivation needed to try again. The goal gets pushed to tomorrow, then next week, then abandoned entirely.
4. **Repeat** — New goals arise, the same cycle plays out, and the person's self-concept as someone who "can't follow through" deepens.

This cycle affects **15.5 million diagnosed adults in the US alone** (and an estimated 404 million globally, most undiagnosed). It touches every domain of life — work, health, relationships, personal growth — and existing tools fail to address it at the root.

---

## Who Experiences This

**Primary audience:** Adults (18–45) with ADHD, diagnosed or self-identified, who are actively looking for systems to manage their daily lives. They've tried planners, to-do apps, habit trackers, and body-doubling. Some things work for a while. Nothing sticks.

**Secondary audience:** Neurodivergent adults more broadly — people with autism, anxiety, depression, or other conditions where executive function is impaired. The mechanisms differ, but the symptom is the same: knowing what to do and not being able to do it.

**Tertiary audience:** Neurotypical adults in high-cognitive-load phases of life — new parents, career changers, people recovering from burnout — who temporarily experience the same intention-action gap.

What unites all three groups: **they don't need another list. They need someone to break the list down for them, calibrate it to their current energy, and make progress feel tangible.**

---

## Why Current Solutions Fail

### Generic to-do apps (Todoist, Things, Apple Reminders)
These assume the user can independently decompose goals into tasks, estimate effort, and self-motivate. That is precisely the capability that's broken. A to-do app is a filing cabinet for intentions — it doesn't transform them into action. For someone with ADHD, an unstructured to-do list becomes another source of overwhelm, not relief.

### Habit trackers (Habitica, Streaks, Atoms)
Habit trackers work backwards from the assumption that the user already knows their habits. They track compliance, not capability. They're excellent at maintaining routines that already exist but useless at helping someone figure out *what* the routine should be or *how* to start it. And when a streak breaks — which it inevitably does — the tracker offers no recovery mechanism beyond "start over." For ADHD users, a broken streak is a shame trigger, not a motivator.

### ADHD-specific apps (Finch, Tiimo, Routinery)
These are the closest competitors, and some address parts of the problem well. Finch uses emotional attachment (a virtual pet) for motivation. Tiimo provides visual schedules. Routinery sequences tasks with timers. But none of them solve the full pipeline:

- **None offer voice-first input.** Typing is a barrier for ADHD brains in an overwhelmed state. Speaking is lower friction.
- **None use AI to decompose goals into steps.** The user still has to do the cognitive work of breaking down tasks.
- **None dynamically calibrate difficulty.** A "good day" and a "bad day" present the same challenge level, which means the system is either too easy to be engaging or too hard to be approachable.
- **None combine task management with spatial/visual progress.** Gamification in existing apps is surface-level (badges, points) rather than environmental (a world you explore).

### Productivity coaching / body-doubling
Effective but not scalable. A human coach costs $100–300/month. Body-doubling services require scheduling and social energy. Neither is available at 2 AM when a neurodivergent person finally has the activation energy to start a task.

---

## The Root Cause

The core issue is a **mismatch between how goals exist in the mind and how they need to exist in reality to be actionable.**

In the mind, a goal is a single concept: "work on my portfolio." In reality, that goal is a tree of subtasks with dependencies, time estimates, and variable difficulty. Neurotypical brains perform this decomposition unconsciously — they "just start" because their executive function fills in the steps automatically. ADHD brains don't. The tree stays compressed, the first branch is invisible, and starting feels impossible.

What's needed is an **external executive function layer** — a tool that:

1. **Accepts goals in natural language** (ideally voice, which is the lowest-friction input modality)
2. **Decomposes them into concrete, sequenced micro-steps** using AI
3. **Calibrates step difficulty to the user's current capacity** (not a static setting, but a dynamic "how much can you handle right now?")
4. **Makes progress spatial and visual** (not a checkbox list, but a world you move through)
5. **Recovers gracefully from failure** (missed days don't reset progress; they're just rooms you haven't entered yet)

---

## The FERMENT Hypothesis

**If we give ADHD/neurodivergent users a voice-first interface that uses AI to break spoken goals into micro-steps, calibrated to a self-reported difficulty preference (Spicy Level), and visualized as exploration through a dungeon map — then we will see higher task initiation rates, longer engagement streaks, and lower abandonment compared to existing habit/task apps.**

The name "FERMENT" encodes the philosophy: fermentation is transformation through patience. Raw ingredients (chaotic thoughts) become something nourishing (clear action) through the right conditions (AI decomposition, calibrated difficulty, visual progress) and time (consistent daily use). You don't rush fermentation. You create the environment and let the process work.

---

## What Success Looks Like

**For the user:**
- "I said 'clean my apartment' and the app gave me 6 steps, starting with 'pick up the three things closest to you.' I did the first one in 30 seconds and kept going."
- "I set my Spicy Level to 2 on a bad day and the steps were small enough that I actually finished something."
- "I missed three days and my dungeon map didn't reset. The rooms were still there. I just picked up where I left off."
- "I've never maintained a habit system for more than two weeks. I'm on week six."

**For the business:**
- Day 1 retention above 40% (vs. 29% average for habit apps)
- Day 30 retention above 15% (vs. 8% category average)
- Trial-to-paid conversion above 10% (health app median is 39.9% for trials, 5-10% for freemium)
- Organic growth through ADHD community word-of-mouth (Reddit, TikTok, ADHD Twitter)

**For the market:**
- A new category at the intersection of voice AI, adaptive difficulty, and neurodivergent-first design
- Proof that "accessibility as a feature" can be a business model, not just a compliance checkbox

---

## Constraints

- **Solo developer** building with Claude Code — scope must stay ruthlessly tight for MVP
- **iOS-first** — SwiftUI, native APIs, App Store distribution
- **Privacy-sensitive audience** — voice data and mental health context require clear data handling policies
- **FDA general wellness classification** — marketing claims must stay within "general wellness" to avoid medical device regulation
- **Budget-conscious users** — ADHD adults often face financial challenges; freemium tier must be genuinely useful, not a demo

---

## The One-Line Version

**ADHD brains know what to do but can't start — FERMENT turns spoken goals into AI-calibrated micro-quests visualized as dungeon exploration, replacing the shame cycle with tangible, forgiving progress.**
