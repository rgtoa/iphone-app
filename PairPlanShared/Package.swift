// swift-tools-version: 5.10
import PackageDescription

let package = Package(
    name: "PairPlanShared",
    platforms: [.iOS(.v17)],
    products: [
        .library(name: "PairPlanShared", targets: ["PairPlanShared"]),
    ],
    targets: [
        .target(name: "PairPlanShared"),
    ]
)
