//
//  SpeechToTextObject.swift
//  SpeechToText
//
//  Created by 张子豪 on 2018/8/16.
//  Copyright © 2018年 zhangqian. All rights reserved.
//

import UIKit
import Speech

public class XYZSpeech: NSObject,SFSpeechRecognizerDelegate {
    static var currentSTT : XYZSpeech?
    enum SystemLanguageX:String {
        case zh,en
    }
    //调整语言
    
    static var SystemLanguage =  "zh-CN"
    var speechRecognizer = SFSpeechRecognizer(locale: Locale.init(identifier: XYZSpeech.SystemLanguage))! //"en-US"//"zh-Hans""en-US"/ //    语言识别变量
    //!"ja-Kana"))!//"zh-Hans"))!//"en-US"))! //"zh-TW" //"fr_FR"
    
    
    
    var recognitionRequest: SFSpeechAudioBufferRecognitionRequest?
    var recognitionTask: SFSpeechRecognitionTask?
    let audioEngine = AVAudioEngine()
    private var tapInstalled = false
    private var recordingID: UUID?
    private var requestingMicrophone = false

    // Construct the audio callback outside MainActor. It only forwards PCM
    // to the request owned by this tap, never reads the UI or mutable session state.
    private nonisolated static func forwardAudio(
        to request: SFSpeechAudioBufferRecognitionRequest
    ) -> AVAudioNodeTapBlock {
        return { buffer, _ in request.append(buffer) }
    }

    private func stopRecording() {
        recordingID = nil
        audioEngine.stop()
        if tapInstalled {
            let node = audioEngine.inputNode
            node.removeTap(onBus: 0)
            node.reset()
            tapInstalled = false
        }
        recognitionRequest?.endAudio()
        recognitionTask?.cancel()
        recognitionTask = nil
        recognitionRequest = nil
    }
    var SpeechBTN:UIButton?
    var commentTextField:UITextField?
    var 费用Field:UITextField?
    
    static func 切换语言状态()  {
        if XYZSpeech.SystemLanguage !=  "en-US"{
            print("切换了英文")
            XYZSpeech.SystemLanguage = "en-US"
            XYZSpeech.currentSTT?.speechRecognizer = SFSpeechRecognizer(locale: Locale.init(identifier: XYZSpeech.SystemLanguage))!
            
        }else{
            print("切换了中文")
            XYZSpeech.SystemLanguage = "zh-CN"
            XYZSpeech.currentSTT?.speechRecognizer = SFSpeechRecognizer(locale: Locale.init(identifier: XYZSpeech.SystemLanguage))!
        }
        
        
    }
    
    override init() {
        
    }
    
    init(SpeechBTN:UIButton,commentTextField:UITextField,费用Field:UITextField) {

        XYZSpeech.currentSTT?.speechRecognizer = SFSpeechRecognizer(locale: Locale.init(identifier: XYZSpeech.SystemLanguage))!
        
        
        self.SpeechBTN = SpeechBTN
        self.commentTextField = commentTextField
        self.费用Field = 费用Field
    }
    
    func 配置初始状态()  {
        
        speechRecognizer.delegate = self
        
        
        SFSpeechRecognizer.requestAuthorization { @Sendable [weak self] status in
            let enabled = status == .authorized
            Task { @MainActor [weak self] in self?.SpeechBTN?.isEnabled = enabled }
        }
    }
    
    

