import SwiftUI

struct RootView: View {
    var body: some View {
        TabView {
            HomeTabView()
                .tabItem {
                    Label("的家", systemImage: "house")
                }
            
            TravelTabView()
                .tabItem {
                    Label("旅行", systemImage: "airplane")
                }
            
            EmptyView()
                .tabItem {
                    Label("更多", systemImage: "plus")
                }
            
            InspirationTabView()
                .tabItem {
                    Label("灵感", systemImage: "lightbulb")
                }
            
            ProfileTabView()
                .tabItem {
                    Label("我的", systemImage: "person")
                }
        }
    }
}

#Preview {
    RootView()
}
