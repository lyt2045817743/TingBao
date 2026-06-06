import SwiftUI

enum TBButtonStyleVariant {
    case primary
    case secondary
    case tertiary
    case destructive
    
    var backgroundColor: Color {
        switch self {
        case .primary: return .tbPrimary
        case .secondary: return .tbSecondary
        case .tertiary: return .clear
        case .destructive: return .tbError
        }
    }
    
    var foregroundColor: Color {
        switch self {
        case .primary: return .white
        case .secondary: return .tbText
        case .tertiary: return .tbPrimary
        case .destructive: return .white
        }
    }
    
    var borderColor: Color {
        switch self {
        case .primary, .destructive: return .clear
        case .secondary, .tertiary: return .tbPrimary.opacity(0.3)
        }
    }
}

struct TBButton: View {
    let title: String
    let icon: String?
    let variant: TBButtonStyleVariant
    let action: () -> Void
    
    @State private var isPressed = false
    
    init(
        _ title: String,
        icon: String? = nil,
        variant: TBButtonStyleVariant = .primary,
        action: @escaping () -> Void
    ) {
        self.title = title
        self.icon = icon
        self.variant = variant
        self.action = action
    }
    
    var body: some View {
        Button(action: action) {
            HStack(spacing: TBSpacing.xs) {
                if let icon = icon {
                    Image(systemName: icon)
                }
                Text(title)
                    .font(TBFont.bodyEmphasized)
            }
            .frame(maxWidth: .infinity, minHeight: 48)
            .foregroundStyle(variant.foregroundColor)
            .background(variant.backgroundColor)
            .overlay {
                RoundedRectangle(cornerRadius: TBRadius.md)
                    .stroke(variant.borderColor, lineWidth: 1)
            }
            .clipShape(RoundedRectangle(cornerRadius: TBRadius.md))
            .scaleEffect(isPressed ? 0.96 : 1.0)
        }
        .buttonStyle(.plain)
        .simultaneousGesture(
            DragGesture(minimumDistance: 0)
                .onChanged { _ in
                    if !isPressed {
                        withAnimation(.easeInOut(duration: 0.1)) { isPressed = true }
                    }
                }
                .onEnded { _ in
                    withAnimation(.easeInOut(duration: 0.1)) { isPressed = false }
                }
        )
    }
}

#Preview {
    VStack(spacing: TBSpacing.md) {
        TBButton("主要按钮", icon: "house") {}
        TBButton("次要按钮", icon: "airplane", variant: .secondary) {}
        TBButton("文字按钮", variant: .tertiary) {}
        TBButton("删除", icon: "trash", variant: .destructive) {}
    }
    .padding()
}
