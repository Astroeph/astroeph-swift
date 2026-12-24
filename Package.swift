// swift-tools-version: 6.2
import Foundation
import PackageDescription

// The compiled library. In this folder tools/build.sh makes it; who uses a
// release downloads it from here. tools/release.sh prints these lines.
let downloads = "https://github.com/Astroeph/astroeph-swift/releases/download/0.1.0"
#if os(macOS)
let compiled = "CAstroEph.xcframework"
let checksum = "48f36f71a59fb77fcd64d4631621a5b8af649f42e3bc6d05c762db7e13671758"
#else
let compiled = "CAstroEph.artifactbundle"
let checksum = "7e9d4feab613354af75fc6ec9509cb6effdd812aa08f1eef98d2d1435163e756"
#endif

let isHere = FileManager.default.fileExists(atPath: Context.packageDirectory + "/" + compiled)
let library: Target =
    isHere || downloads.isEmpty
    ? .binaryTarget(name: "CAstroEph", path: compiled)
    : .binaryTarget(
        name: "CAstroEph", url: "\(downloads)/\(compiled).zip", checksum: checksum)

let package = Package(
    name: "astroeph-swift",
    platforms: [.macOS(.v11), .iOS(.v13)],
    products: [
        .library(name: "AstroEph", targets: ["AstroEph"])
    ],
    targets: [
        library,
        .target(name: "AstroEph", dependencies: ["CAstroEph"]),
        .executableTarget(
            name: "BirthChart",
            dependencies: ["AstroEph"],
            path: "Examples/BirthChart"
        ),
        .testTarget(
            name: "AstroEphTests",
            dependencies: ["AstroEph"],
            resources: [.copy("Data")]
        ),
    ]
)
