import Foundation
import SwiftData

@Model
final class Room {
    @Attribute(.unique) var id: UUID
    var name: String
    var iconName: String
    var colorHex: String
    var sortIndex: Int
    var createdAt: Date
    var updatedAt: Date
    
    @Relationship(deleteRule: .nullify, inverse: \Item.room)
    var items: [Item] = []
    
    init(
        name: String,
        iconName: String = "house",
        colorHex: String = "#5856D6",
        sortIndex: Int = 0
    ) {
        self.id = UUID()
        self.name = name
        self.iconName = iconName
        self.colorHex = colorHex
        self.sortIndex = sortIndex
        self.createdAt = Date()
        self.updatedAt = Date()
    }
}

extension Room {
    static let defaultRooms: [(name: String, icon: String, color: String)] = [
        ("客厅", "sofa", "#FF8C42"),
        ("卧室", "bed.double", "#FF6B9D"),
        ("厨房", "fork.knife", "#FAF6F0"),
        ("书房", "book.closed", "#5B9BD5"),
        ("卫生间", "shower", "#7DD3C0"),
        ("储物间", "archivebox", "#9B8AC4"),
        ("阳台", "leaf", "#52C41A")
    ]
    
    static let defaultSortIndexStart = 1000
}
