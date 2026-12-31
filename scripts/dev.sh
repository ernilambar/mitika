#!/usr/bin/env bash
# Local development tasks. CI runs `./scripts/dev.sh check` too, so a pass here should mean a pass there.
set -euo pipefail
cd "$(dirname "$0")/.."

config=Config/App.xcconfig
scheme=App
build_dir=build
swift_sources=(App CalendarKit/Package.swift CalendarKit/Sources CalendarKit/Tests)

step() { printf '\n\033[1;34m==> %s\033[0m\n' "$*"; }
fail() { printf '\033[1;31merror:\033[0m %s\n' "$*" >&2; exit 1; }
setting() { sed -n "s/^$1 = //p" "$config" | sed "s/\$(APP_NAME)/$(sed -n 's/^APP_NAME = //p' "$config")/"; }

app_path() { echo "$build_dir/Build/Products/$1/$(setting APP_NAME).app"; }

require_swift() {
  command -v swift >/dev/null || fail "Swift not found. Install Xcode 16 or later, or run: xcode-select --install"
}

xcode_version() { xcodebuild -version 2>/dev/null | awk 'NR == 1 { print $2 }' || true; }

# True on a Mac where only the Command Line Tools are selected.
uses_clt() { [[ "$(uname -s)" == Darwin && -z "$(xcode_version)" ]]; }

require_mac() {
  [[ "$(uname -s)" == Darwin ]] || fail "The app builds only on macOS. 'lint' and 'test' work elsewhere."
  [[ "$(uname -m)" == arm64 ]] || fail "An Apple silicon Mac is required."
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
  local flags=()
  if uses_clt; then
    # SwiftPM doesn't find the Testing macros in the Command Line Tools by itself.
    flags=(-Xswiftc -plugin-path -Xswiftc "$(xcode-select -p)/usr/lib/swift/host/plugins/testing")
  fi
  swift test --package-path CalendarKit ${flags[@]+"${flags[@]}"}
}

build() {
  local configuration="$1"
  require_mac
  if uses_clt; then
    build_with_clt "$configuration"
  else
    build_with_xcode "$configuration"
  fi
  codesign --verify --strict "$(app_path "$configuration")"
  echo "Built $(app_path "$configuration")"
}

build_with_xcode() {
  local configuration="$1" version
  version="$(xcode_version)"
  [[ "${version%%.*}" -ge 16 ]] || fail "Xcode 16 or later is required (found $version)."
  step "Building ($configuration)"
  xcodebuild build -quiet \
    -project ./*.xcodeproj \
    -scheme "$scheme" \
    -configuration "$configuration" \
    -destination 'platform=macOS,arch=arm64' \
    -derivedDataPath "$build_dir"
}

# For local development without Xcode. Make releases with Xcode.
build_with_clt() {
  local configuration="$1"
  local package="$build_dir/clt" module target sdk sdk_version
  module="$(setting PRODUCT_MODULE_NAME)"
  target="$(setting MACOSX_DEPLOYMENT_TARGET)"

  # From SDK 27, SwiftUI needs a macro plugin that only Xcode includes.
  sdk="$(xcode-select -p)/SDKs/MacOSX26.sdk"
  [[ -d "$sdk" ]] || fail "The macOS 26 SDK is missing from the Command Line Tools. Install Xcode to build the app."
  sdk_version="$(xcrun --sdk "$sdk" --show-sdk-version)"

  step "Building ($configuration, Command Line Tools, macOS $sdk_version SDK)"
  mkdir -p "$package/Sources"
  ln -sfn ../../../App "$package/Sources/$module"
  cat >"$package/Package.swift" <<PACKAGE
// swift-tools-version: 6.0
import PackageDescription

let package = Package(
  name: "$module",
  platforms: [.macOS("$target")],
  dependencies: [.package(path: "../../CalendarKit")],
  targets: [
    .executableTarget(
      name: "$module",
      dependencies: [
        .product(name: "BikramSambat", package: "CalendarKit"),
        .product(name: "CalendarFeature", package: "CalendarKit"),
      ],
      exclude: ["Assets.xcassets"]
    )
  ]
)
PACKAGE

  # SwiftPM records the deployment target as the SDK version, which gives the app an older look.
  local args=(--package-path "$package" -c "$(tr '[:upper:]' '[:lower:]' <<<"$configuration")"
    -Xlinker -platform_version -Xlinker macos -Xlinker "$target" -Xlinker "$sdk_version")
  SDKROOT="$sdk" swift build "${args[@]}"
  bundle_app "$configuration" "$(SDKROOT="$sdk" swift build "${args[@]}" --show-bin-path)/$module"
}

bundle_app() {
  local app name contents iconset size
  app="$(app_path "$1")"
  name="$(setting APP_NAME)"
  contents="$app/Contents"
  iconset="$build_dir/clt/AppIcon.iconset"
  rm -rf "$app" "$iconset"
  mkdir -p "$contents/MacOS" "$contents/Resources" "$iconset"
  cp "$2" "$contents/MacOS/$name"

  for size in 16 32 128 256 512; do
    cp "App/Assets.xcassets/AppIcon.appiconset/icon-$size.png" "$iconset/icon_${size}x$size.png"
    cp "App/Assets.xcassets/AppIcon.appiconset/icon-$((size * 2)).png" "$iconset/icon_${size}x$size@2x.png"
  done
  iconutil -c icns "$iconset" -o "$contents/Resources/AppIcon.icns"

  local plist="$contents/Info.plist"
  plutil -create xml1 "$plist"
  add() { plutil -insert "$1" "-$2" "$3" "$plist"; }
  add CFBundleDevelopmentRegion string en
  add CFBundleInfoDictionaryVersion string 6.0
  add CFBundlePackageType string APPL
  add CFBundleExecutable string "$name"
  add CFBundleName string "$name"
  add CFBundleDisplayName string "$(setting INFOPLIST_KEY_CFBundleDisplayName)"
  add CFBundleIdentifier string "$(setting APP_BUNDLE_ID)"
  add CFBundleShortVersionString string "$(setting MARKETING_VERSION)"
  add CFBundleVersion string "$(setting CURRENT_PROJECT_VERSION)"
  add CFBundleIconFile string AppIcon
  add LSMinimumSystemVersion string "$(setting MACOSX_DEPLOYMENT_TARGET)"
  add LSApplicationCategoryType string "$(setting INFOPLIST_KEY_LSApplicationCategoryType)"
  add LSUIElement bool "$(setting INFOPLIST_KEY_LSUIElement)"
  add NSHumanReadableCopyright string "$(setting INFOPLIST_KEY_NSHumanReadableCopyright)"

  codesign --force --sign - --options runtime --entitlements "$(setting CODE_SIGN_ENTITLEMENTS)" "$app"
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
Usage: ./scripts/dev.sh [command]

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
