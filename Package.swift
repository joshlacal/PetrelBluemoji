// swift-tools-version: 6.4
import PackageDescription

let package = Package(
  name: "PetrelBluemoji",
  platforms: [.iOS(.v18), .macOS(.v15)],
  products: [.library(name: "PetrelBluemoji", targets: ["PetrelBluemoji"])],
  dependencies: [.package(url: "https://github.com/joshlacal/Petrel.git", branch: "agy/petrel-unknown-redesign")],
  targets: [
    .target(
      name: "PetrelBluemoji",
      dependencies: [.product(name: "Petrel", package: "Petrel")],
      path: "Sources/PetrelBluemoji"),
  ]
)
