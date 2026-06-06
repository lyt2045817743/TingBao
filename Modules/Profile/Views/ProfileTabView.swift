import SwiftUI

struct ProfileTabView: View {
    var body: some View {
        NavigationStack {
            VStack(spacing: 20) {
                Image(systemName: "person.circle.fill")
                    .font(.system(size: 60))
                    .foregroundStyle(.purple)
                
                Text("我的")
                    .font(.title)
                    .fontWeight(.bold)
                
                Text("M7 里程碑开发中...")
                    .font(.subheadline)
                    .foregroundStyle(.secondary)
            }
            .navigationTitle("我的")
        }
    }
}

#Preview {
    ProfileTabView()
}
