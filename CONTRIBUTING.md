# Contributing

Thanks for helping out. Bug reports, date corrections and pull requests are all welcome.

## Set up

You need an Apple silicon Mac with macOS 15 or later and Xcode 16 or later. There are no other
dependencies.

```sh
./scripts/dev.sh run
```

## Make a change

1. Open an issue first if the change is large or alters how the app behaves.
2. Create a branch from `main`.
3. Add tests for the normal case and for bad input. The suites are named "happy" and "angry".
4. Run `./scripts/dev.sh check`. If only the style check fails, `./scripts/dev.sh format` fixes most of it.
5. Open a pull request that says what changed and why. Add a screenshot for visual changes.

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
