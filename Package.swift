// swift-tools-version: 6.2

import PackageDescription

let package = Package(
  name: "AtCoderKit",
  platforms: [.macOS(.v15)],
  products: [
    .library(name: "AtCoderKit", targets: ["AtCoderKit"]),
    .library(name: "IOUtilExtra", targets: ["IOUtilExtra"]),
    .library(name: "AtCoderLectures", targets: ["AtCoderLectures"]),
    .library(name: "SwiftGeometry", targets: ["SwiftGeometry"]),
    .library(name: "SwiftGraph", targets: ["SwiftGraph"]),
    .library(name: "SwiftGrid", targets: ["SwiftGrid"]),
    .library(name: "SwiftHeuristic", targets: ["SwiftHeuristic"]),
    .library(name: "AlgorithmsAdvance", targets: ["AlgorithmsAdvance"]),
    .library(name: "AlgorithmsExtra", targets: ["AlgorithmsExtra"]),
    .library(name: "AtCoderAdditionals", targets: ["AtCoderAdditionals"]),
    .library(name: "CheatCoder", targets: ["CheatCoder"])
  ],
  dependencies: [
    .package(url: "https://github.com/narumij/swift-ac-foundation", branch: "main"),
    .package(url: "https://github.com/narumij/swift-ac-miscellaneous", branch: "main"),
    .package(url: "https://github.com/narumij/swift-ac-collections", branch: "main"),
    .package(url: "https://github.com/narumij/swift-ac-library", branch: "main"),
    .package(url: "https://github.com/narumij/swift-bignum", branch: "main"),
    .package(url: "https://github.com/apple/swift-collections", from: "1.6.0"),
    .package(url: "https://github.com/apple/swift-algorithms", from: "1.2.1"),
    .package(url: "https://github.com/apple/swift-numerics", from: "1.1.1"),
  ],
  targets: [
    .testTarget(
      name: "ExperimentalTests",
      dependencies: [
        "AlgorithmsAdvance",
        "AlgorithmsExtra",
        .product(name: "Algorithms", package: "swift-algorithms"),
        .product(name: "AtCoder", package: "swift-ac-library"),
      ]
    ),
    .testTarget(
      name: "AlgorithmsExtraTests",
      dependencies: [
        "AlgorithmsExtra",
        .product(name: "Algorithms", package: "swift-algorithms"),
      ],
      exclude: ["README.md"]
    ),
    .target(
      name: "AlgorithmsExtra",
      dependencies: [
        .product(name: "Algorithms", package: "swift-algorithms"),
      ]
    ),
    .testTarget(
      name: "AlgorithmsAdvanceTests",
      dependencies: [
        "AtCoderAdditionals",
        "AlgorithmsAdvance",
        "AlgorithmsExtra",
        .product(name: "Algorithms", package: "swift-algorithms"),
      ]
    ),
    .target(
      name: "AlgorithmsAdvance",
      dependencies: [
        "AlgorithmsExtra",
        .product(name: "Algorithms", package: "swift-algorithms"),
        .product(name: "Collections", package: "swift-collections"),
      ]
    ),
    .target(
      name: "IOExtra",
      dependencies: [
        .product(name: "AcFoundation", package: "swift-ac-foundation"),
        .product(name: "AtCoder", package: "swift-ac-library"),
        .product(name: "AcCollections", package: "swift-ac-collections"),
        .product(name: "Collections", package: "swift-collections"),
        .product(name: "BigNum", package: "swift-bignum"),
      ]
    ),
    .target(name: "IOUtilExtra"),
    .target(
      name: "SwiftExtra",
      dependencies: [
        "AlgorithmsExtra",
        .product(name: "Algorithms", package: "swift-algorithms"),
      ]
    ),
    .target(
      name: "SwiftGeometry"
    ),
    .target(
      name: "SwiftGraph",
      dependencies: [.product(name: "AtCoder", package: "swift-ac-library")],
      exclude: ["README.md"]
    ),
    .target(
      name: "SwiftGrid",
      dependencies: [
        "AtCoderLectures",
        .product(name: "AcFoundation", package: "swift-ac-foundation"),
      ],
      exclude: ["README.md"]
    ),
    .target(
      name: "SwiftHeuristic"
    ),
    .target(name: "SwiftCheat"),
    .target(
      name: "AtCoderAdditionals",
      dependencies: [
        "AlgorithmsExtra",
        .product(name: "Algorithms", package: "swift-algorithms"),
        .product(name: "AtCoder", package: "swift-ac-library"),
      ]
    ),
    .target(
      name: "AtCoderLectures",
      dependencies: [
        "AlgorithmsAdvance",
        "AlgorithmsExtra",
        .product(name: "AcFoundation", package: "swift-ac-foundation"),
        .product(name: "Collections", package: "swift-collections"),
        .product(name: "AtCoder", package: "swift-ac-library"),
      ]
    ),
    .target(
      name: "AtCoderKit",
      dependencies: [
        "IOExtra",
        "SwiftExtra",
        "AtCoderAdditionals",
        .product(name: "AcFoundation", package: "swift-ac-foundation"),
        .product(name: "AcCollections", package: "swift-ac-collections"),
        .product(name: "AtCoder", package: "swift-ac-library"),
        .product(name: "BigNum", package: "swift-bignum"),
        .product(name: "Collections", package: "swift-collections"),
        .product(name: "Algorithms", package: "swift-algorithms"),
        .product(name: "Numerics", package: "swift-numerics"),
      ]
    ),
    .target(
      name: "CheatCoder",
      dependencies: ["AtCoderKit", "AtCoderAdditionals", "AtCoderLectures", "SwiftExtra", "SwiftGrid", "SwiftGraph"],
      exclude: ["Math/README.md"]
    ),
    .target(
      name: "CheatCoderKit",
      dependencies: [
        "AtCoderKit", "CheatCoder", "SwiftCheat",
        .product(name: "Miscellaneous", package: "swift-ac-miscellaneous"),
      ]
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
      dependencies: ["CheatCoderKit", "AtCoderLectures", "SwiftGrid", "AlgorithmsAdvance"]
    ),
    .testTarget(
      name: "AtCoderAdditionalsTests",
      dependencies: [
        "AlgorithmsExtra",
        .product(name: "Algorithms", package: "swift-algorithms"),
        "AtCoderAdditionals",
        .product(name: "AtCoder", package: "swift-ac-library"),
        .product(name: "BigNum", package: "swift-bignum"),
      ]
    ),
    .testTarget(
      name: "SwiftExtraTests",
      dependencies: ["SwiftExtra"]
    ),
    .testTarget(
      name: "SwiftGeometryTests",
      dependencies: ["SwiftGeometry"]
    ),
    .testTarget(
      name: "SwiftGraphTests",
      dependencies: ["SwiftGraph"]
    ),
    .testTarget(
      name: "SwiftGridTests",
      dependencies: [
        "AlgorithmsAdvance",
        "AlgorithmsExtra",
        "SwiftGrid",
        "AtCoderLectures",
        .product(name: "TestingUtil", package: "swift-ac-foundation"),
      ]
    ),
    .testTarget(
      name: "SwiftHeuristicTests",
      dependencies: ["SwiftHeuristic"]
    ),
    .testTarget(
      name: "IOUtilExtraTests",
      dependencies: [
        "IOUtilExtra",
        .product(name: "TestingUtil", package: "swift-ac-foundation"),
      ]
    ),
    .testTarget(
      name: "IOExtraTests",
      dependencies: [
        "IOExtra",
        .product(name: "AtCoder", package: "swift-ac-library"),
        .product(name: "TestingUtil", package: "swift-ac-foundation"),
      ]
    ),
    .testTarget(
      name: "AtCoderLecturesTests",
      dependencies: [
        "AtCoderKit", "AtCoderLectures",
        .product(name: "Algorithms", package: "swift-algorithms"),
        .product(name: "AtCoder", package: "swift-ac-library"),
        .product(name: "Collections", package: "swift-collections"),
      ],
      exclude: ["README.md", "Geometry/README.md"]
    ),
    .testTarget(
      name: "CheatCoderTests",
      dependencies: ["CheatCoder", "AtCoderLectures", "SwiftGrid", "SwiftGraph"],
      exclude: ["README.md"]
    ),
  ]
)
