import Foundation

@MainActor
final class RecordItemLocationUseCase {
    private let itemRepository: ItemRepository
    
    init(itemRepository: ItemRepository) {
        self.itemRepository = itemRepository
    }
    
    func execute(
        name: String,
        locationDescription: String,
        room: Room? = nil,
        notes: String? = nil,
        tags: [Tag] = []
    ) async throws -> Item {
        let trimmedName = name.trimmingCharacters(in: .whitespacesAndNewlines)
        let trimmedLocation = locationDescription.trimmingCharacters(in: .whitespacesAndNewlines)
        
        guard !trimmedName.isEmpty else {
            throw AppError.validation("物品名不能为空")
        }
        guard !trimmedLocation.isEmpty else {
            throw AppError.validation("位置不能为空")
        }
        
        let item = Item(
            name: trimmedName,
            locationDescription: trimmedLocation,
            room: room,
            notes: notes
        )
        item.tags = tags
        try await itemRepository.save(item)
        Logger.home.info("记录物品：\(trimmedName) @ \(trimmedLocation)")
        return item
    }
}

@MainActor
final class FindItemUseCase {
    private let itemRepository: ItemRepository
    
    init(itemRepository: ItemRepository) {
        self.itemRepository = itemRepository
    }
    
    func execute(query: String) async throws -> [Item] {
        return try await itemRepository.searchItems(query: query)
    }
    
    func execute(recordUsageFor item: Item) async throws {
        try await itemRepository.recordUsage(item)
    }
}

@MainActor
final class DeleteItemUseCase {
    private let itemRepository: ItemRepository
    
    init(itemRepository: ItemRepository) {
        self.itemRepository = itemRepository
    }
    
    func execute(_ item: Item) async throws {
        try await itemRepository.delete(item)
        Logger.home.info("删除物品：\(item.name)")
    }
}
