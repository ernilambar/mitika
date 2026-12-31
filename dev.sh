#!/usr/bin/env bash
# Local development tasks. CI runs `./dev.sh check` too, so a pass here should mean a pass there.
set -euo pipefail
cd "$(dirname "$0")"

config=Config/App.xcconfig
scheme=App
build_dir=build
swift_sources=(App CalendarKit/Package.swift CalendarKit/Sources CalendarKit/Tests)

step() { printf '\n\033[1;34m==> %s\033[0m\n' "$*"; }
fail() { printf '\033[1;31merror:\033[0m %s\n' "$*" >&2; exit 1; }
setting() { sed -n "s/^$1 = //p" "$config"; }

app_path() { echo "$build_dir/Build/Products/$1/$(setting APP_NAME).app"; }

require_swift() {
  command -v swift >/dev/null || fail "Swift not found. Install Xcode 16 or later."
}

require_xcode() {
  [[ "$(uname -s)" == Darwin ]] || fail "The app builds only on macOS. 'lint' and 'test' work elsewhere."
  [[ "$(uname -m)" == arm64 ]] || fail "An Apple silicon Mac is required."
  local version
  version="$(xcodebuild -version 2>/dev/null | awk 'NR == 1 { print $2 }')" || true
  [[ -n "$version" ]] || fail "Xcode not found. Install it, then run: sudo xcode-select -s /Applications/Xcode.app"
  [[ "${version%%.*}" -ge 16 ]] || fail "Xcode 16 or later is required (found $version)."
}

lint() {
  require_swift
  step "Checking code style"
  swift format lint --strict --recursive "${swift_sources[@]}"
}

format() {
  require_swift
  step "Formatting code"
  swift format --in-place --recursive "${swift_sources[@]}"
}

run_tests() {
  require_swift
  step "Running tests"
  swift test --package-path CalendarKit
}

build() {
  local configuration="$1"
  require_xcode
  step "Building ($configuration)"
  xcodebuild build -quiet \
    -project ./*.xcodeproj \
    -scheme "$scheme" \
    -configuration "$configuration" \
    -destination 'platform=macOS,arch=arm64' \
    -derivedDataPath "$build_dir"
  codesign --verify --strict "$(app_path "$configuration")"
  echo "Built $(app_path "$configuration")"
}

run_app() {
  build Debug
  step "Launching"
  pkill -x "$(setting APP_NAME)" && sleep 1 || true
  open "$(app_path Debug)"
  echo "Look for the date in the menu bar."
}

usage() {
  cat <<'USAGE'
Usage: ./dev.sh [command]

  check    Lint, test and make a release build. Run this before you push. (default)
  run      Build and launch the app
  build    Make a release build
  test     Run the tests
  lint     Check code style
  format   Fix code style
  clean    Delete build output
USAGE
}

case "${1:-check}" in
  check) lint; run_tests; build Release; step "All checks passed" ;;
  run) run_app ;;
  build) build Release ;;
  test) run_tests ;;
  lint) lint ;;
  format) format ;;
  clean) rm -rf "$build_dir" CalendarKit/.build; echo "Cleaned." ;;
  -h | --help | help) usage ;;
  *) usage >&2; fail "Unknown command: $1" ;;
esac
