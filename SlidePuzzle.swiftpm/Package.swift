// swift-tools-version: 5.9

// This is a Swift Playgrounds "App Playground" package.
// Open the enclosing `SlidePuzzle.swiftpm` folder in the free Swift Playgrounds
// app on iPad (or Mac) and press Run to build and launch the game on-device —
// no Xcode and no Mac required.

import PackageDescription
import AppleProductTypes

let package = Package(
    name: "SlidePuzzle",
    platforms: [
        .iOS("17.0")
    ],
    products: [
        .iOSApplication(
            name: "SlidePuzzle",
            targets: ["AppModule"],
            bundleIdentifier: "com.slidepuzzle.game",
            displayVersion: "1.0",
            bundleVersion: "1",
            accentColor: .presetColor(.blue),
            supportedDeviceFamilies: [
                .pad,
                .phone
            ],
            supportedInterfaceOrientations: [
                .portrait,
                .landscapeRight,
                .landscapeLeft,
                .portraitUpsideDown(.when(deviceFamilies: [.pad]))
            ]
        )
    ],
    targets: [
        .executableTarget(
            name: "AppModule",
            path: "."
        )
    ]
)
