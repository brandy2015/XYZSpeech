# XYZSpeech Swift Package Manager support / 支持说明
- iOS/iPadOS 18+, Swift 6 language mode; Swift tools 6.2 (Xcode with Swift 6.2 or later).
- In Xcode, add the repository URL, pick the `main` branch and link `XYZSpeech`. Branch is a migration candidate, not a stable release.
- SwiftPM example / 清单示例:
  ```swift
  .package(url: "https://github.com/brandy2015/XYZSpeech.git", branch: "main")
  // Target dependencies:
  .product(name: "XYZSpeech", package: "XYZSpeech")
  // Source:
  import XYZSpeech
  ```
- No external SwiftPM dependency or package resource. Do not link the Pod and package in the same app. The original podspec is unchanged. Host apps keep ownership of permission strings and their privacy disclosures.
- The audio tap forwards PCM to its own request without touching UIKit or mutable session state. Session IDs discard stale results. Teardown removes the tap, ends audio and cancels the task.
- 音频 tap 不访问可变会话状态或 UIKit；按会话 UUID 丢弃过期回调；停机时移除 tap、结束请求并取消任务。Swift 6.2 的隔离析构仅用于 SPM；旧 CocoaPods 构建保留原析构路径。
- 宿主需要麦克风和语音识别使用说明（NSMicrophoneUsageDescription、NSSpeechRecognitionUsageDescription）。待测：首次授权、拒绝、重复启停、设备断开、iOS 18 实机析构。
- Verified on M6-2, Xcode 27.3 (27C47), Swift 6.4.4, iOS 27.3 SDK: Swift 6 consumer build for generic iOS Simulator at iOS 18.0 deployment target; Swift 5 source typecheck at iOS 13.0. This is not an iOS 18 runtime, physical device, full CocoaPods integration, or App Store archive test.
- CI: manual package build workflow supplied; no hosted CI result claimed.

## Distribution policy

Only SwiftPM on `main` is maintained. Prior CocoaPods releases and tags are unchanged; [pre-cutover source](https://github.com/brandy2015/XYZSpeech/tree/db36c54a85d97743f7a8ab37e9b4d8b0c8f5c886). No CocoaPods release is part of this cutover.
