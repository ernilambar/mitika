// swift-tools-version: 6.0
import PackageDescription

let package = Package(
  name: "CalendarKit",
  platforms: [.macOS(.v15)],
  products: [
    .library(name: "BikramSambat", targets: ["BikramSambat"]),
    .library(name: "CalendarFeature", targets: ["CalendarFeature"]),
  ],
  targets: [
    .target(name: "BikramSambat"),
    .target(name: "CalendarFeature", dependencies: ["BikramSambat"]),
    .testTarget(name: "BikramSambatTests", dependencies: ["BikramSambat"]),
    .testTarget(name: "CalendarFeatureTests", dependencies: ["CalendarFeature"]),
  ]
)
