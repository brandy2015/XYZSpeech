# XYZSpeech remaining release checks
- [ ] 宿主需要麦克风和语音识别使用说明（NSMicrophoneUsageDescription、NSSpeechRecognitionUsageDescription）。待测：首次授权、拒绝、重复启停、设备断开、iOS 18 实机析构。
- [ ] Exercise a host CocoaPods integration and an SPM host archive.
- [ ] Review host privacy disclosures against actual permission/data paths.
- [ ] Run the manual hosted CI workflow; record the selected Xcode version and result.
- [ ] Review public API and versioning before tagging or merging to stable.
