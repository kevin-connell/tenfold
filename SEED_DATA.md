# Seed Data

These files are used to pre-populate the SwiftData store (habits, habit versions, and day entries).

## Files

| File | Purpose |
|------|--------|
| **seedHabits.json** | List of habits with names and point values. Order matches CSV columns. |
| **seedDayEntries.json** | Day-by-day completions: `date` (YYYY-MM-DD) and `completed` (habit names). |
| **seedData.csv** | Raw source for day entries (date in `dd-MMM-yy`, then Yes/No per habit). |

## JSON formats

**seedHabits.json** — array of habit definitions (Codable-friendly):

```json
{ "name": "Strength Training", "pointValue": 5 }
```

**seedDayEntries.json** — array of day entries (match by habit name when seeding):

```json
{ "date": "2026-02-24", "completed": ["Strength Training", "Coding", "Cleaning"] }
```

## Using in the app

Seeding is implemented in `Tenfold/Services/SeedService.swift` and runs automatically:

- **When:** On launch, from `MainTabView`, if the store has no habits (first install or empty DB).
- **What:** Loads `seedHabits.json` and `seedDayEntries.json` from the app bundle, creates `Habit` + `HabitVersion` for each habit (with `validFrom` set to the earliest date in the day entries), then creates `DayEntry` for each day by mapping habit names to the new habit IDs.
- **Files:** The JSON files are in the Tenfold target’s Resources so they are bundled with the app.
