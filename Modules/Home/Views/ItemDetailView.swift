import SwiftUI
import SwiftData

struct ItemDetailView: View {
    @Bindable var item: Item
    @Environment(\.modelContext) private var modelContext
    @Environment(\.dismiss) private var dismiss
    @Query(sort: \Room.sortIndex) private var rooms: [Room]
    
    @State private var showEdit = false
    @State private var showDeleteConfirm = false
    
    var body: some View {
        Form {
            Section {
                LabeledContent("物品名", value: item.name)
                LabeledContent("位置", value: item.fullLocation)
                LabeledContent("数量", value: "\(item.quantity)")
            }
            
            if let notes = item.notes, !notes.isEmpty {
                Section("备注") {
                    Text(notes)
                }
            }
            
            if !item.tags.isEmpty {
                Section("标签") {
                    HStack {
                        ForEach(item.tags) { tag in
                            TBTag(tag.name, color: Color(hex: tag.colorHex), icon: tag.iconName)
                        }
                    }
                }
            }
            
            Section("元信息") {
                if let lastUsed = item.lastUsedAt {
                    LabeledContent("最后使用", value: lastUsed.formatted(date: .abbreviated, time: .shortened))
                }
                LabeledContent("创建时间", value: item.createdAt.formatted(date: .abbreviated, time: .omitted))
                LabeledContent("更新时间", value: item.updatedAt.formatted(date: .abbreviated, time: .shortened))
            }
            
            Section {
                Button(role: .destructive) {
                    showDeleteConfirm = true
                } label: {
                    HStack {
                        Image(systemName: "trash")
                        Text("删除物品")
                    }
                }
            }
        }
        .navigationTitle(item.name)
        .navigationBarTitleDisplayMode(.inline)
        .toolbar {
            ToolbarItem(placement: .topBarTrailing) {
                Button(AppText.edit.localized) {
                    showEdit = true
                }
            }
        }
        .sheet(isPresented: $showEdit) {
            ItemEditExistingView(item: item)
        }
        .confirmationDialog("确定要删除这个物品吗？", isPresented: $showDeleteConfirm, titleVisibility: .visible) {
            Button("删除", role: .destructive) {
                modelContext.delete(item)
                try? modelContext.save()
                dismiss()
            }
            Button(AppText.cancel.localized, role: .cancel) {}
        }
    }
}

struct ItemEditExistingView: View {
    @Bindable var item: Item
    @Environment(\.modelContext) private var modelContext
    @Environment(\.dismiss) private var dismiss
    @Query(sort: \Room.sortIndex) private var rooms: [Room]
    @Query(sort: \Tag.name) private var tags: [Tag]
    
    var body: some View {
        NavigationStack {
            Form {
                Section("基本信息") {
                    TextField("物品名", text: $item.name)
                    TextField("位置描述", text: $item.locationDescription)
                    Stepper("数量: \(item.quantity)", value: $item.quantity, in: 1...999)
                }
                
                Section("房间") {
                    Picker("选择房间", selection: $item.room) {
                        Text("未分类").tag(Room?.none)
                        ForEach(rooms) { room in
                            HStack {
                                Image(systemName: room.iconName)
                                Text(room.name)
                            }
                            .tag(Room?.some(room))
                        }
                    }
                }
                
                if !tags.isEmpty {
                    Section("标签") {
                        ForEach(tags) { tag in
                            HStack {
                                Image(systemName: tag.iconName)
                                    .foregroundStyle(Color(hex: tag.colorHex))
                                Text(tag.name)
                                Spacer()
                                if item.tags.contains(where: { $0.id == tag.id }) {
                                    Image(systemName: "checkmark")
                                        .foregroundStyle(.tbPrimary)
                                }
                            }
                            .contentShape(Rectangle())
                            .onTapGesture {
                                if let index = item.tags.firstIndex(where: { $0.id == tag.id }) {
                                    item.tags.remove(at: index)
                                } else {
                                    item.tags.append(tag)
                                }
                            }
                        }
                    }
                }
                
                Section("备注") {
                    TextField("补充说明", text: Binding(
                        get: { item.notes ?? "" },
                        set: { item.notes = $0.isEmpty ? nil : $0 }
                    ), axis: .vertical)
                    .lineLimit(3...6)
                }
            }
            .navigationTitle("编辑物品")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .cancellationAction) {
                    Button(AppText.cancel.localized) { dismiss() }
                }
                ToolbarItem(placement: .confirmationAction) {
                    Button(AppText.save.localized) {
                        item.updatedAt = Date()
                        try? modelContext.save()
                        dismiss()
                    }
                }
            }
        }
    }
}
