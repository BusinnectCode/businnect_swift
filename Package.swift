// swift-tools-version:5.7
import PackageDescription

let package = Package(
    name: "Businnect",
    platforms: [.macOS(.v12), .iOS(.v15)],
    products: [.library(name: "Businnect", targets: ["Businnect"])],
    targets: [
        .target(name: "Businnect"),
        .testTarget(name: "BusinnectTests", dependencies: ["Businnect"]),
    ]
)
