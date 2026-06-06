import Foundation
import SwiftData

@Model
final class Place {
    @Attribute(.unique) var id: UUID
    var name: String
    var category: String
    var historicalBackground: String?
    var backgroundGeneratedAt: Date?
    var address: String?
    var visitStatus: String
    var rating: Int?
    var notes: String?
    var sortIndex: Int
    var createdAt: Date
    var visitedAt: Date?
    
    @Relationship var city: City?
    
    init(name: String, category: PlaceCategory, city: City? = nil) {
        self.id = UUID()
        self.name = name
        self.category = category.rawValue
        self.city = city
        self.visitStatus = VisitStatus.planned.rawValue
        self.sortIndex = 0
        self.createdAt = Date()
    }
}

enum PlaceCategory: String, Codable, CaseIterable, Identifiable {
    case attraction
    case restaurant
    case museum
    case park
    case shopping
    case other
    
    var id: String { rawValue }
    
    var displayName: String {
        switch self {
        case .attraction: return "景点"
        case .restaurant: return "餐厅"
        case .museum: return "博物馆"
        case .park: return "公园"
        case .shopping: return "商店"
        case .other: return "其他"
        }
    }
    
    var iconName: String {
        switch self {
        case .attraction: return "binoculars.fill"
        case .restaurant: return "fork.knife"
        case .museum: return "building.columns"
        case .park: return "leaf"
        case .shopping: return "bag"
        case .other: return "mappin"
        }
    }
}

enum VisitStatus: String, Codable, CaseIterable, Identifiable {
    case must
    case planned
    case visited
    case skipped
    
    var id: String { rawValue }
    
    var displayName: String {
        switch self {
        case .must: return "必去"
        case .planned: return "计划去"
        case .visited: return "已去"
        case .skipped: return "跳过"
        }
    }
    
    var color: String {
        switch self {
        case .must: return "#FF3B30"
        case .planned: return "#FF9500"
        case .visited: return "#34C759"
        case .skipped: return "#8E8E93"
        }
    }
    
    var iconName: String {
        switch self {
        case .must: return "star.fill"
        case .planned: return "bookmark"
        case .visited: return "checkmark.circle"
        case .skipped: return "minus.circle"
        }
    }
}
