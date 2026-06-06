import Foundation
import SwiftData

@Model
final class City {
    @Attribute(.unique) var id: UUID
    var name: String
    var country: String?
    var historicalBackground: String?
    var backgroundGeneratedAt: Date?
    var visitDate: Date?
    var sortIndex: Int
    var createdAt: Date
    
    @Relationship var trip: Trip?
    
    @Relationship(deleteRule: .cascade, inverse: \Place.city)
    var places: [Place] = []
    
    init(name: String, trip: Trip? = nil, country: String? = nil) {
        self.id = UUID()
        self.name = name
        self.country = country
        self.trip = trip
        self.sortIndex = 0
        self.createdAt = Date()
    }
}

extension City {
    var needsBackgroundRefresh: Bool {
        guard let generatedAt = backgroundGeneratedAt else { return true }
        let weekAgo = Calendar.current.date(byAdding: .day, value: -7, to: Date()) ?? Date()
        return generatedAt < weekAgo
    }
    
    var hasBackground: Bool {
        !((historicalBackground ?? "").isEmpty)
    }
}
