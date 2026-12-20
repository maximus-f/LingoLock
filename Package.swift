// swift-tools-version: 6.0
import PackageDescription

// Run the same scheduling and storage tests with the Swift command line tools.
let package = Package(
    name: "LingoLockCore",
    platforms: [.macOS(.v14), .iOS(.v17)],
    targets: [
        .target(name: "WordFramework", path: "WordFramework",
                exclude: ["WordFramework.h", "WordFramework.docc"]),
        .testTarget(name: "WordFrameworkTests", dependencies: ["WordFramework"],
                    path: "WordFrameworkTests")
    ]
)
