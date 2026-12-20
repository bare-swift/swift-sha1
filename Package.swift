// swift-tools-version: 6.4
// SPDX-License-Identifier: Apache-2.0 WITH LLVM-exception
// Copyright (c) 2026 The bare-swift Project Authors.

import PackageDescription

let package = Package(
    name: "swift-sha1",
    platforms: [.macOS(.v14)],
    products: [
        .library(name: "SHA1", targets: ["SHA1"])
    ],
    dependencies: [
        .package(url: "https://github.com/swiftlang/swift-docc-plugin.git", from: "1.4.0")
    ],
    targets: [
        .target(name: "SHA1"),
        .testTarget(name: "SHA1Tests", dependencies: ["SHA1"])
    ]
)
