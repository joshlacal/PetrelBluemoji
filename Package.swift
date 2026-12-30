// swift-tools-version: 6.4
import PackageDescription

let sharedSwiftSettings: [SwiftSetting] = [
  .enableExperimentalFeature("StrictConcurrency"),
  .treatAllWarnings(as: .error),
]

let package = Package(
  name: "PetrelBluemoji",
  platforms: [.iOS(.v18), .macOS(.v15)],
  products: [.library(name: "PetrelBluemoji", targets: ["PetrelBluemoji"])],
  dependencies: [
    .package(url: "https://github.com/joshlacal/Petrel.git", from: "4.0.0")
  ],
  targets: [
    .target(
      name: "PetrelBluemoji",
      dependencies: [.product(name: "Petrel", package: "Petrel")],
      path: "Sources/PetrelBluemoji",
      swiftSettings: sharedSwiftSettings),
    .testTarget(
      name: "PetrelBluemojiTests",
      dependencies: [
        "PetrelBluemoji",
        .product(name: "Petrel", package: "Petrel"),
      ],
      swiftSettings: sharedSwiftSettings),
  ]
)
