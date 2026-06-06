import Foundation

@Observable
final class LLMClient {
    static let shared = LLMClient()
    
    private(set) var currentProvider: LLMProvider
    
    init(provider: LLMProvider? = nil) {
        if let provider = provider {
            self.currentProvider = provider
        } else {
            let apiKey = AppConfig.shared.llmApiKey
            if apiKey.isEmpty {
                self.currentProvider = MockLLMProvider()
            } else {
                self.currentProvider = MiniMaxProvider(apiKey: apiKey)
            }
        }
    }
    
    func switchProvider(_ provider: LLMProvider) {
        self.currentProvider = provider
    }
    
    func refreshFromConfig() {
        let apiKey = AppConfig.shared.llmApiKey
        if apiKey.isEmpty {
            self.currentProvider = MockLLMProvider()
        } else {
            self.currentProvider = MiniMaxProvider(apiKey: apiKey)
        }
    }
    
    func chat(
        messages: [LLMMessage],
        options: LLMOptions = LLMOptions()
    ) async throws -> LLMResponse {
        return try await currentProvider.chat(messages: messages, options: options)
    }
    
    func stream(
        messages: [LLMMessage],
        options: LLMOptions = LLMOptions()
    ) -> AsyncThrowingStream<String, Error> {
        return currentProvider.stream(messages: messages, options: options)
    }
}
