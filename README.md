<div align="center">

<img src="App/Assets.xcassets/AppIcon.appiconset/icon-256.png" width="128" alt="Mitika app icon">

# Mitika

**Today's Nepali date in your Mac's menu bar.**

[![CI](../../actions/workflows/ci.yml/badge.svg)](../../actions/workflows/ci.yml)
![macOS 15+](https://img.shields.io/badge/macOS-15%2B-000000?logo=apple&logoColor=white)
![Apple silicon](https://img.shields.io/badge/Apple%20silicon-arm64-555555)
![Swift 6](https://img.shields.io/badge/Swift-6-F05138?logo=swift&logoColor=white)
[![License: MIT](https://img.shields.io/badge/License-MIT-blue)](LICENSE)

</div>

## Features

- Shows the Bikram Sambat date in the menu bar, such as `१६ पुस २०८३` or `16 Poush 2083`
- Opens a full month calendar when you click it, with optional Gregorian days alongside
- Lets you choose Nepali or English, and write your own date format
- Can start the week on Sunday or Monday, and open at login
- Works offline and collects nothing

## Requirements

- A Mac with Apple silicon, running macOS 15 or later
- Xcode 16 or later, to build it. For local builds, Command Line Tools with the macOS 26 SDK also work

## Build and run

```sh
./scripts/dev.sh run
```

The app has no Dock icon. Look for the date in the menu bar. To move it, hold ⌘ Command and drag it.

## Date formats

Open **Settings** from the popup, then pick a preset or type a format.

| Code | English | Nepali |
| --- | --- | --- |
| `YYYY`, `YY` | 2083, 83 | २०८३, ८३ |
| `MMMM`, `MMM` | Poush, Pou | पुस, पुस |
| `MM`, `M` | 09, 9 | ०९, ९ |
| `DD`, `D` | 06, 6 | ०६, ६ |
| `dddd`, `ddd` | Monday, Mon | सोमबार, सोम |

Put words in square brackets to keep them as written: `D MMMM [गते]`.

## Calendar data

Supported years are 2000 to 2090 BS (April 1943 to April 2034).

Bikram Sambat month lengths can't be calculated from a formula, so they come from a table that was
compared across five open source converters. Years after 2083 are projections and may change when
the official calendar is published. [Report a wrong date](../../issues/new) if you find one.

## Development

```sh
./scripts/dev.sh check   # lint, test and build: run this before you push
./scripts/dev.sh help    # all commands
```

| Folder | Contents |
| --- | --- |
| `App/` | SwiftUI menu bar app |
| `CalendarKit/` | Date conversion, formatting, app state and tests |
| `Config/` | App name, bundle ID, version and entitlements |
| `Design/` | Icon source |

See [CONTRIBUTING.md](CONTRIBUTING.md) to get started.

## License

[MIT](LICENSE) © 2026 Nilambar Sharma
