// swift-tools-version: 5.9

import PackageDescription

let package = Package(
    name: "NewOS",
    platforms: [
        // iOS 15.0 is the hard floor. Every API in this package must be
        // available on iOS 15: no NavigationStack, no SwiftData, no glassEffect.
        .iOS(.v15)
    ],
    products: [
        // An xtool project contains exactly one library product: the main app.
        .library(
            name: "NewOS",
            targets: ["NewOS"]
        )
    ],
    targets: [
        .target(
            name: "NewOS",
            path: "Sources/NewOS",
            // The app icon is compiled by Xcode. SwiftPM builds have no asset
            // catalog compiler, so this folder is excluded there.
            exclude: ["Assets.xcassets"],
            // The iOS 27 wallpaper ships as a JPEG so the Home Screen looks
            // like the real system, not a drawn gradient.
            resources: [.process("Resources")]
        )
    ]
)
