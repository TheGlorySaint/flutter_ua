// swift-tools-version: 5.9
// The swift-tools-version declares the minimum version of Swift required to build this package.

import PackageDescription

let package = Package(
    name: "flutter_ua",
    platforms: [
        .iOS("15.0")
    ],
    products: [
        .library(name: "flutter-ua", targets: ["flutter_ua"])
    ],
    dependencies: [
        .package(name: "FlutterFramework", path: "../FlutterFramework")
    ],
    targets: [
        .target(
            name: "flutter_ua",
            dependencies: [
                .product(name: "FlutterFramework", package: "FlutterFramework")
            ],
            resources: [
                // The plugin collects no data and uses no required reason APIs. The
                // manifest declares that explicitly.
                .process("PrivacyInfo.xcprivacy")
            ]
        )
    ]
)
