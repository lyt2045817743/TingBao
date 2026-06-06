import SwiftUI

struct TravelTabView: View {
    var body: some View {
        NavigationStack {
            VStack(spacing: 20) {
                Image(systemName: "airplane")
                    .font(.system(size: 60))
                    .foregroundStyle(.green)
                
                Text("婷婷的旅行")
                    .font(.title)
                    .fontWeight(.bold)
                
                Text("M5 里程碑开发中...")
                    .font(.subheadline)
                    .foregroundStyle(.secondary)
            }
            .navigationTitle("旅行")
        }
    }
}

#Preview {
    TravelTabView()
}
