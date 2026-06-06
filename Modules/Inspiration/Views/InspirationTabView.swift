import SwiftUI

struct InspirationTabView: View {
    var body: some View {
        NavigationStack {
            VStack(spacing: 20) {
                Image(systemName: "lightbulb.fill")
                    .font(.system(size: 60))
                    .foregroundStyle(.yellow)
                
                Text("婷婷的灵感箱")
                    .font(.title)
                    .fontWeight(.bold)
                
                Text("V2.0 开发计划中...")
                    .font(.subheadline)
                    .foregroundStyle(.secondary)
            }
            .navigationTitle("灵感")
        }
    }
}

#Preview {
    InspirationTabView()
}
