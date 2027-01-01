# AGENTS.md

## Overview

Mitika is a macOS menu bar app that shows the Bikram Sambat (BS) date and a month calendar with
Gregorian days alongside. It is written in Swift 6 with SwiftUI for macOS 15+ on Apple silicon
(arm64), with all date logic in the local `CalendarKit` Swift package.

## Setup

No third-party dependencies, package installs, or environment variables are required. Use an Apple
silicon Mac with macOS 15+ and Xcode 16 or later (Command Line Tools with the macOS 26 SDK also work
for local builds).

```sh
xcode-select --install
swift --version
./scripts/dev.sh run
```

## Commands

Build: `./scripts/dev.sh build`
Test: `./scripts/dev.sh test`
Lint: `./scripts/dev.sh lint`
Format: `./scripts/dev.sh format`
Markdown format: `npx prettier@3 --write "**/*.md"` (run after editing any Markdown file)
Typecheck: `swift build --package-path CalendarKit`

`./scripts/dev.sh help` lists all tasks. `lint` and `test` also work on Linux; the app target builds
only on macOS with arm64. Without Xcode, `scripts/dev.sh` generates a SwiftPM package in
`build/clt` for local development only; release builds require Xcode.

## Conventions

- Keep domain logic in `CalendarKit/Sources/BikramSambat` (Foundation only) and
  `CalendarKit/Sources/CalendarFeature` (Foundation + Observation). `App/` contains only views and
  macOS services; views display state and forward actions.
- Do date arithmetic with whole-day numbers, never by adding 86,400 seconds, which breaks across
  daylight saving.
- `BSDate` and `BSMonth` must not be able to hold invalid values; keep their initializers failable.
  The menu bar title must never be blank.
- The app name lives only in `Config/App.xcconfig`; do not hardcode it in type names, comments, or
  UI code. New files in `App/` join the Xcode target automatically; never edit `project.pbxproj` for
  them.
- Do not change `CalendarKit/Sources/BikramSambat/MonthLengths.swift` without an official calendar
  source, and update the known dates in `ConversionTests.swift` to match. Add no third-party
  dependencies, network access, or entitlements without asking.

## Changelog

Manage `CHANGELOG.md` with `npx @nilambar/flatlog@3.4.0` (`--help` lists the commands). Validate it after
every change:

```sh
npx @nilambar/flatlog@3.4.0 validate
```

## Releasing

The version lives only in `Config/App.xcconfig`. For each release:

1. Set `MARKETING_VERSION` to the new version and increase `CURRENT_PROJECT_VERSION` by 1.
2. Run `npx @nilambar/flatlog@3.4.0 release <version>`, then
   `npx @nilambar/flatlog@3.4.0 validate <version>`.
3. Run the quality gate, then commit and push to `main`.
4. Push the tag `v<version>`. `.github/workflows/release.yml` fails if the tag does not match
   `MARKETING_VERSION` and the top changelog version; otherwise it builds and publishes the zip.

Never commit, tag, or push without explicit user instruction.

## Quality gate

Run this before declaring any task complete and verify it exits with code 0:

```sh
./scripts/dev.sh check
npx prettier@3 --check "**/*.md"
```

This runs `swift format lint --strict`, the full test suite, and a signed release build, matching
CI (`.github/workflows/ci.yml`). If only style fails, run `./scripts/dev.sh format` and re-run the
gate. On Linux, state that the app target could not be compiled when `App/` changed. Cover new logic
with a happy-path test and an angry-path test for bad input, limits, or corrupted settings.
