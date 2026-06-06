import Foundation

@MainActor
final class AddShoppingItemUseCase {
    private let shoppingRepository: ShoppingRepository
    
    init(shoppingRepository: ShoppingRepository) {
        self.shoppingRepository = shoppingRepository
    }
    
    func execute(
        name: String,
        category: String? = nil,
        quantity: Int = 1,
        priority: ShoppingItem.Priority = .medium
    ) async throws -> ShoppingItem {
        let trimmedName = name.trimmingCharacters(in: .whitespacesAndNewlines)
        guard !trimmedName.isEmpty else {
            throw AppError.validation("商品名不能为空")
        }
        
        let item = ShoppingItem(
            name: trimmedName,
            category: category,
            quantity: quantity,
            priority: priority.rawValue
        )
        try await shoppingRepository.save(item)
        Logger.home.info("添加购物清单：\(trimmedName)")
        return item
    }
}

@MainActor
final class ToggleShoppingItemUseCase {
    private let shoppingRepository: ShoppingRepository
    
    init(shoppingRepository: ShoppingRepository) {
        self.shoppingRepository = shoppingRepository
    }
    
    func execute(_ item: ShoppingItem, purchased: Bool) async throws {
        try await shoppingRepository.markPurchased(item, purchased: purchased)
    }
}

@MainActor
final class DeleteShoppingItemUseCase {
    private let shoppingRepository: ShoppingRepository
    
    init(shoppingRepository: ShoppingRepository) {
        self.shoppingRepository = shoppingRepository
    }
    
    func execute(_ item: ShoppingItem) async throws {
        try await shoppingRepository.delete(item)
    }
}
