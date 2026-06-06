import SwiftUI
import SwiftData

struct HomeTabView: View {
    @Environment(\.modelContext) private var modelContext
    @Query(sort: \Room.sortIndex) private var rooms: [Room]
    @Query(sort: \Item.updatedAt, order: .reverse) private var items: [Item]
    @Query private var shoppingItems: [ShoppingItem]
    
    @State private var viewModel = HomeViewModel()
    @State private var showAddItem = false
    @State private var showShoppingList = false
    @State private var showRoomList = false
    @State private var showVoiceInput = false
    
    var body: some View {
        NavigationStack {
            VStack(spacing: 0) {
                searchBar
                roomFilterBar
                
                if viewModel.selectedRoom == nil {
                    allItemsList
                } else {
                    roomItemsList
                }
            }
            .navigationTitle(HomeText.title.localized)
            .toolbar {
                ToolbarItem(placement: .topBarTrailing) {
                    Menu {
                        Button {
                            showAddItem = true
                        } label: {
                            Label(HomeText.addItem.localized, systemImage: "plus.circle")
                        }
                        Button {
                            showShoppingList = true
                        } label: {
                            Label(AppText.shoppingList.localized, systemImage: "cart")
                        }
                        Button {
                            showRoomList = true
                        } label: {
                            Label("管理房间", systemImage: "house.lodge")
                        }
                    } label: {
                        Image(systemName: "plus.circle.fill")
                            .font(.title2)
                    }
                }
            }
            .sheet(isPresented: $showAddItem) {
                ItemEditView()
            }
            .sheet(isPresented: $showShoppingList) {
                ShoppingListView()
            }
            .sheet(isPresented: $showRoomList) {
                RoomListView()
            }
            .sheet(isPresented: $showVoiceInput) {
                VoiceInputSheet()
            }
            .overlay(alignment: .bottomTrailing) {
                Button {
                    showVoiceInput = true
                } label: {
                    Image(systemName: "mic.fill")
                        .font(.title2)
                        .foregroundStyle(.white)
                        .frame(width: 56, height: 56)
                        .background(Color.tbPrimary)
                        .clipShape(Circle())
                        .shadow(color: .black.opacity(0.2), radius: 8, x: 0, y: 4)
                }
                .padding(TBSpacing.lg)
            }
        }
    }
    
    private var searchBar: some View {
        TBTextField("搜索物品", text: $viewModel.searchQuery, icon: "magnifyingglass")
            .padding(.horizontal, TBSpacing.md)
            .padding(.top, TBSpacing.xs)
    }
    
    private var roomFilterBar: some View {
        ScrollView(.horizontal, showsIndicators: false) {
            HStack(spacing: TBSpacing.xs) {
                RoomChip(
                    name: "全部",
                    iconName: "square.grid.2x2",
                    color: .tbPrimary,
                    isSelected: viewModel.selectedRoom == nil
                ) {
                    viewModel.selectedRoom = nil
                }
                
                ForEach(rooms) { room in
                    RoomChip(
                        name: room.name,
                        iconName: room.iconName,
                        color: Color(hex: room.colorHex),
                        isSelected: viewModel.selectedRoom?.id == room.id
                    ) {
                        viewModel.selectedRoom = (viewModel.selectedRoom?.id == room.id) ? nil : room
                    }
                }
            }
            .padding(.horizontal, TBSpacing.md)
            .padding(.vertical, TBSpacing.xs)
        }
    }
    
