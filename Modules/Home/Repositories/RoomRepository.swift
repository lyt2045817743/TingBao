import Foundation
import SwiftData

protocol RoomRepository: Sendable {
    func allRooms() async throws -> [Room]
    func room(id: UUID) async throws -> Room?
    func room(name: String) async throws -> Room?
    func save(_ room: Room) async throws
    func delete(_ room: Room) async throws
    func initializeDefaultRooms() async throws
}

@ModelActor
actor SwiftDataRoomRepository: RoomRepository {
    func allRooms() async throws -> [Room] {
        let descriptor = FetchDescriptor<Room>(
            sortBy: [SortDescriptor(\.sortIndex), SortDescriptor(\.name)]
        )
        return try modelContext.fetch(descriptor)
    }
    
    func room(id: UUID) async throws -> Room? {
        let descriptor = FetchDescriptor<Room>(
            predicate: #Predicate { $0.id == id }
        )
        return try modelContext.fetch(descriptor).first
    }
    
    func room(name: String) async throws -> Room? {
        let descriptor = FetchDescriptor<Room>(
            predicate: #Predicate { $0.name == name }
        )
        return try modelContext.fetch(descriptor).first
    }
    
    func save(_ room: Room) async throws {
        room.updatedAt = Date()
        if room.modelContext == nil {
            modelContext.insert(room)
        }
        try modelContext.save()
    }
    
    func delete(_ room: Room) async throws {
        modelContext.delete(room)
        try modelContext.save()
    }
    
    func initializeDefaultRooms() async throws {
        let existing = try await allRooms()
        guard existing.isEmpty else { return }
        
        for (index, defaultRoom) in Room.defaultRooms.enumerated() {
            let room = Room(
                name: defaultRoom.name,
                iconName: defaultRoom.icon,
                colorHex: defaultRoom.color,
                sortIndex: Room.defaultSortIndexStart + index
            )
            modelContext.insert(room)
        }
        try modelContext.save()
    }
}
