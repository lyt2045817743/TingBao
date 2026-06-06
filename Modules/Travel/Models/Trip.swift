import Foundation
import SwiftData

@Model
final class Trip {
    @Attribute(.unique) var id: UUID
    var name: String
    var startDate: Date
    var endDate: Date?
    var coverImagePath: String?
    var notes: String?
    var status: String
    var createdAt: Date
    var updatedAt: Date
    
    @Relationship(deleteRule: .cascade, inverse: \City.trip)
    var cities: [City] = []
    
    @Relationship(deleteRule: .cascade, inverse: \Experience.trip)
    var experiences: [Experience] = []
    
    init(name: String, startDate: Date, endDate: Date? = nil) {
        self.id = UUID()
        self.name = name
        self.startDate = startDate
        self.endDate = endDate
        self.status = TripStatus.planned.rawValue
        self.createdAt = Date()
        self.updatedAt = Date()
    }
}

enum TripStatus: String, Codable, CaseIterable, Identifiable {
    case planned
    case ongoing
    case completed
    
    var id: String { rawValue }
    
    var displayName: String {
        switch self {
        case .planned: return "计划中"
        case .ongoing: return "进行中"
        case .completed: return "已完成"
        }
    }
    
    var iconName: String {
        switch self {
        case .planned: return "calendar"
        case .ongoing: return "airplane.circle"
        case .completed: return "checkmark.circle"
        }
    }
}
