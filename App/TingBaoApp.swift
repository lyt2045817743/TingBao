import SwiftUI
import SwiftData

@main
struct TingBaoApp: App {
    @State private var appConfig = AppConfig.shared
    @State private var featureGate = FeatureGate.shared
    @State private var llmClient = LLMClient.shared
    
    var body: some Scene {
        WindowGroup {
            RootView()
                .environment(appConfig)
                .environment(featureGate)
                .environment(llmClient)
                .preferredColorScheme(appConfig.theme.colorScheme)
                .withToast()
        }
    }
}
