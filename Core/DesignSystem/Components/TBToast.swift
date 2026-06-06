import SwiftUI

enum ToastVariant {
    case info
    case success
    case warning
    case error
    
    var icon: String {
        switch self {
        case .info: return "info.circle.fill"
        case .success: return "checkmark.circle.fill"
        case .warning: return "exclamationmark.triangle.fill"
        case .error: return "xmark.octagon.fill"
        }
    }
    
    var color: Color {
        switch self {
        case .info: return .tbInfo
        case .success: return .tbSuccess
        case .warning: return .tbWarning
        case .error: return .tbError
        }
    }
}

@Observable
final class ToastManager {
    static let shared = ToastManager()
    var currentToast: ToastMessage?
    
    private init() {}
    
    func show(_ message: String, variant: ToastVariant = .info, duration: TimeInterval = 2.5) {
        currentToast = ToastMessage(message: message, variant: variant)
        Task { @MainActor in
            try? await Task.sleep(nanoseconds: UInt64(duration * 1_000_000_000))
            withAnimation { currentToast = nil }
        }
    }
}

struct ToastMessage: Identifiable, Equatable {
    let id = UUID()
    let message: String
    let variant: ToastVariant
}

struct TBToastView: View {
    let message: ToastMessage
    
    var body: some View {
        HStack(spacing: TBSpacing.xs) {
            Image(systemName: message.variant.icon)
                .foregroundStyle(message.variant.color)
            Text(message.message)
                .font(TBFont.bodyEmphasized)
                .foregroundStyle(.primary)
        }
        .padding(.horizontal, TBSpacing.md)
        .padding(.vertical, TBSpacing.sm)
        .background(.ultraThinMaterial)
        .clipShape(Capsule())
        .shadow(color: .black.opacity(0.1), radius: 10, x: 0, y: 4)
    }
}

struct TBToastModifier: ViewModifier {
    @Bindable var manager: ToastManager = .shared
    
    func body(content: Content) -> some View {
        content
            .overlay(alignment: .top) {
                if let toast = manager.currentToast {
                    TBToastView(message: toast)
                        .padding(.top, TBSpacing.lg)
                        .transition(.move(edge: .top).combined(with: .opacity))
                }
            }
            .animation(.spring(response: 0.3, dampingFraction: 0.7), value: manager.currentToast)
    }
}

extension View {
    func withToast() -> some View {
        modifier(TBToastModifier())
    }
}

#Preview {
    VStack {
        TBButton("显示 Toast") {
            ToastManager.shared.show("已记录", variant: .success)
        }
        .padding()
    }
    .withToast()
}
