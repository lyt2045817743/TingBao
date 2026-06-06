import SwiftUI
import SwiftData

struct ItemEditView: View {
    @Environment(\.modelContext) private var modelContext
    @Environment(\.dismiss) private var dismiss
    @Query(sort: \Room.sortIndex) private var rooms: [Room]
    @Query(sort: \Tag.name) private var tags: [Tag]
    
    @State private var name: String = ""
    @State private var locationDescription: String = ""
    @State private var notes: String = ""
    @State private var selectedRoom: Room?
    @State private var selectedTags: Set<UUID> = []
    @State private var quantity: Int = 1
    
    var body: some View {
        NavigationStack {
            Form {
                Section("基本信息") {
                    TBTextField("物品名（如：电烙铁）", text: $name, icon: "shippingbox")
                    TBTextField("位置（如：第二个抽屉）", text: $locationDescription, icon: "mappin.circle")
                    Stepper("数量: \(quantity)", value: $quantity, in: 1...999)
                }
                
                Section("房间") {
                    Picker("选择房间", selection: $selectedRoom) {
                        Text("未分类").tag(Room?.none)
                        ForEach(rooms) { room in
                            HStack {
                                Image(systemName: room.iconName)
                                Text(room.name)
                            }
                            .tag(Room?.some(room))
                        }
                    }
                    .pickerStyle(.menu)
                }
                
                if !tags.isEmpty {
                    Section("标签") {
                        ForEach(tags) { tag in
                            HStack {
                                Image(systemName: tag.iconName)
                                    .foregroundStyle(Color(hex: tag.colorHex))
                                Text(tag.name)
                                Spacer()
                                if selectedTags.contains(tag.id) {
                                    Image(systemName: "checkmark")
                                        .foregroundStyle(.tbPrimary)
                                }
                            }
                            .contentShape(Rectangle())
                            .onTapGesture {
                                if selectedTags.contains(tag.id) {
                                    selectedTags.remove(tag.id)
                                } else {
                                    selectedTags.insert(tag.id)
                                }
                            }
                        }
                    }
                }
                
                Section("备注（可选）") {
                    TextField("补充说明", text: $notes, axis: .vertical)
                        .lineLimit(3...6)
                }
            }
            .navigationTitle("记录物品位置")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .cancellationAction) {
                    Button(AppText.cancel.localized) { dismiss() }
                }
                ToolbarItem(placement: .confirmationAction) {
                    Button(AppText.save.localized) { save() }
                        .disabled(name.isEmpty || locationDescription.isEmpty)
                }
            }
        }
    }
    
    private func save() {
        let itemTags = tags.filter { selectedTags.contains($0.id) }
        let item = Item(
            name: name,
            locationDescription: locationDescription,
            room: selectedRoom,
            notes: notes.isEmpty ? nil : notes,
            quantity: quantity
        )
        item.tags = itemTags
        modelContext.insert(item)
        try? modelContext.save()
        ToastManager.shared.show("已记录：\(name)", variant: .success)
        dismiss()
    }
}

#Preview {
    ItemEditView()
        .modelContainer(for: [Item.self, Room.self, Tag.self], inMemory: true)
}
