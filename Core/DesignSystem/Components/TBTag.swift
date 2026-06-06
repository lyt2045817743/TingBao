import SwiftUI

struct TBTag: View {
    let text: String
    let color: Color
    let icon: String?
    
    init(_ text: String, color: Color = .tbAccent, icon: String? = nil) {
        self.text = text
        self.color = color
        self.icon = icon
    }
    
    var body: some View {
        HStack(spacing: 4) {
            if let icon = icon {
                Image(systemName: icon)
                    .font(.caption2)
            }
            Text(text)
                .font(TBFont.caption)
        }
        .padding(.horizontal, TBSpacing.xs)
        .padding(.vertical, 4)
        .background(color.opacity(0.15))
        .foregroundStyle(color)
        .clipShape(Capsule())
    }
}

#Preview {
    HStack {
        TBTag("厨房", color: .tbPrimary, icon: "fork.knife")
        TBTag("重要", color: .tbError, icon: "star")
        TBTag("已完成", color: .tbSuccess, icon: "checkmark")
    }
    .padding()
}
