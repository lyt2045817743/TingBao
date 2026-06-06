import Foundation
import SwiftUI

@MainActor
@Observable
final class VoiceInputCoordinator {
    private let speechRecognizer: SpeechRecognizer
    private let postProcessor: SpeechPostProcessor
    private let itemParser: ItemLocationParser
    private let shoppingParser: ShoppingItemParser
    
    private(set) var isRecording: Bool = false
    private(set) var rawTranscript: String = ""
    private(set) var processedTranscript: String = ""
    private(set) var audioLevel: Float = 0
    private(set) var lastError: SpeechError?
    private(set) var lastResult: VoiceInputResult?
    
    init(
        speechRecognizer: SpeechRecognizer = SpeechRecognizer(),
        postProcessor: SpeechPostProcessor = RuleBasedSpeechPostProcessor()
    ) {
        self.speechRecognizer = speechRecognizer
        self.postProcessor = postProcessor
        self.itemParser = ItemLocationParser()
        self.shoppingParser = ShoppingItemParser()
        
        self.speechRecognizer.onPartialResult = { [weak self] text in
            Task { @MainActor in
                self?.rawTranscript = text
            }
        }
        
        self.speechRecognizer.onFinalResult = { [weak self] text in
            Task { @MainActor in
                self?.handleFinalResult(text)
            }
        }
        
        self.speechRecognizer.onError = { [weak self] error in
            Task { @MainActor in
                self?.lastError = error
                self?.isRecording = false
            }
        }
    }
    
    func startRecording() async throws {
        try await speechRecognizer.startRecording()
        isRecording = true
    }
    
    func stopRecording() {
        speechRecognizer.stopRecording()
        isRecording = false
    }
    
    func cancelRecording() {
        speechRecognizer.cancelRecording()
        isRecording = false
        rawTranscript = ""
        processedTranscript = ""
    }
    
    func clearResult() {
        lastResult = nil
        rawTranscript = ""
        processedTranscript = ""
    }
    
    private func handleFinalResult(_ text: String) {
        let processed = postProcessor.process(text)
        processedTranscript = processed
        isRecording = false
        
        let type = detectInputType(text: text)
        let result = VoiceInputResult(
            rawTranscript: text,
            processedTranscript: processed,
            type: type
        )
        lastResult = result
    }
    
    private func detectInputType(text: String) -> VoiceInputType {
        let lowercased = text.lowercased()
        if lowercased.contains("买") || lowercased.contains("缺") || lowercased.contains("用完") || lowercased.contains("用完了") {
            return .shoppingItem
        }
        if lowercased.contains("在") || lowercased.contains("里") {
            return .itemLocation
        }
        return .unknown
    }
    
    func parseItemLocation() -> ItemLocationParseResult? {
        return itemParser.parse(processedTranscript)
    }
    
    func parseShoppingItem() -> ShoppingItemParseResult? {
        return shoppingParser.parse(processedTranscript)
    }
}
