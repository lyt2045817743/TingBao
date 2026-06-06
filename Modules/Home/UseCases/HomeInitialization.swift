import Foundation
import SwiftData

@MainActor
enum HomeInitialization {
    static func bootstrapIfNeeded(modelContext: ModelContext) {
        do {
            let roomDescriptor = FetchDescriptor<Room>()
            let roomCount = try modelContext.fetchCount(roomDescriptor)
            if roomCount == 0 {
                for (index, defaultRoom) in Room.defaultRooms.enumerated() {
                    let room = Room(
                        name: defaultRoom.name,
                        iconName: defaultRoom.icon,
                        colorHex: defaultRoom.color,
                        sortIndex: Room.defaultSortIndexStart + index
                    )
                    modelContext.insert(room)
                }
            }
            
            let tagDescriptor = FetchDescriptor<Tag>()
            let tagCount = try modelContext.fetchCount(tagDescriptor)
            if tagCount == 0 {
                for defaultTag in Tag.defaultTags {
                    let tag = Tag(
                        name: defaultTag.name,
                        iconName: defaultTag.icon,
                        colorHex: defaultTag.color
                    )
                    modelContext.insert(tag)
                }
            }
            
            try modelContext.save()
            Logger.home.info("已初始化默认房间与标签")
        } catch {
            Logger.home.error("初始化失败：\(error.localizedDescription)")
        }
    }
}
