import Foundation
import Speech
import AVFoundation

enum SpeechAuthStatus {
    case authorized
    case denied
    case restricted
    case notDetermined
    
    init(_ status: SFSpeechRecognizerAuthorizationStatus) {
        switch status {
        case .authorized: self = .authorized
        case .denied: self = .denied
        case .restricted: self = .restricted
        case .notDetermined: self = .notDetermined
        @unknown default: self = .notDetermined
        }
    }
}

enum SpeechError: LocalizedError {
    case notAuthorized
    case recognizerUnavailable
    case audioEngineFailed
    case recognitionFailed(String)
    case noResult
    
    var errorDescription: String? {
        switch self {
        case .notAuthorized: return "未授权使用语音识别"
        case .recognizerUnavailable: return "当前语言不支持语音识别"
        case .audioEngineFailed: return "无法启动麦克风"
        case .recognitionFailed(let reason): return "识别失败：\(reason)"
        case .noResult: return "没有识别到内容"
        }
    }
}

@MainActor
@Observable
final class SpeechRecognizer: NSObject {
    private let recognizer: SFSpeechRecognizer?
    private let audioEngine = AVAudioEngine()
    private var request: SFSpeechAudioBufferRecognitionRequest?
    private var task: SFSpeechRecognizerTask?
    
    private(set) var transcript: String = ""
    private(set) var isRecording: Bool = false
    private(set) var authStatus: SpeechAuthStatus = .notDetermined
    private(set) var lastError: SpeechError?
    
    var onPartialResult: ((String) -> Void)?
    var onFinalResult: ((String) -> Void)?
    var onError: ((SpeechError) -> Void)?
    
    override init() {
        self.recognizer = SFSpeechRecognizer(locale: Locale(identifier: "zh-CN"))
        super.init()
        self.authStatus = SpeechAuthStatus(SFSpeechRecognizer.authorizationStatus())
    }
    
    func requestAuthorization() async -> SpeechAuthStatus {
        await withCheckedContinuation { continuation in
            SFSpeechRecognizer.requestAuthorization { status in
                let s = SpeechAuthStatus(status)
                Task { @MainActor in
                    self.authStatus = s
                    continuation.resume(returning: s)
                }
            }
        }
    }
    
    func startRecording() async throws {
        guard authStatus == .authorized else {
            let status = await requestAuthorization()
            guard status == .authorized else { throw SpeechError.notAuthorized }
            return
        }
        
        guard let recognizer = recognizer, recognizer.isAvailable else {
            throw SpeechError.recognizerUnavailable
        }
        
        try await requestMicrophoneAccess()
        
        if audioEngine.isRunning {
            stopRecording()
        }
        
        let request = SFSpeechAudioBufferRecognitionRequest()
        request.shouldReportPartialResults = true
        request.requiresOnDeviceRecognition = recognizer.supportsOnDeviceRecognition
        self.request = request
        
        let inputNode = audioEngine.inputNode
        let recordingFormat = inputNode.outputFormat(forBus: 0)
        inputNode.removeTap(onBus: 0)
        inputNode.installTap(onBus: 0, bufferSize: 1024, format: recordingFormat) { [weak self] buffer, _ in
            self?.request?.append(buffer)
        }
        
        audioEngine.prepare()
        do {
            try audioEngine.start()
        } catch {
            throw SpeechError.audioEngineFailed
        }
        
        isRecording = true
        transcript = ""
        lastError = nil
        
        task = recognizer.recognitionTask(with: request) { [weak self] result, error in
            Task { @MainActor in
                guard let self = self else { return }
                if let result = result {
                    self.transcript = result.bestTranscription.formattedString
                    self.onPartialResult?(result.bestTranscription.formattedString)
                    if result.isFinal {
                        self.onFinalResult?(result.bestTranscription.formattedString)
                    }
                }
                if let error = error {
                    let nsError = error as NSError
                    if nsError.code != 1110 {
                        let sErr = SpeechError.recognitionFailed(error.localizedDescription)
                        self.lastError = sErr
                        self.onError?(sErr)
                        self.stopRecording()
                    }
                }
            }
        }
    }
    
    func stopRecording() {
        audioEngine.stop()
        audioEngine.inputNode.removeTap(onBus: 0)
        request?.endAudio()
        task?.finish()
        task = nil
        request = nil
        isRecording = false
    }
    
    func cancelRecording() {
        task?.cancel()
        stopRecording()
    }
    
    private func requestMicrophoneAccess() async throws {
        let status = AVCaptureDevice.authorizationStatus(for: .audio)
        switch status {
        case .authorized: return
        case .notDetermined:
            let granted = await AVCaptureDevice.requestAccess(for: .audio)
            if !granted { throw SpeechError.notAuthorized }
        default:
            throw SpeechError.notAuthorized
        }
    }
}
