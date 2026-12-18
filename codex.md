# XYZSpeech migration notes
- Branch: spm-ios18; product/target: XYZSpeech; no package resources or third-party package dependencies.
- 音频 tap 不访问可变会话状态或 UIKit；按会话 UUID 丢弃过期回调；停机时移除 tap、结束请求并取消任务。Swift 6.2 的隔离析构仅用于 SPM；旧 CocoaPods 构建保留原析构路径。
- Validation host: M6-2 / Xcode 27.3 / Swift 6.4.4; evidence and limits: [SPM_SUPPORT.md](SPM_SUPPORT.md).
- No podspec or stable-release changes. Before tagging, close the applicable runtime and host integration checks in [todolist.md](todolist.md).
