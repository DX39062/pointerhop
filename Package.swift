// swift-tools-version: 6.0

import PackageDescription

let package = Package(
  name: "PointerHop",
  platforms: [
    .macOS(.v15)
  ],
  products: [
    .executable(name: "PointerHop", targets: ["PointerHopMac"]),
    .library(name: "PointerHopCore", targets: ["PointerHopCore"]),
  ],
  targets: [
    .target(name: "PointerHopCore"),
    .executableTarget(
      name: "PointerHopMac",
      dependencies: ["PointerHopCore"]
    ),
    .testTarget(
      name: "PointerHopCoreTests",
      dependencies: ["PointerHopCore"]
    ),
  ]
)
