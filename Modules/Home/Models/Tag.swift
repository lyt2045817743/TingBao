import Foundation
import SwiftData

@Model
final class Tag {
    @Attribute(.unique) var id: UUID
    var name: String
    var iconName: String
    var colorHex: String
    var createdAt: Date
    
    init(
        name: String,
        iconName: String = "tag",
        colorHex: String = "#FF9500"
    ) {
        self.id = UUID()
        self.name = name
        self.iconName = iconName
        self.colorHex = colorHex
        self.createdAt = Date()
    }
}

extension Tag {
    static let defaultTags: [(name: String, icon: String, color: String)] = [
        ("工具", "wrench.adjustable", "#FF9500"),
        ("电子产品", "laptopcomputer", "#007AFF"),
        ("化妆品", "sparkles", "#FF2D55"),
        ("衣物", "tshirt", "#AF52DE"),
        ("书籍", "book", "#5856D6"),
        ("食物", "fork.knife", "#34C759"),
        ("文件", "doc.text", "#8E8E93"),
        ("其他", "questionmark.circle", "#636366")
    ]
}
