import SwiftUI
import SwiftData

struct VoiceInputSheet: View {
    @Environment(\.dismiss) private var dismiss
    @Environment(\.modelContext) private var modelContext
    @Query(sort: \Room.sortIndex) private var rooms: [Room]
    
    @State private var coordinator = VoiceInputCoordinator()
    @State private var showRawTranscript = false
    @State private var showConfirmation = false
    @State private var pendingResult: VoiceInputResult?
    @State private var pendingItemResult: ItemLocationParseResult?
    @State private var pendingShoppingResult: ShoppingItemParseResult?
    
    var body: some View {
        NavigationStack {
            VStack(spacing: TBSpacing.lg) {
                if coordinator.isRecording {
                    recordingView
                } else if showConfirmation, let result = pendingResult {
                    confirmationView(for: result)
                } else {
                    idleView
                }
            }
            .padding(TBSpacing.md)
            .navigationTitle("语音输入")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .cancellationAction) {
                    Button(AppText.cancel.localized) {
                        coordinator.cancelRecording()
                        dismiss()
                    }
                }
            }
        }
    }
    
    private var idleView: some View {
        VStack(spacing: TBSpacing.lg) {
            Spacer()
            
            Image(systemName: "mic.circle.fill")
                .font(.system(size: 100))
                .foregroundStyle(.tbPrimary.opacity(0.3))
            
            Text("点击麦克风开始说话")
                .font(TBFont.title3)
                .foregroundStyle(.secondary)
            
            Text("例如：\n「电烙铁放在书房的第二个抽屉」\n「盐快用完了」")
                .font(TBFont.body)
                .foregroundStyle(.secondary)
                .multilineTextAlignment(.center)
            
            Spacer()
            
            VoiceInputButton(coordinator: coordinator) { result in
                handleResult(result)
            }
            
            Spacer()
        }
    }
    
    private var recordingView: some View {
        VStack(spacing: TBSpacing.lg) {
            Spacer()
            
            VStack(spacing: TBSpacing.xs) {
                Text("正在聆听...")
                    .font(TBFont.body)
                    .foregroundStyle(.secondary)
                
                Text(coordinator.rawTranscript.isEmpty ? "..." : coordinator.rawTranscript)
                    .font(TBFont.title3)
                    .multilineTextAlignment(.center)
                    .frame(maxHeight: 120)
            }
            .padding()
            .frame(maxWidth: .infinity)
            .background(Color.backgroundSecondary)
            .clipShape(RoundedRectangle(cornerRadius: TBRadius.lg))
            
            Spacer()
            
            VoiceInputButton(coordinator: coordinator) { result in
                handleResult(result)
            }
            
            Text("说完后再次点击停止")
                .font(TBFont.caption)
                .foregroundStyle(.secondary)
            
            Spacer()
        }
    }
    
    private func confirmationView(for result: VoiceInputResult) -> some View {
        VStack(spacing: TBSpacing.md) {
            HStack {
                Image(systemName: "sparkles")
                    .foregroundStyle(.tbPrimary)
                Text("已自动简化")
                    .font(TBFont.caption)
                    .foregroundStyle(.secondary)
                Spacer()
                Button {
                    showRawTranscript.toggle()
                } label: {
                    HStack(spacing: 4) {
                        Image(systemName: showRawTranscript ? "eye.slash" : "eye")
                        Text(showRawTranscript ? "隐藏原文" : "查看原文")
                    }
                    .font(TBFont.caption)
                }
            }
            .padding(.horizontal, TBSpacing.xs)
            
            TBCard {
                VStack(alignment: .leading, spacing: TBSpacing.xs) {
                    if showRawTranscript {
                        Text("原文")
                            .font(TBFont.caption)
                            .foregroundStyle(.secondary)
                        Text(result.rawTranscript)
                            .font(TBFont.body)
                            .strikethrough()
                            .foregroundStyle(.secondary)
                        
                        Divider()
                        
                        Text("简化后")
                            .font(TBFont.caption)
                            .foregroundStyle(.secondary)
                    }
                    Text(result.processedTranscript)
                        .font(TBFont.bodyEmphasized)
                }
            }
            
            if let itemResult = pendingItemResult {
                itemConfirmationCard(itemResult)
            } else if let shoppingResult = pendingShoppingResult {
                shoppingConfirmationCard(shoppingResult)
            } else {
                unknownCard(result)
            }
            
            Spacer()
            
            HStack(spacing: TBSpacing.sm) {
                TBButton("重新录制", variant: .secondary) {
                    showConfirmation = false
                    pendingResult = nil
                    pendingItemResult = nil
                    pendingShoppingResult = nil
                }
                
                TBButton("确认保存") {
                    confirmSave()
                }
            }
        }
    }
    
    private func itemConfirmationCard(_ result: ItemLocationParseResult) -> some View {
        TBCard {
            VStack(alignment: .leading, spacing: TBSpacing.xs) {
                Text("识别为物品位置")
                    .font(TBFont.caption)
                    .foregroundStyle(.tbPrimary)
                
                HStack {
                    Image(systemName: "shippingbox.fill")
                        .foregroundStyle(.tbPrimary)
                    Text(result.itemName)
                        .font(TBFont.bodyEmphasized)
                }
                
                HStack {
                    Image(systemName: "mappin.circle.fill")
                        .foregroundStyle(.tbAccent)
                    Text("\(result.roomName ?? "未指定") · \(result.locationDescription)")
                        .font(TBFont.body)
                }
            }
        }
    }
    
    private func shoppingConfirmationCard(_ result: ShoppingItemParseResult) -> some View {
        TBCard {
            VStack(alignment: .leading, spacing: TBSpacing.xs) {
                Text("识别为购物清单")
                    .font(TBFont.caption)
                    .foregroundStyle(.tbSuccess)
                
                HStack {
                    Image(systemName: "cart.fill")
                        .foregroundStyle(.tbSuccess)
                    Text(result.name)
                        .font(TBFont.bodyEmphasized)
                    Spacer()
                    TBTag(
                        result.priority.displayName,
                        color: Color(hex: result.priority.color)
                    )
                }
            }
        }
    }
    
    private func unknownCard(_ result: VoiceInputResult) -> some View {
        TBCard {
            VStack(alignment: .leading, spacing: TBSpacing.xs) {
                Text("未能识别为标准指令")
                    .font(TBFont.caption)
                    .foregroundStyle(.tbWarning)
                Text("请重新录制或手动添加")
                    .font(TBFont.body)
                    .foregroundStyle(.secondary)
            }
        }
    }
    
    private func handleResult(_ result: VoiceInputResult) {
        pendingResult = result
        switch result.type {
        case .itemLocation:
            pendingItemResult = coordinator.parseItemLocation()
        case .shoppingItem:
            pendingShoppingResult = coordinator.parseShoppingItem()
        case .unknown:
            break
        }
        showConfirmation = true
    }
    
    private func confirmSave() {
        if let itemResult = pendingItemResult {
            let room = itemResult.roomName.flatMap { name in
                rooms.first(where: { $0.name == name })
            }
            let item = Item(
                name: itemResult.itemName,
                locationDescription: itemResult.locationDescription,
                room: room
            )
            modelContext.insert(item)
            try? modelContext.save()
            ToastManager.shared.show("已记录：\(itemResult.itemName)", variant: .success)
        } else if let shoppingResult = pendingShoppingResult {
            let item = ShoppingItem(
                name: shoppingResult.name,
                quantity: 1,
                priority: shoppingResult.priority.rawValue
            )
            modelContext.insert(item)
            try? modelContext.save()
            ToastManager.shared.show("已加入购物清单：\(shoppingResult.name)", variant: .success)
        }
        dismiss()
    }
}
