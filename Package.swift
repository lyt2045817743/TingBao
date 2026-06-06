// swift-tools-version: 5.9
import PackageDescription

let package = Package(
    name: "TingBao",
    platforms: [
        .iOS(.v17)
    ],
    products: [
        .executable(
            name: "TingBao",
            targets: ["TingBao"]
        ),
    ],
    dependencies: [],
    targets: [
        .executableTarget(
            name: "TingBao",
            dependencies: [],
            path: ".",
            sources: [
                "App",
                "Core",
                "Modules"
            ],
            resources: [
                .process("Resources")
            ]
        ),
        .testTarget(
            name: "TingBaoTests",
            dependencies: ["TingBao"],
            path: "Tests/TingBaoTests"
        ),
        .testTarget(
            name: "TingBaoUITests",
            dependencies: ["TingBao"],
            path: "Tests/TingBaoUITests"
        )
    ]
)
