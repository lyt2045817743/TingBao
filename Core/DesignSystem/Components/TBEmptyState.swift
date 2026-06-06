import SwiftUI

struct TBEmptyState: View {
    let icon: String
    let title: String
    let message: String
    let actionTitle: String?
    let action: (() -> Void)?
    
    init(
        icon: String,
        title: String,
        message: String,
        actionTitle: String? = nil,
        action: (() -> Void)? = nil
    ) {
        self.icon = icon
        self.title = title
        self.message = message
        self.actionTitle = actionTitle
        self.action = action
    }
    
    var body: some View {
        VStack(spacing: TBSpacing.md) {
            Image(systemName: icon)
                .font(.system(size: 60))
                .foregroundStyle(.secondary)
            
            Text(title)
                .font(TBFont.title3)
                .foregroundStyle(.primary)
            
            Text(message)
                .font(TBFont.body)
                .foregroundStyle(.secondary)
                .multilineTextAlignment(.center)
            
            if let actionTitle = actionTitle, let action = action {
                TBButton(actionTitle, icon: "plus", action: action)
                    .frame(maxWidth: 200)
                    .padding(.top, TBSpacing.xs)
            }
        }
        .padding(TBSpacing.xl)
        .frame(maxWidth: .infinity, maxHeight: .infinity)
    }
}

#Preview {
    TBEmptyState(
        icon: "tray",
        title: "还没有物品",
        message: "添加第一个物品来开始整理你的家",
        actionTitle: "添加物品"
    ) {}
}
