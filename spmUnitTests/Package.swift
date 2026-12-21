// swift-tools-version:5.9
// Thin test runner package so `xcodebuild test` does not pick up bidinfluenceSdk.xcodeproj.
import PackageDescription

let package = Package(
    name: "BidinfluenceSDKUnitTests",
    platforms: [
        .iOS(.v15)
    ],
    dependencies: [
        .package(name: "BidinfluenceSDKAppLovin", path: "..")
    ],
    targets: [
        .testTarget(
            name: "bidinfluenceSdkTests",
            dependencies: [
                .product(name: "BidinfluenceSDKAppLovin", package: "BidinfluenceSDKAppLovin")
            ],
            path: "bidinfluenceSdkTests"
        )
    ]
)
