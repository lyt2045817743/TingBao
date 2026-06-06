import SwiftUI

struct TBTextField: View {
    let placeholder: String
    @Binding var text: String
    let icon: String?
    
    init(_ placeholder: String, text: Binding<String>, icon: String? = nil) {
        self.placeholder = placeholder
        self._text = text
        self.icon = icon
    }
    
    var body: some View {
        HStack(spacing: TBSpacing.xs) {
            if let icon = icon {
                Image(systemName: icon)
                    .foregroundStyle(.secondary)
                    .frame(width: 20)
            }
            TextField(placeholder, text: $text)
                .font(TBFont.body)
        }
        .padding(.horizontal, TBSpacing.md)
        .padding(.vertical, TBSpacing.sm)
        .background(Color.backgroundSecondary)
        .clipShape(RoundedRectangle(cornerRadius: TBRadius.md))
        .overlay {
            RoundedRectangle(cornerRadius: TBRadius.md)
                .stroke(Color.tbSubtle.opacity(0.2), lineWidth: 0.5)
        }
    }
}

#Preview {
    @Previewable @State var text = ""
    return TBTextField("搜索物品", text: $text, icon: "magnifyingglass")
        .padding()
}
