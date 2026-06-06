import Foundation

enum AppError: LocalizedError {
    case permissionDenied(String)
    case speechRecognitionFailed(String)
    case llmUnavailable(String)
    case dataCorrupted(String)
    case networkTimeout
    case validation(String)
    case unknown(String)
    
    var errorDescription: String? {
        switch self {
        case .permissionDenied(let feature): return "未授权使用「\(feature)」，请在设置中开启"
        case .speechRecognitionFailed(let reason): return "语音识别失败：\(reason)"
        case .llmUnavailable(let reason): return "AI 服务不可用：\(reason)"
        case .dataCorrupted(let reason): return "数据异常：\(reason)"
        case .networkTimeout: return "网络连接超时"
        case .validation(let reason): return "输入有误：\(reason)"
        case .unknown(let reason): return "出错了：\(reason)"
        }
    }
    
    var isRecoverable: Bool {
        switch self {
        case .permissionDenied, .llmUnavailable, .networkTimeout: return true
        case .speechRecognitionFailed, .dataCorrupted, .validation, .unknown: return false
        }
    }
}
