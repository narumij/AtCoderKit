// swift-tools-version: 6.2

import PackageDescription

let package = Package(
  name: "AtCoderKit",
  platforms: [.macOS(.v15)],
  products: [
    .library(name: "AtCoderKit", targets: ["AtCoderKit"])
  ],
  dependencies: [
    .package(url: "https://github.com/narumij/swift-ac-foundation", branch: "main"),
    .package(url: "https://github.com/narumij/swift-ac-miscellaneous", branch: "main"),
    .package(url: "https://github.com/narumij/swift-ac-collections", branch: "main"),
    .package(url: "https://github.com/narumij/swift-ac-library", branch: "main"),
    .package(url: "https://github.com/attaswift/BigInt", from: "5.7.0"),
    .package(url: "https://github.com/narumij/swift-bignum", branch: "main"),
    .package(url: "https://github.com/apple/swift-collections", from: "1.6.0"),
    .package(url: "https://github.com/apple/swift-algorithms", from: "1.2.1"),
    .package(url: "https://github.com/apple/swift-numerics", from: "1.1.1"),
  ],
  targets: [
    .target(name: "Power"),
    .target(name: "Multiply"),
    .target(
      name: "BigIntExtra",
      dependencies: [
        "Power",
        .product(name: "AcFoundation", package: "swift-ac-foundation"),
        .product(name: "BigInt", package: "BigInt"),
      ]
    ),
    .target(
      name: "BigNumExtra",
      dependencies: [
        .product(name: "AcFoundation", package: "swift-ac-foundation"),
        .product(name: "BigNum", package: "swift-bignum"),
      ]
    ),
    .target(
      name: "ACLExtra",
      dependencies: [
        .product(name: "AcFoundation", package: "swift-ac-foundation"),
        .product(name: "AtCoder", package: "swift-ac-library"),
      ]
    ),
    .target(name: "IOExtra"),
    .target(
      name: "CollectionsExtra",
      dependencies: [
        .product(name: "AcFoundation", package: "swift-ac-foundation"),
        .product(name: "AcCollections", package: "swift-ac-collections"),
        .product(name: "Collections", package: "swift-collections"),
      ]
    ),
    .target(
      name: "AtCoderKit",
      dependencies: [
        "ACLExtra",
        "CollectionsExtra",
        .product(name: "Miscellaneous", package: "swift-ac-miscellaneous"),
        .product(name: "AcFoundation", package: "swift-ac-foundation"),
        .product(name: "AcCollections", package: "swift-ac-collections"),
        .product(name: "AtCoder", package: "swift-ac-library"),
        .product(name: "BigInt", package: "BigInt"),
        .product(name: "BigNum", package: "swift-bignum"),
        .product(name: "Collections", package: "swift-collections"),
        .product(name: "Algorithms", package: "swift-algorithms"),
        .product(name: "Numerics", package: "swift-numerics"),
      ]
    ),
    .target(
      name: "CheatCoder",
      dependencies: ["AtCoderKit"]
    ),
    .target(
      name: "CheatCoderKit",
      dependencies: ["AtCoderKit", "CheatCoder", "Multiply", "Power"]
    ),
    .testTarget(
      name: "AtCoderKitTests",
      dependencies: [
        "AtCoderKit",
        .product(name: "TestingUtil", package: "swift-ac-foundation"),
      ]
    ),
    .testTarget(
      name: "CheatCoderKitTests",
      dependencies: ["CheatCoderKit"]
    ),
    .testTarget(
      name: "IOExtraTests",
      dependencies: [
        "IOExtra",
        .product(name: "TestingUtil", package: "swift-ac-foundation"),
      ]
    ),
    .testTarget(
      name: "BigIntExtraTests",
      dependencies: [
        "BigIntExtra",
        .product(name: "BigInt", package: "BigInt"),
        .product(name: "TestingUtil", package: "swift-ac-foundation"),
      ]
    ),
    .testTarget(
      name: "ACLExtraTests",
      dependencies: [
        "ACLExtra",
        .product(name: "AtCoder", package: "swift-ac-library"),
        .product(name: "TestingUtil", package: "swift-ac-foundation"),
      ]
    ),
    .testTarget(
      name: "ExperimentalTests",
      dependencies: ["AtCoderKit"]
    ),
    .testTarget(
      name: "LecturesTests",
      dependencies: ["AtCoderKit"],
      exclude: ["README.md"]
    ),
    .testTarget(
      name: "CheatCoderTests",
      dependencies: ["CheatCoder"],
      exclude: ["README.md"]
    ),
  ]
)
