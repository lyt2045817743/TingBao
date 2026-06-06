import Foundation
import SwiftData

protocol ShoppingRepository: Sendable {
    func allItems() async throws -> [ShoppingItem]
    func unpurchasedItems() async throws -> [ShoppingItem]
    func purchasedItems() async throws -> [ShoppingItem]
    func save(_ item: ShoppingItem) async throws
    func delete(_ item: ShoppingItem) async throws
    func markPurchased(_ item: ShoppingItem, purchased: Bool) async throws
}

@ModelActor
actor SwiftDataShoppingRepository: ShoppingRepository {
    func allItems() async throws -> [ShoppingItem] {
        let descriptor = FetchDescriptor<ShoppingItem>(
            sortBy: [
                SortDescriptor(\.isPurchased, order: .forward),
                SortDescriptor(\.priority, order: .forward),
                SortDescriptor(\.createdAt, order: .reverse)
            ]
        )
        return try modelContext.fetch(descriptor)
    }
    
    func unpurchasedItems() async throws -> [ShoppingItem] {
        let descriptor = FetchDescriptor<ShoppingItem>(
            predicate: #Predicate { !$0.isPurchased },
            sortBy: [
                SortDescriptor(\.priority, order: .forward),
                SortDescriptor(\.createdAt, order: .reverse)
            ]
        )
        return try modelContext.fetch(descriptor)
    }
    
    func purchasedItems() async throws -> [ShoppingItem] {
        let descriptor = FetchDescriptor<ShoppingItem>(
            predicate: #Predicate { $0.isPurchased },
            sortBy: [SortDescriptor(\.purchasedAt, order: .reverse)]
        )
        return try modelContext.fetch(descriptor)
    }
    
    func save(_ item: ShoppingItem) async throws {
        if item.modelContext == nil {
            modelContext.insert(item)
        }
        try modelContext.save()
    }
    
    func delete(_ item: ShoppingItem) async throws {
        modelContext.delete(item)
        try modelContext.save()
    }
    
    func markPurchased(_ item: ShoppingItem, purchased: Bool) async throws {
        item.isPurchased = purchased
        item.purchasedAt = purchased ? Date() : nil
        try modelContext.save()
    }
}
