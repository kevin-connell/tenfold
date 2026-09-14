# Tenfold --- Product & Architecture Manifesto

## 1. Purpose

Tenfold is a momentum-based habit tracking system designed to
encourage consistent action without perfectionism.

This is not a streak-based or gamified habit tracker.

It is a structured point-accumulation system with:

- A fixed 10-point daily target
- Binary habit completion
- Historical data integrity
- Neutral statistical feedback
- Ever-evolving habit definitions

The system is built to be personally meaningful but architected for
public-quality standards.

---

# 2. Core Principles

1.  **Binary Completion**
    - A habit is either completed or not.
    - No partial credit.
    - If completed "in spirit," full points are awarded.
2.  **Fixed Daily Target**
    - Daily goal is always 10 points.
    - This value is not configurable.
3.  **Historical Integrity**
    - Changes to habit point values only affect future dates.
    - Past data must never be recalculated retroactively.
4.  **Neutral Feedback**
    - No red warnings.
    - No streak bonuses.
    - No penalties.
    - Math speaks for itself.
5.  **Ever-Evolving System**
    - Habits can be added, edited, archived.
    - Framework remains constant.
    - Content evolves.

---

# 3. Feature Set

## 3.1 Core Features (Phase 1)

### Daily Logging

- Checkbox list of active habits
- Live calculation of total daily points
- Ability to edit past days
- Frictionless UX (minimal taps)

### Day Planning (Pin for Today)

- User can **pin** habits for the current day: indicate which habits they intend to do, without marking them complete.
- Pinned habits are a planning layer only; they do not affect `completedHabitIDs` or points until the user actually checks them off.
- Applies only to the current day. Each day has its own pins; the next day starts with no pins (no explicit reset logic—pins are stored per day).
- Naming: **pin** (verb), **pinned** (adjective). e.g. "Pin this habit for today," "3 habits pinned."

### Statistics

- Running total (lifetime)
- All-time daily average
- Weekly average
- Pace difference from 10/day baseline

Pace delta formula:

    expectedPoints = totalDaysSinceFirstEntry * 10
    paceDelta = actualPoints - expectedPoints

Display tone examples: - "+18 points ahead of pace" - "3 points behind
pace"

No alarm language.

---

## 3.2 Visual Features (Phase 2)

### Heatmap

GitHub-style contribution calendar.

Color mapping based on total daily points:

- 0 → White
- 1--4 → Light Yellow
- 5--7 → Yellow
- 8--9 → Yellow-Green
- 10--14 → Green
- 15+ → Blue-Green

Color intensity reflects percentage of 10-point target.

---

## 3.3 Future Features (Phase 3+)

