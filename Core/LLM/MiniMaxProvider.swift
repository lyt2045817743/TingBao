import Foundation

final class MiniMaxProvider: LLMProvider, @unchecked Sendable {
    let name = "MiniMax M3"
    let defaultModel = "MiniMax-M3"
    
    private let apiKey: String
    private let endpoint: URL
    private let session: URLSession
    
    init(
        apiKey: String,
        endpoint: URL = URL(string: "https://api.MiniMax.chat/v1/chat/completions")!,
        session: URLSession = .shared
    ) {
        self.apiKey = apiKey
        self.endpoint = endpoint
        self.session = session
    }
    
    func chat(
        messages: [LLMMessage],
        options: LLMOptions
    ) async throws -> LLMResponse {
        let model = options.model ?? defaultModel
        let request = try makeRequest(
            messages: messages,
            model: model,
            options: options,
            stream: false
        )
        
        do {
            let (data, response) = try await session.data(for: request)
            guard let httpResponse = response as? HTTPURLResponse else {
                throw LLMError.invalidResponse
            }
            
            if httpResponse.statusCode == 401 {
                throw LLMError.invalidAPIKey
            }
            if httpResponse.statusCode == 429 {
                throw LLMError.rateLimit
            }
            if httpResponse.statusCode >= 500 {
                throw LLMError.serverError("状态码 \(httpResponse.statusCode)")
            }
            
            return try parseResponse(data: data, model: model)
        } catch let error as LLMError {
            throw error
        } catch let error as URLError {
            throw LLMError.networkError(error.localizedDescription)
        } catch {
            throw LLMError.networkError(error.localizedDescription)
        }
    }
    
    func stream(
        messages: [LLMMessage],
        options: LLMOptions
    ) -> AsyncThrowingStream<String, Error> {
        let model = options.model ?? defaultModel
        return AsyncThrowingStream { continuation in
            let task = Task {
                do {
                    let request = try self.makeRequest(
                        messages: messages,
                        model: model,
                        options: options,
                        stream: true
                    )
                    let (bytes, response) = try await session.bytes(for: request)
                    guard let httpResponse = response as? HTTPURLResponse else {
                        continuation.finish(throwing: LLMError.invalidResponse)
                        return
                    }
                    if httpResponse.statusCode != 200 {
                        continuation.finish(throwing: LLMError.serverError("状态码 \(httpResponse.statusCode)"))
                        return
                    }
                    for try await line in bytes.lines {
                        if line.hasPrefix("data: ") {
                            let payload = String(line.dropFirst(6))
                            if payload == "[DONE]" { break }
                            if let content = self.parseStreamChunk(payload) {
                                continuation.yield(content)
                            }
                        }
                    }
                    continuation.finish()
                } catch {
                    continuation.finish(throwing: error)
                }
            }
            continuation.onTermination = { _ in task.cancel() }
        }
    }
    
    private func makeRequest(
        messages: [LLMMessage],
        model: String,
        options: LLMOptions,
        stream: Bool
    ) throws -> URLRequest {
        var request = URLRequest(url: endpoint)
        request.httpMethod = "POST"
        request.setValue("Bearer \(apiKey)", forHTTPHeaderField: "Authorization")
        request.setValue("application/json", forHTTPHeaderField: "Content-Type")
        request.timeoutInterval = 60
        
        let payload: [String: Any] = [
            "model": model,
            "messages": messages.map { ["role": $0.role.rawValue, "content": $0.content] },
            "temperature": options.temperature,
            "max_tokens": options.maxTokens,
            "stream": stream
        ]
        request.httpBody = try JSONSerialization.data(withJSONObject: payload)
        return request
    }
    
    private func parseResponse(data: Data, model: String) throws -> LLMResponse {
        guard let json = try JSONSerialization.jsonObject(with: data) as? [String: Any],
              let choices = json["choices"] as? [[String: Any]],
              let firstChoice = choices.first,
              let message = firstChoice["message"] as? [String: Any],
              let content = message["content"] as? String else {
            throw LLMError.invalidResponse
        }
        let usage = parseUsage(json["usage"] as? [String: Any])
        let finishReason = firstChoice["finish_reason"] as? String
        return LLMResponse(
            content: content,
            model: model,
            usage: usage,
            finishReason: finishReason
        )
    }
    
    private func parseUsage(_ dict: [String: Any]?) -> LLMUsage {
        guard let dict = dict else { return LLMUsage() }
        return LLMUsage(
            promptTokens: dict["prompt_tokens"] as? Int ?? 0,
            completionTokens: dict["completion_tokens"] as? Int ?? 0,
            totalTokens: dict["total_tokens"] as? Int ?? 0
        )
    }
    
    private func parseStreamChunk(_ payload: String) -> String? {
        guard let data = payload.data(using: .utf8),
              let json = try? JSONSerialization.jsonObject(with: data) as? [String: Any],
              let choices = json["choices"] as? [[String: Any]],
              let first = choices.first,
              let delta = first["delta"] as? [String: Any],
              let content = delta["content"] as? String else {
            return nil
        }
        return content
    }
}

final class MockLLMProvider: LLMProvider, @unchecked Sendable {
    let name = "Mock"
    let defaultModel = "mock-model"
    private let responseDelay: TimeInterval
    
    init(responseDelay: TimeInterval = 0.5) {
        self.responseDelay = responseDelay
    }
    
    func chat(
        messages: [LLMMessage],
        options: LLMOptions
    ) async throws -> LLMResponse {
        try await Task.sleep(nanoseconds: UInt64(responseDelay * 1_000_000_000))
        let content = generateMockResponse(for: messages)
        return LLMResponse(
            content: content,
            model: defaultModel,
            usage: LLMUsage(promptTokens: 100, completionTokens: 200, totalTokens: 300),
            finishReason: "stop"
        )
    }
    
    func stream(messages: [LLMMessage], options: LLMOptions) -> AsyncThrowingStream<String, Error> {
        AsyncThrowingStream { continuation in
            let task = Task {
                let content = generateMockResponse(for: messages)
                let chunks = content.split(separator: "，")
                for chunk in chunks {
                    try? await Task.sleep(nanoseconds: 100_000_000)
                    continuation.yield(String(chunk) + "，")
                }
                continuation.finish()
            }
            continuation.onTermination = { _ in task.cancel() }
        }
    }
    
    private func generateMockResponse(for messages: [LLMMessage]) -> String {
        let lastUserMessage = messages.last(where: { $0.role == .user })?.content ?? ""
        if lastUserMessage.contains("历史") || lastUserMessage.contains("介绍") {
            return "这是一个示例城市的历史介绍。在真实场景中，这里会展示由 AI 生成的 300-500 字背景介绍内容，包括城市的历史沿革、文化特色、著名景点等丰富信息。"
        }
        return "这是 AI 生成的回复示例。"
    }
}
