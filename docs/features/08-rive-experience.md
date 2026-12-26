# Rive Experience Contracts

## Outcome
Add crisp, tactile, semi-flat feedback after each domain flow works. Rive
renders state supplied by Bloc; it never calculates progress, rank, capacity,
verification, or rewards.

## Asset contracts
- `summit_progress.riv`: `SummitCard`, `SummitSM`; number `progress` 0–100,
  boolean `isConquered`, trigger `rankUp`.
- `destination_shuffle.riv`: `Compass`, `ShuffleSM`; boolean `isSearching`,
  trigger `settle`.
- `trip_slots.riv`: `JoinerSlots`, `SlotsSM`; numbers `filledSlots`,
  `totalSlots`, trigger `memberJoined`.
- `badge_unlock.riv`: `Badge`, `BadgeSM`; boolean `isUnlocked`, trigger
  `stampTrigger`.
- `trail_twin_reveal.riv`: `RecapCard`, `RevealSM`; number `pageProgress`,
  trigger `reveal`.

Use one state machine per component, vector-only assets, neutral theme-ready
tokens, Trim Paths for routes/contours, and target less than 50 KB per asset.
Prefer ViewModel data binding; otherwise use typed state-machine inputs.

## Flutter integration
- Initialize `RiveNative` once at startup.
- Share `FileLoader` instances across repeated list items and dispose loaders
  and inputs.
- Map loaded Bloc states to Rive inputs in feature widgets; no HTTP, repository,
  or scoring logic belongs in animation adapters.
- Throttle GPS-derived progress to 1% changes or 1–2 second intervals.
- Provide static loading/failure fallbacks and honor reduced-motion settings.

## Acceptance criteria
- Missing/corrupt assets never block the feature action.
- Every input name/type is covered by an adapter test.
- One-shot triggers fire once per domain event, not on widget rebuild.
- Assets meet size, contrast, performance, and reduced-motion requirements.
- Rive stays inside the app performance budget. Missing or slow assets never
  block the feature action.
- Reduced-motion settings remain honored.

## Tests
- Widget tests for loading/failure/static fallbacks.
- Adapter tests for clamping, trigger deduplication, and disposal.
- Golden/performance checks on representative low-end devices.
