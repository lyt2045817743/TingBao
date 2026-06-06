import Foundation

@MainActor
final class CityAIIntroService {
    static let shared = CityAIIntroService()
    
    private let llmClient: LLMClient
    private let featureGate: FeatureGate
    
    init(
        llmClient: LLMClient = .shared,
        featureGate: FeatureGate = .shared
    ) {
        self.llmClient = llmClient
        self.featureGate = featureGate
    }
    
    func generateBackground(for cityName: String, country: String? = nil) async throws -> String {
        let messages = TravelPrompts.cityHistory(
            cityName: cityName,
            country: country,
            nickname: AppConfig.shared.nickname
        )
        let response = try await llmClient.chat(
            messages: messages,
            options: LLMOptions(temperature: 0.7, maxTokens: 800)
        )
        featureGate.record(.llmCityHistory, metadata: [
            "cityName": cityName,
            "tokensUsed": "\(response.usage.totalTokens)"
        ])
        Logger.travel.info("已为城市「\(cityName)」生成 AI 介绍，tokens: \(response.usage.totalTokens)")
        return response.content
    }
}

@MainActor
final class PlaceAIIntroService {
    static let shared = PlaceAIIntroService()
    
    private let llmClient: LLMClient
    private let featureGate: FeatureGate
    
    init(
        llmClient: LLMClient = .shared,
        featureGate: FeatureGate = .shared
    ) {
        self.llmClient = llmClient
        self.featureGate = featureGate
    }
    
    func generateIntroduction(placeName: String, category: PlaceCategory) async throws -> String {
        let messages = TravelPrompts.placeHistory(
            placeName: placeName,
            category: category,
            nickname: AppConfig.shared.nickname
        )
        let response = try await llmClient.chat(
            messages: messages,
            options: LLMOptions(temperature: 0.7, maxTokens: 600)
        )
        featureGate.record(.llmPlaceHistory, metadata: [
            "placeName": placeName,
            "tokensUsed": "\(response.usage.totalTokens)"
        ])
        Logger.travel.info("已为景点「\(placeName)」生成 AI 介绍，tokens: \(response.usage.totalTokens)")
        return response.content
    }
}

@MainActor
final class ExperienceAIIntroService {
    static let shared = ExperienceAIIntroService()
    
    private let llmClient: LLMClient
    private let featureGate: FeatureGate
    
    init(
        llmClient: LLMClient = .shared,
        featureGate: FeatureGate = .shared
    ) {
        self.llmClient = llmClient
        self.featureGate = featureGate
    }
    
    func generateIntroduction(
        title: String,
        type: ExperienceType,
        userNotes: String?
    ) async throws -> String {
        let messages = TravelPrompts.experienceIntroduction(
            title: title,
            type: type,
            userNotes: userNotes,
            nickname: AppConfig.shared.nickname
        )
        let response = try await llmClient.chat(
            messages: messages,
            options: LLMOptions(temperature: 0.7, maxTokens: 500)
        )
        featureGate.record(.llmExperienceIntro, metadata: [
            "title": title,
            "tokensUsed": "\(response.usage.totalTokens)"
        ])
        Logger.travel.info("已为见闻「\(title)」生成 AI 介绍，tokens: \(response.usage.totalTokens)")
        return response.content
    }
}
