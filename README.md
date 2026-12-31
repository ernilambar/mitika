<div align="center">

<img src="App/Assets.xcassets/AppIcon.appiconset/icon-256.png" width="128" alt="Mitika app icon">

# Mitika

**Today's Nepali date in your Mac's menu bar.**

</div>

[![Latest release](https://img.shields.io/github/v/release/ernilambar/mitika?label=release&color=blue)](https://github.com/ernilambar/mitika/releases/latest)
[![CI status](https://img.shields.io/github/actions/workflow/status/ernilambar/mitika/ci.yml?branch=main&label=CI)](https://github.com/ernilambar/mitika/actions/workflows/ci.yml)
[![Supported platforms](https://img.shields.io/badge/platform-macOS%2015%2B-blue?logo=apple)](#requirements)
[![License](https://img.shields.io/github/license/ernilambar/mitika?label=license&color=blue)](LICENSE)

## Features

- Shows the Bikram Sambat date in the menu bar, such as `१६ पुष २०८३` or `16 Paush 2083`
- Opens a full month calendar when you click it, with optional Gregorian days alongside
- Lets you choose Nepali or English, and write your own date format
- Can start the week on Sunday or Monday, and open at login
- Changes the date at midnight in your Mac's time zone
- Works offline and collects nothing

## Requirements

- A Mac with Apple silicon, running macOS 15 or later

## Install

### Homebrew

```sh
brew tap ernilambar/tap
brew trust ernilambar/tap
brew install --cask ernilambar/tap/mitika
```

### Manual

1. Download `Mitika-macos-arm64.zip` from the [latest release](https://github.com/ernilambar/mitika/releases/latest).
2. Unzip it and move **Mitika** to your **Applications** folder.
3. Open it. macOS blocks the first launch because the app is not notarized by Apple.
4. Go to **System Settings → Privacy & Security**, scroll down and click **Open Anyway**, then confirm.

You only need to do steps 3 and 4 once per download.

The app has no Dock icon. Look for the date in the menu bar. To move it, hold ⌘ Command and drag it.

## Contributing

See [CONTRIBUTING.md](CONTRIBUTING.md) to build from source and contribute.

## License

[MIT](LICENSE) © 2026 Nilambar Sharma
