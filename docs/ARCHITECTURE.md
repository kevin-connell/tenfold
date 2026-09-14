# Tenfold Architecture

## Goals

The architecture should make product rules obvious, testable, and difficult to bypass. It should support local-first behavior, dated history, on-device intelligence, and future sync without introducing infrastructure before it is needed.

## Boundaries

- **App:** application startup, dependency construction, and navigation.
- **Domain:** habits, dated revisions, daily records, scoring, and future insight rules.
- **Features:** daily experience, habit management, insights, and later onboarding.
- **Infrastructure:** SwiftData persistence, on-device model access, exports, notifications, and sync.
- **Design system:** shared visual tokens and focused reusable components.

The current project still uses its original folders. Move code toward these boundaries when a feature is actively changed; avoid a large rename-only rewrite.

## Domain rules

### Calendar-day semantics

User-facing history is resolved by local calendar day. Persist normalized day values and compare normalized values. Tests must use fixed dates rather than the current clock whenever possible.

### Habit identity and revisions

A habit keeps a stable identity. User-facing definitions are represented by dated revisions. The revision effective for a day is the latest revision beginning on or before that day.

A save on the current day updates that day's revision. A save on a later day creates a new revision. This yields the required behavior:

- today changes immediately;
- tomorrow inherits today's latest revision;
- yesterday remains unchanged.

### Daily record

Each habit can have one daily record for a day. Intention and completion timestamps are independent. Empty records should be removed. Domain services must prevent duplicate habit/day records.

### Historical availability

A historical screen includes habits whose active period covers the selected day. It also includes any habit with a saved daily record for that day, protecting history even if availability metadata changes.

### Scoring

Points are derived from completed daily records and the habit revision effective for that day. Do not persist a mutable daily total.

## Persistence

SwiftData remains the local persistence framework. The post-prototype model uses a named V2 store, intentionally leaving the personal proof-of-concept store behind. Before public release, add an explicit versioned schema and migration plan for every shipped schema change.

Personal seed files must never be production resources. Previews and tests should construct sample data explicitly in memory.

## Intelligence

On-device intelligence will sit behind a small capability boundary. Product features request structured suggestions or phrased messages rather than interacting with a model session directly.

Insight generation will have two stages:

1. Deterministic code derives and verifies a candidate fact from local records.
2. A message renderer expresses that fact using an on-device model or a deterministic fallback.

Prompts and generated schemas are versioned product assets. Model output is untrusted until decoded and validated. Core onboarding and daily logging remain functional without model availability.

## Error handling

New persistence and intelligence code should return meaningful errors or record them through a central logger. Avoid silent `try?` failures in new work. User-facing recovery should remain calm and specific.

## Testing

The XCTest target protects:

- today-forward revision behavior;
- historical point integrity;
- independent Intention and completion state;
- historical habit availability;
- scoring and date-boundary calculations.

Future tests should cover persistence uniqueness, locale/calendar behavior, insight eligibility, and AI fallback behavior. UI tests should focus on the small number of critical consumer journeys.
