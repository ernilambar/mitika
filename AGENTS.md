# Agent guide

A macOS menu bar app that shows the Bikram Sambat (BS) date. Swift 6, SwiftUI, macOS 15+, arm64 only.

## Commands

- `./scripts/dev.sh check`: lint, test and release build. Run it before you call a change finished.
- `./scripts/dev.sh test`: tests only. Also works on Linux, as does `lint`.
- `./scripts/dev.sh run`: build and launch.

Without Xcode, `scripts/dev.sh` builds the app with SwiftPM from a package generated in `build/clt`. That path is for
local development only. Bundle settings it needs from `App.xcconfig` are listed in `bundle_app`.

On Linux the app target can't be compiled. Say so when you have changed `App/`.

## Layout

| Path | Role | May import |
| --- | --- | --- |
| `CalendarKit/Sources/BikramSambat` | Conversion, month grid, formatting | Foundation |
| `CalendarKit/Sources/CalendarFeature` | Observable settings and calendar state | the above, Observation |
| `App/` | Views and macOS services | everything |

Logic belongs in `CalendarKit`, where it can be tested. Views only display state and forward actions.

## Rules

- The app name is set in `Config/App.xcconfig`. Don't put it in type names, comments or UI code.
- Don't edit `MonthLengths.swift` without an official source. See `CONTRIBUTING.md`.
- Convert dates with whole-day numbers. Adding 86,400 seconds breaks across daylight saving.
- `BSDate` and `BSMonth` can't hold invalid values. Keep their initializers failable.
- The menu bar title must never be blank, or the user has nothing to click.
- System notifications can arrive off the main thread. Follow the pattern in `ClockObserver`.
- Add no third-party dependencies, network access or entitlements without asking.
- Files added to `App/` join the target automatically. Don't edit `project.pbxproj` for them.
- Cover new logic with a happy test and an angry test (bad input, limits, corrupted settings).
