import Foundation
import SwiftUI

@Observable
final class AppConfig {
    static let shared = AppConfig()
    
    var nickname: String
    var theme: ThemeConfig
    var llmProviderName: String
    var llmApiKey: String
    var llmModel: String
    var dailySoftLimit: Int
    var monthlySoftLimit: Int
    
    private init() {
        let defaults = UserDefaults.standard
        self.nickname = defaults.string(forKey: "config.nickname") ?? "婷婷"
        self.theme = ThemeConfig(rawValue: defaults.string(forKey: "config.theme") ?? "") ?? .system
        self.llmProviderName = defaults.string(forKey: "config.llmProvider") ?? "MiniMax M3"
        self.llmApiKey = defaults.string(forKey: "config.llmApiKey") ?? ""
        self.llmModel = defaults.string(forKey: "config.llmModel") ?? "MiniMax-M3"
        self.dailySoftLimit = defaults.integer(forKey: "config.dailySoftLimit").nonZero ?? 100
        self.monthlySoftLimit = defaults.integer(forKey: "config.monthlySoftLimit").nonZero ?? 2000
    }
    
    func save() {
        let defaults = UserDefaults.standard
        defaults.set(nickname, forKey: "config.nickname")
        defaults.set(theme.rawValue, forKey: "config.theme")
        defaults.set(llmProviderName, forKey: "config.llmProvider")
        defaults.set(llmApiKey, forKey: "config.llmApiKey")
        defaults.set(llmModel, forKey: "config.llmModel")
        defaults.set(dailySoftLimit, forKey: "config.dailySoftLimit")
        defaults.set(monthlySoftLimit, forKey: "config.monthlySoftLimit")
    }
    
    static let `default` = AppConfig()
}

enum ThemeConfig: String, CaseIterable, Identifiable {
    case system
    case light
    case dark
    
    var id: String { rawValue }
    
    var displayName: String {
        switch self {
        case .system: return "跟随系统"
        case .light: return "浅色"
        case .dark: return "深色"
        }
    }
    
    var colorScheme: ColorScheme? {
        switch self {
        case .system: return nil
        case .light: return .light
        case .dark: return .dark
        }
    }
}

private extension Int {
    var nonZero: Int? { self == 0 ? nil : self }
}