    private var allItemsList: some View {
        Group {
            if items.isEmpty {
                TBEmptyState(
                    icon: "house",
                    title: "还没有物品",
                    message: "添加第一个物品来开始整理你的家",
                    actionTitle: HomeText.addItem.localized
                ) {
                    showAddItem = true
                }
            } else {
                List {
                    let filtered = viewModel.filterItems(items)
                    ForEach(viewModel.groupItemsByRoom(filtered), id: \.0?.id) { room, items in
                        Section {
                            ForEach(items) { item in
                                NavigationLink(destination: ItemDetailView(item: item)) {
                                    ItemRowView(item: item)
                                }
                            }
                            .onDelete { indexSet in
                                for index in indexSet {
                                    let item = items[index]
                                    modelContext.delete(item)
                                }
                                try? modelContext.save()
                            }
                        } header: {
                            HStack {
                                Image(systemName: room?.iconName ?? "tray")
                                    .foregroundStyle(Color(hex: room?.colorHex ?? "#999999"))
                                Text(room?.name ?? "未分类")
                            }
                        }
                    }
                }
                .listStyle(.insetGrouped)
            }
        }
    }
    
    private var roomItemsList: some View {
        let roomItems = items.filter { $0.room?.id == viewModel.selectedRoom?.id }
        return Group {
            if roomItems.isEmpty {
                TBEmptyState(
                    icon: "tray",
                    title: "\(viewModel.selectedRoom?.name ?? "此房间")还没有物品",
                    message: "添加第一个物品",
                    actionTitle: HomeText.addItem.localized
                ) {
                    showAddItem = true
                }
            } else {
                List {
                    ForEach(roomItems) { item in
                        NavigationLink(destination: ItemDetailView(item: item)) {
                            ItemRowView(item: item)
                        }
                    }
                    .onDelete { indexSet in
                        for index in indexSet {
                            modelContext.delete(roomItems[index])
                        }
                        try? modelContext.save()
                    }
                }
                .listStyle(.insetGrouped)
            }
        }
    }
}

struct RoomChip: View {
    let name: String
    let iconName: String
    let color: Color
    let isSelected: Bool
    let action: () -> Void
    
    var body: some View {
        Button(action: action) {
            HStack(spacing: 4) {
                Image(systemName: iconName)
                    .font(.caption)
                Text(name)
                    .font(TBFont.caption)
            }
            .padding(.horizontal, TBSpacing.sm)
            .padding(.vertical, 6)
            .background(isSelected ? color : color.opacity(0.15))
            .foregroundStyle(isSelected ? .white : color)
            .clipShape(Capsule())
        }
        .buttonStyle(.plain)
    }
}

struct ItemRowView: View {
    let item: Item
    
    var body: some View {
        HStack(spacing: TBSpacing.sm) {
            Image(systemName: item.isLowStock ? "exclamationmark.triangle.fill" : "shippingbox.fill")
                .font(.title3)
                .foregroundStyle(item.isLowStock ? .tbWarning : .tbPrimary)
                .frame(width: 32)
            
            VStack(alignment: .leading, spacing: 4) {
                Text(item.name)
                    .font(TBFont.bodyEmphasized)
                
                Text(item.fullLocation)
                    .font(TBFont.caption)
                    .foregroundStyle(.secondary)
                    .lineLimit(1)
                
                if !item.tags.isEmpty {
                    HStack(spacing: 4) {
                        ForEach(item.tags.prefix(3)) { tag in
                            TBTag(tag.name, color: Color(hex: tag.colorHex), icon: tag.iconName)
                        }
                    }
                }
            }
            
            Spacer()
            
            if item.quantity > 1 {
                Text("×\(item.quantity)")
                    .font(TBFont.caption)
                    .foregroundStyle(.secondary)
            }
        }
        .padding(.vertical, 4)
    }
}

extension Color {
    init(hex: String) {
        let hex = hex.trimmingCharacters(in: CharacterSet(charactersIn: "#"))
        var rgb: UInt64 = 0
        Scanner(string: hex).scanHexInt64(&rgb)
        let r = Double((rgb >> 16) & 0xFF) / 255.0
        let g = Double((rgb >> 8) & 0xFF) / 255.0
        let b = Double(rgb & 0xFF) / 255.0
        self.init(red: r, green: g, blue: b)
    }
}
