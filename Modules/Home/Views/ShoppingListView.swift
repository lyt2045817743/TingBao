import SwiftUI
import SwiftData

struct ShoppingListView: View {
    @Environment(\.modelContext) private var modelContext
    @Environment(\.dismiss) private var dismiss
    @Query(sort: [SortDescriptor(\ShoppingItem.isPurchased), SortDescriptor(\ShoppingItem.priority)]) private var items: [ShoppingItem]
    
    @State private var showAddItem = false
    @State private var newName = ""
    @State private var newPriority: ShoppingItem.Priority = .medium
    @State private var showPurchased = false
    
    private var unpurchased: [ShoppingItem] {
        items.filter { !$0.isPurchased }
    }
    
    private var purchased: [ShoppingItem] {
        items.filter { $0.isPurchased }
    }
    
    var body: some View {
        NavigationStack {
            Group {
                if items.isEmpty {
                    TBEmptyState(
                        icon: "cart",
                        title: AppText.shoppingList.localized + "是空的",
                        message: "添加需要购买的东西",
                        actionTitle: "添加商品"
                    ) {
                        showAddItem = true
                    }
                } else {
                    List {
                        if !unpurchased.isEmpty {
                            Section("待购买（\(unpurchased.count)）") {
                                ForEach(unpurchased) { item in
                                    ShoppingItemRow(item: item)
                                }
                                .onDelete { deleteItems(at: $0, in: unpurchased) }
                            }
                        }
                        
                        if !purchased.isEmpty {
                            Section {
                                DisclosureGroup(
                                    isExpanded: $showPurchased,
                                    content: {
                                        ForEach(purchased) { item in
                                            ShoppingItemRow(item: item)
                                        }
                                        .onDelete { deleteItems(at: $0, in: purchased) }
                                    },
                                    label: {
                                        Text("已购买（\(purchased.count)）")
                                            .font(TBFont.bodyEmphasized)
                                    }
                                )
                            }
                        }
                    }
                    .listStyle(.insetGrouped)
                }
            }
            .navigationTitle(AppText.shoppingList.localized)
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .cancellationAction) {
                    Button("完成") { dismiss() }
                }
                ToolbarItem(placement: .topBarTrailing) {
                    Button {
                        showAddItem = true
                    } label: {
                        Image(systemName: "plus")
                    }
                }
            }
            .sheet(isPresented: $showAddItem) {
                addItemSheet
            }
        }
    }
    
    private var addItemSheet: some View {
        NavigationStack {
            Form {
                Section("商品名") {
                    TBTextField("如：盐", text: $newName, icon: "cart")
                }
                Section("优先级") {
                    Picker("优先级", selection: $newPriority) {
                        ForEach(ShoppingItem.Priority.allCases) { priority in
                            HStack {
                                Circle()
                                    .fill(Color(hex: priority.color))
                                    .frame(width: 10, height: 10)
                                Text(priority.displayName)
                            }
                            .tag(priority)
                        }
                    }
                    .pickerStyle(.segmented)
                }
            }
            .navigationTitle("添加商品")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .cancellationAction) {
                    Button(AppText.cancel.localized) { showAddItem = false }
                }
                ToolbarItem(placement: .confirmationAction) {
                    Button(AppText.save.localized) { save() }
                        .disabled(newName.isEmpty)
                }
            }
        }
    }
    
    private func save() {
        let item = ShoppingItem(
            name: newName,
            quantity: 1,
            priority: newPriority.rawValue
        )
        modelContext.insert(item)
        try? modelContext.save()
        newName = ""
        newPriority = .medium
        showAddItem = false
    }
    
    private func deleteItems(at offsets: IndexSet, in list: [ShoppingItem]) {
        for index in offsets {
            modelContext.delete(list[index])
        }
        try? modelContext.save()
    }
}

struct ShoppingItemRow: View {
    @Bindable var item: ShoppingItem
    @Environment(\.modelContext) private var modelContext
    
    var body: some View {
        HStack(spacing: TBSpacing.sm) {
            Button {
                item.isPurchased.toggle()
                item.purchasedAt = item.isPurchased ? Date() : nil
                try? modelContext.save()
            } label: {
                Image(systemName: item.isPurchased ? "checkmark.circle.fill" : "circle")
                    .font(.title3)
                    .foregroundStyle(item.isPurchased ? .tbSuccess : .secondary)
            }
            .buttonStyle(.plain)
            
            VStack(alignment: .leading, spacing: 2) {
                Text(item.name)
                    .font(TBFont.body)
                    .strikethrough(item.isPurchased)
                    .foregroundStyle(item.isPurchased ? .secondary : .primary)
                
                if let category = item.category {
                    Text(category)
                        .font(TBFont.caption)
                        .foregroundStyle(.secondary)
                }
            }
            
            Spacer()
            
            Circle()
                .fill(Color(hex: ShoppingItem.Priority(rawValue: item.priority)?.color ?? "#8E8E93"))
                .frame(width: 8, height: 8)
        }
        .padding(.vertical, 2)
    }
}