    func 切换识别状态(SpeechBTN:UIButton,commentTextField:UITextField,费用Field:UITextField) {
        
        if audioEngine.isRunning {
            
            commentTextField.text = ""
//            afterDelay(1, closure: {
//                self.commentTextField?.text = ""
//                self.commentTextField?.placeholder = "点按话筒语音输入"
//            })
            
            stopRecording()

            SpeechBTN.isEnabled = true
//            SpeechBTN.setTitle("Start Recording", for: .normal)
            SpeechBTN.setImage(#imageLiteral(resourceName: "语音"), for: .normal)
            
            
            
        } else {
            SpeechBTN.setImage(#imageLiteral(resourceName: "语音开始"), for: .normal)
             commentTextField.placeholder = "备注"
            
            startRecording(SpeechBTN: SpeechBTN, commentTextField: commentTextField, 费用Field: 费用Field)
            
        
        }
    }
    
    
    func startRecording(SpeechBTN:UIButton,commentTextField:UITextField,费用Field:UITextField)  {
        
        guard !requestingMicrophone else { return }
        if AVCaptureDevice.authorizationStatus(for: .audio) == .notDetermined {
            requestingMicrophone = true
            SpeechBTN.isEnabled = false
            AVCaptureDevice.requestAccess(for: .audio) {
                @Sendable [weak self, weak SpeechBTN, weak commentTextField, weak 费用Field] granted in
                Task { @MainActor [weak self, weak SpeechBTN, weak commentTextField, weak 费用Field] in
                    guard let self else { return }
                    self.requestingMicrophone = false
                    SpeechBTN?.isEnabled = true
                    guard granted, let SpeechBTN, let commentTextField, let 费用Field else {
                        SpeechBTN?.setImage(#imageLiteral(resourceName: "语音"), for: .normal)
                        return
                    }
                    self.startRecording(SpeechBTN: SpeechBTN, commentTextField: commentTextField, 费用Field: 费用Field)
                }
            }
            return
        }

        stopRecording()
        guard SFSpeechRecognizer.authorizationStatus() == .authorized,
              AVCaptureDevice.authorizationStatus(for: .audio) == .authorized,
              speechRecognizer.isAvailable else {
            SpeechBTN.isEnabled = true
            SpeechBTN.setImage(#imageLiteral(resourceName: "语音"), for: .normal)
            return
        }

        do {
            let audioSession = AVAudioSession.sharedInstance()
            try audioSession.setCategory(.record, mode: .measurement, options: .allowAirPlay)
            try audioSession.setActive(true)
            let inputNode = audioEngine.inputNode
            let format = inputNode.outputFormat(forBus: 0)
            guard format.channelCount > 0, format.sampleRate > 0 else {
                SpeechBTN.setImage(#imageLiteral(resourceName: "语音"), for: .normal)
                SpeechBTN.isEnabled = true
                return
            }

            let request = SFSpeechAudioBufferRecognitionRequest()
            request.shouldReportPartialResults = true
            let id = UUID()
            recordingID = id
            recognitionRequest = request
            recognitionTask = speechRecognizer.recognitionTask(with: request) {
                @Sendable [weak self, weak SpeechBTN] result, error in
                guard error != nil || result?.isFinal == true else { return }
                Task { @MainActor [weak self, weak SpeechBTN] in
                    guard let self, self.recordingID == id else { return }
                    self.stopRecording()
                    SpeechBTN?.isEnabled = true
                    SpeechBTN?.setImage(#imageLiteral(resourceName: "语音"), for: .normal)
                }
            }
            inputNode.installTap(onBus: 0, bufferSize: 1024, format: format, block: Self.forwardAudio(to: request))
            tapInstalled = true
            audioEngine.prepare()
            try audioEngine.start()
        } catch {
            stopRecording()
            SpeechBTN.isEnabled = true
            SpeechBTN.setImage(#imageLiteral(resourceName: "语音"), for: .normal)
            print("audioEngine couldn't start: \(error)")
            return
        }

        commentTextField.placeholder = "请靠近话筒"
        费用Field.placeholder = "主要识别花了后面的费用"

    }
    
    
    public func speechRecognizer(_ speechRecognizer: SFSpeechRecognizer, availabilityDidChange available: Bool) {
        if available {
            SpeechBTN?.isEnabled = true
        } else {
            SpeechBTN?.isEnabled = false
        }
    }
    
    #if compiler(>=6.2) && SWIFT_PACKAGE
    isolated deinit {
        commentTextField?.resignFirstResponder()
        stopRecording()
        NotificationCenter.default.removeObserver(self)
    }
    #else
    deinit {
        commentTextField?.resignFirstResponder()
        stopRecording()
        NotificationCenter.default.removeObserver(self)
    }
    #endif
    
}






//SpeechBTN.isEnabled = false
//currentSTT = SpeechToTextObject(SpeechBTN: SpeechBTN)
//currentSTT?.speechRecognizer.delegate = self
//currentSTT?.配置初始状态()
//
//
// currentSTT?.切换识别状态(SpeechBTN: SpeechBTN, TextView: TextView)
