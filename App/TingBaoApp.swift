import SwiftUI
import SwiftData

@main
struct TingBaoApp: App {
    @State private var appConfig = AppConfig.shared
    @State private var featureGate = FeatureGate.shared
    @State private var llmClient = LLMClient.shared
    
    let modelContainer: ModelContainer
    
    init() {
        let schema = Schema([
            Room.self,
            Item.self,
            Tag.self,
            ShoppingItem.self,
            Trip.self,
            City.self,
            Place.self,
            Experience.self
        ])
        let config = ModelConfiguration("TingBao", schema: schema)
        do {
            modelContainer = try ModelContainer(for: schema, configurations: config)
        } catch {
            fatalError("无法创建 ModelContainer: \(error)")
        }
    }
    
    var body: some Scene {
        WindowGroup {
            RootView()
                .modelContainer(modelContainer)
                .environment(appConfig)
                .environment(featureGate)
                .environment(llmClient)
                .preferredColorScheme(appConfig.theme.colorScheme)
                .withToast()
                .task {
                    HomeInitialization.bootstrapIfNeeded(modelContext: modelContainer.mainContext)
                }
        }
    }
}
