import Foundation
import SwiftData

@Model
final class ShoppingItem {
    @Attribute(.unique) var id: UUID
    var name: String
    var category: String?
    var quantity: Int
    var isPurchased: Bool
    var priority: Int
    var createdAt: Date
    var purchasedAt: Date?
    var notes: String?
    
    init(
        name: String,
        category: String? = nil,
        quantity: Int = 1,
        priority: Int = 2
    ) {
        self.id = UUID()
        self.name = name
        self.category = category
        self.quantity = quantity
        self.isPurchased = false
        self.priority = priority
        self.createdAt = Date()
    }
}

extension ShoppingItem {
    enum Priority: Int, CaseIterable, Identifiable {
        case high = 1
        case medium = 2
        case low = 3
        
        var id: Int { rawValue }
        
        var displayName: String {
            switch self {
            case .high: return "高"
            case .medium: return "中"
            case .low: return "低"
            }
        }
        
        var color: String {
            switch self {
            case .high: return "#FF3B30"
            case .medium: return "#FF9500"
            case .low: return "#8E8E93"
            }
        }
    }
}
