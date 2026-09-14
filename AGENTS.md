# Tenfold Development Guide

## Product authority

- `docs/PRODUCT.md` defines product scope and user-facing behavior.
- `docs/ARCHITECTURE.md` defines technical boundaries and invariants.
- `docs/decisions/` records decisions that should not be silently reversed.
- `docs/archive/` is historical context and must not be treated as current requirements.
- Do not implement onboarding features until the product document has been reviewed by the product owner.

## Non-negotiable behavior

- Tenfold uses a fixed 10-point daily reference. It is not a pass/fail threshold.
- Completion is binary and interpreted “in spirit” by the user.
- Intention and completion are independent states. Never infer one from the other.
- A habit revision made today applies to today and future days. It must not alter yesterday or earlier.
- Historical days show habits that were available then, including habits archived since.
- User-facing feedback must be descriptive and non-shaming. Do not add streak loss, penalties, red warnings, or moral judgments.
- AI may phrase or suggest; it must not invent behavioral facts or make decisions for the user.

## Working conventions

- Keep views small and move date, scoring, and insight rules into testable domain code.
- Prefer explicit names from the product language: `Intention`, not `pin`; `revision`, not `version`.
- Normalize calendar-day values before comparing them.
- Do not swallow new persistence errors with `try?`; surface or log them deliberately. Existing uses should be improved when touched.
- Keep production startup free of personal or sample seed data.
- Add or update tests whenever a domain invariant changes.

## Build and test

```sh
xcodebuild -project Tenfold.xcodeproj -scheme Tenfold -destination 'platform=iOS Simulator,name=iPhone 17' build
xcodebuild -project Tenfold.xcodeproj -scheme Tenfold -destination 'platform=iOS Simulator,name=iPhone 17' test
```

If that simulator is unavailable, inspect available destinations with:

```sh
xcodebuild -project Tenfold.xcodeproj -scheme Tenfold -showdestinations
```

Run repository checks before committing:

```sh
git diff --check
swiftlint lint --strict
```

SwiftLint is optional locally until CI installs it; the Xcode build and tests are required.
