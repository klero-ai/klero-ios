// swift-tools-version:5.7
// The swift-tools-version declares the minimum version of Swift required to build this package.

import PackageDescription

let package = Package(
    name: "KleroSDK",
    platforms: [
        .iOS(.v13)
    ],
    products: [
        .library(
            name: "KleroSDK",
            targets: ["KleroSDK"]
        ),
    ],
    targets: [
        .target(
            name: "KleroSDK",
            dependencies: [],
            path: "Sources/KleroSDK"
        ),
        .testTarget(
            name: "KleroSDKTests",
            dependencies: ["KleroSDK"]
        ),
    ]
)
