// swift-tools-version: 6.2
import Foundation
import PackageDescription

// The compiled library. In this folder tools/build.sh makes it; who uses a
// release downloads it from here. tools/release.sh prints these lines.
let downloads = ""
#if os(macOS)
let compiled = "CAstroEph.xcframework"
let checksum = ""
#else
let compiled = "CAstroEph.artifactbundle"
let checksum = ""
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
