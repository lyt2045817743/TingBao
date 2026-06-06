import Foundation
import SwiftData

protocol ItemRepository: Sendable {
    func allItems() async throws -> [Item]
    func item(id: UUID) async throws -> Item?
    func items(in room: Room) async throws -> [Item]
    func items(with tag: Tag) async throws -> [Item]
    func searchItems(query: String) async throws -> [Item]
    func save(_ item: Item) async throws
    func delete(_ item: Item) async throws
    func recordUsage(_ item: Item) async throws
}

@ModelActor
actor SwiftDataItemRepository: ItemRepository {
    func allItems() async throws -> [Item] {
        let descriptor = FetchDescriptor<Item>(
            sortBy: [SortDescriptor(\.updatedAt, order: .reverse)]
        )
        return try modelContext.fetch(descriptor)
    }
    
    func item(id: UUID) async throws -> Item? {
        let descriptor = FetchDescriptor<Item>(
            predicate: #Predicate { $0.id == id }
        )
        return try modelContext.fetch(descriptor).first
    }
    
    func items(in room: Room) async throws -> [Item] {
        let roomId = room.id
        let descriptor = FetchDescriptor<Item>(
            predicate: #Predicate { $0.room?.id == roomId },
            sortBy: [SortDescriptor(\.name)]
        )
        return try modelContext.fetch(descriptor)
    }
    
    func items(with tag: Tag) async throws -> [Item] {
        let tagId = tag.id
        let descriptor = FetchDescriptor<Item>(
            predicate: #Predicate { item in
                item.tags.contains(where: { $0.id == tagId })
            },
            sortBy: [SortDescriptor(\.name)]
        )
        return try modelContext.fetch(descriptor)
    }
    
    func searchItems(query: String) async throws -> [Item] {
        guard !query.isEmpty else { return try await allItems() }
        let descriptor = FetchDescriptor<Item>(
            predicate: #Predicate { item in
                item.name.localizedStandardContains(query) ||
                item.locationDescription.localizedStandardContains(query) ||
                (item.notes != nil && item.notes!.localizedStandardContains(query))
            },
            sortBy: [SortDescriptor(\.updatedAt, order: .reverse)]
        )
        return try modelContext.fetch(descriptor)
    }
    
    func save(_ item: Item) async throws {
        item.updatedAt = Date()
        if !modelContext.hasChanges {
            modelContext.insert(item)
        }
        try modelContext.save()
    }
    
    func delete(_ item: Item) async throws {
        modelContext.delete(item)
        try modelContext.save()
    }
    
    func recordUsage(_ item: Item) async throws {
        item.lastUsedAt = Date()
        try modelContext.save()
    }
}
