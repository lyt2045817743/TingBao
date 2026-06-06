import SwiftUI
import SwiftData

@main
struct TingBaoApp: App {
    let modelContainer: ModelContainer
    
    init() {
        let schema = Schema([])
        let config = ModelConfiguration("TingBao", schema: schema)
        self.modelContainer = try! ModelContainer(for: schema, configurations: config)
    }
    
    var body: some Scene {
        WindowGroup {
            RootView()
                .modelContainer(modelContainer)
        }
    }
}
