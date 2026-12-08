// swift-tools-version:5.9
import PackageDescription

let package = Package(
  name: "TugboatHelper",
  platforms: [.macOS(.v13)],
  targets: [
    .executableTarget(name: "TugboatHelper", path: "Sources/TugboatHelper"),
  ]
)
