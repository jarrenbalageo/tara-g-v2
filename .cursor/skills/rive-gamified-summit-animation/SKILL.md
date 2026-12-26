---
name: rive-gamified-summit-animation
description: Guides design, specification, and Flutter integration of real-time data-driven Rive animations for this gamified summit-tracking and joiner-activity app. Use when creating or editing Rive assets, .riv files, state machines, summit progress animations, badge unlocks, joiner slots, leaderboard rank-ups, empty-state loops, or Flutter rive_native integration in this project.
---

# Skill: Gamified Summit-Tracking Rive Animations (Flutter)

## Purpose
This skill guides the design, specification, and Flutter integration of real-time, data-driven **Rive** animations for a gamified summit-tracking and joiner-activity app. All animations must feel **crisp, tactile, and semi-flat** ("outdoor utility meets game")—avoiding cartoonish or bloated raster assets.

---

## Core Terminology & Standards
Use these industry terms when specifying, naming, or documenting animations:
- **Micro-interactions:** Small, functional, trigger-based animations tied to a single user action or system event.
- **Interactive / Real-Time Graphics:** State-machine animations driven live by app data (GPS elevation, joiner count, leaderboard rank), not fixed timelines.
- **Data-Driven Progress Indicator:** An animation scrubbed via a **1D Blend State** mapped to a numeric input (`0`–`100`).
- **Celebration / Milestone Micro-interaction ("Juice"):** One-shot reward bursts (ring pulse, geometric crest sheen, badge stamp) triggered on summit completion or rank-ups.
- **State-Driven UI Transition:** Morphing cleanly between discrete states (`locked` → `active` → `conquered`).
- **Ambient Idle Loop:** Low-contrast, continuous motion (drifting mist, flickering campfire) for empty states.

---

## Rive Asset Rules
1. **Vector-Only & Trim Paths:** Use vector shapes and **Trim Paths** for trail routes and topographic contour lines. Target `< 50 KB` per `.riv` file. No embedded rasters.
2. **Single State Machine per Component:** Bundle related states inside one State Machine per `.riv` widget type so only one file is loaded per component.
3. **Theme-Ready Neutral Tokens:** Design shapes in neutral or primary brand tokens so difficulty tiers and dark/light modes stay cohesive.
4. **Data Binding / ViewModels:** Prefer Rive ViewModels/Data Binding when available; otherwise use explicit `Number`, `Boolean`, and `Trigger` State Machine inputs.

---

## Reference Blueprint: `summit_progress.riv`
- **Artboard:** `SummitCard` (`400x220`)
- **State Machine:** `SummitSM`

### Inputs
| Name | Type | Range / Default | Purpose |
| :--- | :--- | :--- | :--- |
| `progress` | `Number` | `0` – `100` (`0`) | Scrubs elevation/route Trim Path via 1D Blend State |
| `isConquered` | `Boolean` | `false` | Locks completed summit styling (flag planted, fog cleared) |
| `rankUp` | `Trigger` | — | Fires one-shot milestone/leaderboard burst |

### Layers & Transitions
1. **Base Route Layer (`progress`):** `Idle_Route` + `Climb_Blend` (`0 -> 100` Trim Path and marker position).
2. **Summit Status Layer (`isConquered`):** `Locked_Summit` ↔ `Conquered_Summit` (~`350ms`, ease-out).
3. **Celebration Layer (`rankUp`):** `Entry_Idle` → `RankUp_Burst` on trigger → returns to `Entry_Idle` on **Exit Time**.

---

## Flutter Integration Guidelines (`rive_native` API)
1. **Initialize once at app startup:**
   ```dart
   WidgetsFlutterBinding.ensureInitialized();
   await RiveNative.init();
   ```
2. **Use `FileLoader` + `RiveWidgetBuilder`:** Share a `FileLoader` across repeated items in `ListView`s (joiner cards, leaderboards) and always dispose inputs and loaders in `dispose()`.
3. **Throttle high-frequency streams:** Do not rebuild on every raw GPS tick. Throttle updates (e.g., every `1%` change or `1–2s` interval) before updating BLoC/Cubit or State Machine inputs.
4. **Handle loading and failure states:** Always provide clean fallbacks for `RiveLoading` and `RiveFailed` inside the `RiveWidgetBuilder` switch expression.
5. **Recommended Widget Inventory:**
   - **Summit Progress Climber** (`progress`, `isConquered`, `rankUp`)
   - **Badge & Crest Unlock** (`isUnlocked`, `stampTrigger`)
   - **Joiner Slot Fill** (`filledSlots`, `totalSlots`)
   - **Leaderboard Rank-Up Arrow** (`rankUp`)
   - **Empty State Ambient Loop** (looping parallax mist + campfire)
