import Foundation

enum FeatureTier: String, Codable, CaseIterable, Sendable {
    case free
    case paid
    
    var displayName: String {
        switch self {
        case .free: return "免费"
        case .paid: return "付费"
        }
    }
}

enum FeatureCategory: String, Codable, Sendable {
    case llm
    case vision
    case translation
    case cloudSync
    case other
    
    var displayName: String {
        switch self {
        case .llm: return "AI"
        case .vision: return "视觉"
        case .translation: return "翻译"
        case .cloudSync: return "云同步"
        case .other: return "其他"
        }
    }
}

enum Feature: String, CaseIterable, Identifiable, Codable, Sendable {
    case llmCityHistory
    case llmPlaceHistory
    case llmExperienceIntro
    case llmRecipeRecommend
    case llmInspirationSummary
    case llmHealthReportAnalysis
    case llmPhotoObjectRecognition
    
    var id: String { rawValue }
    
    var displayName: String {
        switch self {
        case .llmCityHistory: return "城市历史介绍"
        case .llmPlaceHistory: return "景点历史介绍"
        case .llmExperienceIntro: return "见闻介绍"
        case .llmRecipeRecommend: return "食材推荐"
        case .llmInspirationSummary: return "灵感摘要"
        case .llmHealthReportAnalysis: return "健康报告分析"
        case .llmPhotoObjectRecognition: return "物品识别"
        }
    }
    
    var category: FeatureCategory {
        switch self {
        case .llmCityHistory, .llmPlaceHistory, .llmExperienceIntro,
             .llmRecipeRecommend, .llmInspirationSummary, .llmHealthReportAnalysis:
            return .llm
        case .llmPhotoObjectRecognition:
            return .vision
        }
    }
    
    var tier: FeatureTier {
        switch self {
        case .llmCityHistory, .llmPlaceHistory, .llmExperienceIntro,
             .llmRecipeRecommend, .llmInspirationSummary, .llmHealthReportAnalysis,
             .llmPhotoObjectRecognition:
            return .paid
        }
    }
    
    var estimatedCostPerCall: Decimal {
        switch self {
        case .llmCityHistory, .llmPlaceHistory: return 0.05
        case .llmExperienceIntro, .llmRecipeRecommend, .llmInspirationSummary: return 0.03
        case .llmHealthReportAnalysis, .llmPhotoObjectRecognition: return 0.08
        }
    }
    
    var iconName: String {
        switch self {
        case .llmCityHistory, .llmPlaceHistory, .llmExperienceIntro: return "text.book.closed"
        case .llmRecipeRecommend: return "fork.knife"
        case .llmInspirationSummary: return "lightbulb"
        case .llmHealthReportAnalysis: return "heart.text.square"
        case .llmPhotoObjectRecognition: return "camera.viewfinder"
        }
    }
}
