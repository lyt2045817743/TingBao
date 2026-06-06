import SwiftUI

struct HomeTabView: View {
    var body: some View {
        NavigationStack {
            VStack(spacing: 20) {
                Image(systemName: "house.fill")
                    .font(.system(size: 60))
                    .foregroundStyle(.blue)
                
                Text("婷婷的家")
                    .font(.title)
                    .fontWeight(.bold)
                
                Text("M3 里程碑开发中...")
                    .font(.subheadline)
                    .foregroundStyle(.secondary)
            }
            .navigationTitle("的家")
        }
    }
}

#Preview {
    HomeTabView()
}
