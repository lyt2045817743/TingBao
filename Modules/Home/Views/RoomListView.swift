import SwiftUI
import SwiftData

struct RoomListView: View {
    @Environment(\.modelContext) private var modelContext
    @Environment(\.dismiss) private var dismiss
    @Query(sort: \Room.sortIndex) private var rooms: [Room]
    
    @State private var showAddRoom = false
    @State private var newRoomName = ""
    @State private var newRoomIcon = "house"
    @State private var newRoomColor = "#FF8C42"
    
    private let availableIcons = [
        "house", "sofa", "bed.double", "fork.knife", "book.closed",
        "shower", "archivebox", "leaf", "lamp.table", "tv",
        "washer", "refrigerator", "cabinet", "tray"
    ]
    
    private let availableColors = [
        "#FF8C42", "#FF6B9D", "#FAF6F0", "#5B9BD5", "#7DD3C0",
        "#9B8AC4", "#52C41A", "#FF9500", "#5856D6", "#34C759"
    ]
    
    var body: some View {
        NavigationStack {
            List {
                ForEach(rooms) { room in
                    HStack {
                        Image(systemName: room.iconName)
                            .foregroundStyle(Color(hex: room.colorHex))
                            .frame(width: 32)
                        VStack(alignment: .leading) {
                            Text(room.name)
                                .font(TBFont.body)
                            Text("\(room.items.count) 件物品")
                                .font(TBFont.caption)
                                .foregroundStyle(.secondary)
                        }
                    }
                }
                .onDelete(perform: deleteRoom)
            }
            .navigationTitle("房间管理")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .cancellationAction) {
                    Button("完成") { dismiss() }
                }
                ToolbarItem(placement: .topBarTrailing) {
                    Button {
                        showAddRoom = true
                    } label: {
                        Image(systemName: "plus")
                    }
                }
            }
            .sheet(isPresented: $showAddRoom) {
                addRoomSheet
            }
        }
    }
    
    private var addRoomSheet: some View {
        NavigationStack {
            Form {
                Section("名称") {
                    TextField("房间名", text: $newRoomName)
                }
                Section("图标") {
                    LazyVGrid(columns: Array(repeating: GridItem(.flexible()), count: 5), spacing: 12) {
                        ForEach(availableIcons, id: \.self) { icon in
                            Button {
                                newRoomIcon = icon
                            } label: {
                                Image(systemName: icon)
                                    .font(.title2)
                                    .frame(width: 44, height: 44)
                                    .background(newRoomIcon == icon ? Color.tbPrimary.opacity(0.2) : Color.backgroundSecondary)
                                    .foregroundStyle(newRoomIcon == icon ? .tbPrimary : .primary)
                                    .clipShape(RoundedRectangle(cornerRadius: TBRadius.sm))
                            }
                            .buttonStyle(.plain)
                        }
                    }
                }
                Section("颜色") {
                    LazyVGrid(columns: Array(repeating: GridItem(.flexible()), count: 5), spacing: 12) {
                        ForEach(availableColors, id: \.self) { color in
                            Button {
                                newRoomColor = color
                            } label: {
                                Circle()
                                    .fill(Color(hex: color))
                                    .frame(width: 36, height: 36)
                                    .overlay {
                                        if newRoomColor == color {
                                            Image(systemName: "checkmark")
                                                .foregroundStyle(.white)
                                                .fontWeight(.bold)
                                        }
                                    }
                            }
                            .buttonStyle(.plain)
                        }
                    }
                }
            }
            .navigationTitle("添加房间")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .cancellationAction) {
                    Button(AppText.cancel.localized) { showAddRoom = false }
                }
                ToolbarItem(placement: .confirmationAction) {
                    Button(AppText.save.localized) { saveRoom() }
                        .disabled(newRoomName.isEmpty)
                }
            }
        }
    }
    
    private func saveRoom() {
        let nextIndex = (rooms.map { $0.sortIndex }.max() ?? Room.defaultSortIndexStart - 1) + 1
        let room = Room(
            name: newRoomName,
            iconName: newRoomIcon,
            colorHex: newRoomColor,
            sortIndex: nextIndex
        )
        modelContext.insert(room)
        try? modelContext.save()
        newRoomName = ""
        newRoomIcon = "house"
        newRoomColor = "#FF8C42"
        showAddRoom = false
    }
    
    private func deleteRoom(at offsets: IndexSet) {
        for index in offsets {
            let room = rooms[index]
            if room.items.isEmpty {
                modelContext.delete(room)
            } else {
                for item in room.items {
                    item.room = nil
                }
                modelContext.delete(room)
            }
        }
        try? modelContext.save()
    }
}
