# Contributing

Thanks for helping out. Bug reports, date corrections and pull requests are all welcome.

## Set up

You need an Apple silicon Mac with macOS 15 or later and Xcode 16 or later (for local builds,
Command Line Tools with the macOS 26 SDK also work). There are no other dependencies.

```sh
./scripts/dev.sh run
```

The app has no Dock icon. Look for the date in the menu bar. To move it, hold ⌘ Command and drag it.

## Commands

```sh
./scripts/dev.sh check   # lint, test and build: run this before you push
./scripts/dev.sh help    # all commands
```

| Folder         | Contents                                         |
| -------------- | ------------------------------------------------ |
| `App/`         | SwiftUI menu bar app                             |
| `CalendarKit/` | Date conversion, formatting, app state and tests |
| `Config/`      | App name, bundle ID, version and entitlements    |
| `Design/`      | Icon source                                      |

## Make a change

1. Open an issue first if the change is large or alters how the app behaves.
2. Create a branch from `main`.
3. Add tests for the normal case and for bad input. The suites are named "happy" and "angry".
4. Run `./scripts/dev.sh check`. If only the style check fails, `./scripts/dev.sh format` fixes most of it.
5. Open a pull request that says what changed and why. Add a screenshot for visual changes.

## Date formats

Right-click the date in the menu bar and choose **Settings**, then pick a preset or type a format.

| Code          | English     | Nepali      |
| ------------- | ----------- | ----------- |
| `YYYY`, `YY`  | 2083, 83    | २०८३, ८३    |
| `MMMM`        | Paush       | पुष          |
| `MM`, `M`     | 09, 9       | ०९, ९       |
| `DD`, `D`     | 06, 6       | ०६, ६       |
| `dddd`, `ddd` | Monday, Mon | सोमबार, सोम |

Put words in square brackets to keep them as written: `D MMMM [गते]`.

## Calendar data

Supported years are 2000 to 2090 BS (April 1943 to April 2034).

Bikram Sambat month lengths can't be calculated from a formula, so they come from a table that was
compared across five open source converters. Years after 2083 are projections and may change when
the official calendar is published. [Report a wrong date](../../issues/new) if you find one.

## Correct a date

Month lengths live in `CalendarKit/Sources/BikramSambat/MonthLengths.swift`. A wrong number shifts
every later date, so a correction needs:

- a link to, or a photo of, the official calendar for that year
- a matching entry in the known dates in `ConversionTests.swift`

If the year's total changes, check that the next year still starts on the right day.

## Change the icon

Edit `Design/AppIcon.svg`, then run `./scripts/render-icon.sh`. It needs `brew install librsvg`.

## License

Your contributions are released under the [MIT License](LICENSE).
