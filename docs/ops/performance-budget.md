# Performance budget

taraG targets hikers on mid-range and budget Android hardware. These limits apply to release builds unless a feature brief explicitly raises them.

## Targets

| Metric | Budget |
| --- | --- |
| Install size (store download / APK+OBB where applicable) | Under about **50 MB** |
| Cold start | Under **3 seconds** on a budget Android phone with about **3 GB RAM** |

Cold start is time from tap to first interactive frame on the placeholder or home route after a force-stop, with no debugger attached.

## Measurement

- On-device install size and cold-start measurement are **out of scope for Platform foundation**.
- Measurement **waits for a runnable Android build** (release or profile on physical hardware matching the RAM target).
- Record results in this doc or a linked run log when the first Android release candidate exists.

## Mapbox and install size

Maps use Mapbox (see [monthly-costs.md](./monthly-costs.md)). The **Mapbox SDK size must be checked against the install budget** when Mapbox widgets ship in **Destination catalog**. If Mapbox plus core app exceeds about 50 MB, document mitigations (ABI splits, deferred download, or budget revision) before catalog release.

## Regressions

- Compare install size and cold start on the same reference device class before major releases.
- Treat a sustained breach of either target as a release blocker until mitigated or the budget is updated here with rationale.