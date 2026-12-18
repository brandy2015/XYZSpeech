// swift-tools-version: 6.2
import PackageDescription
let package = Package(name: "XYZSpeech", platforms: [.iOS(.v18)], products: [.library(name: "XYZSpeech", targets: ["XYZSpeech"])], targets: [.target(name: "XYZSpeech", path: "XYZSpeech/Source", swiftSettings: [.defaultIsolation(MainActor.self)])], swiftLanguageModes: [.v6])
