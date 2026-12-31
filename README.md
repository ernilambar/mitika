<div align="center">

<img src="App/Assets.xcassets/AppIcon.appiconset/icon-256.png" width="128" alt="Mitika app icon">

# Mitika

**Today's Nepali date in your Mac's menu bar.**

[![Release](https://img.shields.io/github/v/release/ernilambar/mitika)](https://github.com/ernilambar/mitika/releases/latest)
[![CI](../../actions/workflows/ci.yml/badge.svg)](../../actions/workflows/ci.yml)
![macOS 15+](https://img.shields.io/badge/macOS-15%2B-000000?logo=apple&logoColor=white)
![Apple silicon](https://img.shields.io/badge/Apple%20silicon-arm64-555555)
[![License: MIT](https://img.shields.io/badge/License-MIT-blue)](LICENSE)

</div>

## Features

- Shows the Bikram Sambat date in the menu bar, such as `१६ पुष २०८३` or `16 Paush 2083`
- Opens a full month calendar when you click it, with optional Gregorian days alongside
- Lets you choose Nepali or English, and write your own date format
- Can start the week on Sunday or Monday, and open at login
- Changes the date at midnight in your Mac's time zone
- Works offline and collects nothing

## Requirements

- A Mac with Apple silicon, running macOS 15 or later

## Build and run

```sh
./scripts/dev.sh run
```

The app has no Dock icon. Look for the date in the menu bar. To move it, hold ⌘ Command and drag it.

## Contributing

See [CONTRIBUTING.md](CONTRIBUTING.md) for development.

## License

[MIT](LICENSE) © 2026 Nilambar Sharma
