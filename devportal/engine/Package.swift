// swift-tools-version:5.9
// The developer portal's engine runner. Sources/aos-engine holds main.swift plus
// the app's engine sources, copied in by tools/engine-sources.sh at build time
// (never committed - see .gitignore).
import PackageDescription
let package = Package(name: "aos-engine", targets: [
  .executableTarget(name: "aos-engine", path: "Sources/aos-engine"),
])
