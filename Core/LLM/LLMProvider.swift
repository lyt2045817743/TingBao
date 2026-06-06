import Foundation

enum LLMRole: String, Codable, Sendable {
    case system
    case user
    case assistant
}

struct LLMMessage: Codable, Sendable {
    let role: LLMRole
    let content: String
    
    init(role: LLMRole, content: String) {
        self.role = role
        self.content = content
    }
    
    static func system(_ content: String) -> LLMMessage {
        LLMMessage(role: .system, content: content)
    }
    
    static func user(_ content: String) -> LLMMessage {
        LLMMessage(role: .user, content: content)
    }
    
    static func assistant(_ content: String) -> LLMMessage {
        LLMMessage(role: .assistant, content: content)
    }
}

struct LLMOptions: Sendable {
    var temperature: Double = 0.7
    var maxTokens: Int = 1000
    var model: String? = nil
    var stream: Bool = false
    
    init(
        temperature: Double = 0.7,
        maxTokens: Int = 1000,
        model: String? = nil,
        stream: Bool = false
    ) {
        self.temperature = temperature
        self.maxTokens = maxTokens
        self.model = model
        self.stream = stream
    }
}

struct LLMUsage: Codable, Sendable {
    let promptTokens: Int
    let completionTokens: Int
    let totalTokens: Int
    
    init(promptTokens: Int = 0, completionTokens: Int = 0, totalTokens: Int = 0) {
        self.promptTokens = promptTokens
        self.completionTokens = completionTokens
        self.totalTokens = totalTokens
    }
}

struct LLMResponse: Sendable {
    let content: String
    let model: String
    let usage: LLMUsage
    let finishReason: String?
}

enum LLMError: LocalizedError {
    case invalidAPIKey
    case rateLimit
    case networkError(String)
    case serverError(String)
    case invalidResponse
    case cancelled
    
    var errorDescription: String? {
        switch self {
        case .invalidAPIKey: return "API Key 无效"
        case .rateLimit: return "请求过于频繁，请稍后再试"
        case .networkError(let msg): return "网络错误：\(msg)"
        case .serverError(let msg): return "服务器错误：\(msg)"
        case .invalidResponse: return "返回数据格式错误"
        case .cancelled: return "请求已取消"
        }
    }
}

protocol LLMProvider: Sendable {
    var name: String { get }
    var defaultModel: String { get }
    
    func chat(
        messages: [LLMMessage],
        options: LLMOptions
    ) async throws -> LLMResponse
    
    func stream(
        messages: [LLMMessage],
        options: LLMOptions
    ) -> AsyncThrowingStream<String, Error>
}
