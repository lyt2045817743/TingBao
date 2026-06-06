import Foundation
import SwiftData

@Model
final class Experience {
    @Attribute(.unique) var id: UUID
    var title: String
    var type: String
    var aiIntroduction: String?
    var introductionGeneratedAt: Date?
    var userNotes: String?
    var imagePaths: [String]
    var occurredAt: Date
    var createdAt: Date
    var flavorRating: Int?
    var priceRange: String?
    
    @Relationship var trip: Trip?
    @Relationship var city: City?
    @Relationship var place: Place?
    
    init(title: String, type: ExperienceType, trip: Trip? = nil, city: City? = nil) {
        self.id = UUID()
        self.title = title
        self.type = type.rawValue
        self.trip = trip
        self.city = city
        self.imagePaths = []
        self.occurredAt = Date()
        self.createdAt = Date()
    }
}

enum ExperienceType: String, Codable, CaseIterable, Identifiable {
    case place
    case object
    case food
    case event
    
    var id: String { rawValue }
    
    var displayName: String {
        switch self {
        case .place: return "地点"
        case .object: return "物品"
        case .food: return "美食"
        case .event: return "事件"
        }
    }
    
    var iconName: String {
        switch self {
        case .place: return "mappin.and.ellipse"
        case .object: return "cube.fill"
        case .food: return "fork.knife.circle.fill"
        case .event: return "star.fill"
        }
    }
    
    var color: String {
        switch self {
        case .place: return "#5B9BD5"
        case .object: return "#AF52DE"
        case .food: return "#FF9500"
        case .event: return "#FF6B9D"
        }
    }
}
