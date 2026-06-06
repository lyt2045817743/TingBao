import SwiftUI

struct TBCard<Content: View>: View {
    let content: () -> Content
    
    init(@ViewBuilder content: @escaping () -> Content) {
        self.content = content
    }
    
    var body: some View {
        content()
            .padding(TBSpacing.md)
            .background(Color.backgroundSecondary)
            .clipShape(RoundedRectangle(cornerRadius: TBRadius.lg))
            .overlay {
                RoundedRectangle(cornerRadius: TBRadius.lg)
                    .stroke(Color.tbSubtle.opacity(0.15), lineWidth: 0.5)
            }
    }
}

#Preview {
    TBCard {
        VStack(alignment: .leading, spacing: TBSpacing.xs) {
            Text("卡片标题").font(TBFont.headline)
            Text("卡片内容").font(TBFont.body)
        }
    }
    .padding()
}