- Local notification reminder to log daily
- Lock Screen widget (Today's points + shortcut)
- Home Screen widget
- CloudKit sync
- Data export (CSV)
- Milestone markers every 100 days

---

# 4. Data Model

Persistence framework: **SwiftData**

All models must preserve historical integrity.

---

## 4.1 Habit

Represents a conceptual habit.

Properties:

- id: UUID
- name: String
- icon: String (SF Symbol name; default: "star.fill")
- createdAt: Date
- archivedAt: Date?

Habits are never deleted in normal operation. They may be archived.

---

## 4.2 HabitVersion

Represents the point value of a habit during a specific time range.

Properties:

- id: UUID
- habitId: UUID
- pointValue: Int
- validFrom: Date
- validTo: Date?

Rules: - When point value changes: - Set old version.validTo = today -
Create new version with validFrom = today - Historical DayEntry
calculations must use the HabitVersion valid for that date.

---

## 4.3 DayEntry

Represents a single calendar day.

Properties:

- id: UUID
- date: Date (unique per day)
- completedHabitIDs: \[UUID\]
- pinnedHabitIDs: \[UUID\] — habits the user has pinned (planned) to do this day. Used only for the current day in the UI; past days may have this empty. Does not affect points or completion. Resets naturally each day because each day has its own DayEntry.

Total points for a day must be computed dynamically using HabitVersion
valid on that date.

No stored totalPoints property.

---

# 5. Derived Computation Layer

## StatsEngine

Responsibilities:

- Compute total points across all days
- Compute daily average
- Compute weekly average
- Compute pace delta
- Compute heatmap color tier

Requirements: - Independent of UI - Unit testable - No SwiftUI
dependencies

---

# 6. Architecture

## 6.1 Pattern

Use **MVVM**

Structure:

View → ViewModel → SwiftData Models → StatsEngine

No global store in Phase 1.

---

## 6.2 Folder Structure

    /Models
        Habit.swift
        HabitVersion.swift
        DayEntry.swift

    /Views
        TodayView.swift
        StatsView.swift
        HabitsView.swift

    /ViewModels
        TodayViewModel.swift
        StatsViewModel.swift
        HabitsViewModel.swift

    /Services
        StatsEngine.swift
        DateUtils.swift

    /Extensions

---

# 7. UI Structure

## Tab 1 --- Today

- Header: Date
- List of active habits
- Checkbox per habit
- Ability to pin habits for today (planning layer; distinct from completion)
- Live updating total
- Minimal styling

## Tab 2 --- Stats

- Running Total
- All-Time Daily Average
- Weekly Average
- Pace Delta
- Heatmap (Phase 2)

Tone: neutral, data-driven.

## Tab 3 --- Manage Habits

- Add habit
- Edit habit name
- Change point value (creates new HabitVersion)
- Archive habit

---

# 8. Behavioral Constraints

AI agents generating code must respect:

- Never retroactively modify historical points.
- Never recompute past days using current point values.
- Never allow deletion of DayEntry automatically.
- Never allow negative points.
- Daily target must remain 10.
- No streak logic.
- No gamification mechanics.

---

# 9. Non-Goals

Out of scope:

- Social features
- Sharing
- Leaderboards
- Penalties
- Streak counters
- Variable daily targets
- Journal/reflection features

---

# 10. Phase Checklist

## Phase 1 --- Replace Notion

- [x] Initialize SwiftUI project
- [x] Implement SwiftData models
- [x] Implement HabitVersion logic
- [x] Implement DayEntry model
- [x] Build TodayView
- [x] Implement checkbox persistence
- [x] Implement StatsEngine
- [x] Implement running total
- [x] Implement daily average
- [x] Implement weekly average
- [x] Implement pace delta
- [x] Allow editing past dates
- [ ] Day planning (pin habits for today; pinnedHabitIDs on DayEntry)
- [ ] Basic UI polish
- [ ] Manual test for historical integrity

Goal: Fully usable personal app.

## Phase 2 --- Visualization

- [ ] Build heatmap grid
- [ ] Implement color tier logic
- [ ] Add subtle animation
- [ ] Improve layout hierarchy

## Phase 3 --- Platform Features

- [ ] Add daily reminder notification
- [ ] Add Lock Screen widget
- [ ] Add Home Screen widget
- [ ] Refactor for CloudKit readiness

## Phase 4 --- Portfolio Quality

- [ ] Add unit tests for StatsEngine
- [ ] Add unit tests for HabitVersion logic
- [ ] Implement CloudKit sync
- [ ] Implement data export
- [ ] Improve accessibility
- [ ] Final design polish

---

# 11. Definition of Done (Phase 1)

The app replaces Notion when:

- User can log daily habits in \< 10 seconds
- Stats match expected manual calculations
- Editing past days preserves correct historical values
- Pace delta reflects correct baseline math
- No crashes during date transitions

---

# 12. Long-Term Vision

This application is a personal momentum system.

It is designed to: - Encourage imperfect action - Reduce optimization
paralysis - Reward consistency - Make long-term accumulation visible

It is not a productivity gimmick. It is a structure for identity change.
