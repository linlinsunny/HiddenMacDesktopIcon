// swift-tools-version: 5.9
import PackageDescription

let package = Package(
    name: "hiddenME",
    platforms: [.macOS(.v13)],
    products: [
        .executable(name: "hiddenME", targets: ["hiddenME"])
    ],
    targets: [
        .executableTarget(
            name: "hiddenME",
            path: "Sources/hiddenME",
            exclude: ["Info.plist"],
            linkerSettings: [.linkedFramework("Carbon")]
        )
    ]
)