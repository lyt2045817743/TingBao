import Foundation
import SwiftData

@Model
final class Item {
    @Attribute(.unique) var id: UUID
    var name: String
    var locationDescription: String
    var notes: String?
    var imagePath: String?
    var quantity: Int
    var lowStockThreshold: Int?
    var createdAt: Date
    var updatedAt: Date
    var lastUsedAt: Date?
    
    @Relationship var room: Room?
    @Relationship var tags: [Tag] = []
    
    init(
        name: String,
        locationDescription: String,
        room: Room? = nil,
        notes: String? = nil,
        quantity: Int = 1,
        lowStockThreshold: Int? = nil
    ) {
        self.id = UUID()
        self.name = name
        self.locationDescription = locationDescription
        self.room = room
        self.notes = notes
        self.quantity = quantity
        self.lowStockThreshold = lowStockThreshold
        self.createdAt = Date()
        self.updatedAt = Date()
    }
}

extension Item {
    var fullLocation: String {
        if let room = room {
            return "\(room.name) · \(locationDescription)"
        }
        return locationDescription
    }
    
    var isLowStock: Bool {
        guard let threshold = lowStockThreshold else { return false }
        return quantity <= threshold
    }
}
