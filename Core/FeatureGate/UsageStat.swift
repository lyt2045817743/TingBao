import Foundation

struct UsageStat: Codable, Sendable, Identifiable {
    var id: String { feature.rawValue }
    let feature: Feature
    var totalCount: Int
    var lastUsedAt: Date?
    var estimatedCost: Decimal
    var dailyCounts: [String: Int]
    
    init(
        feature: Feature,
        totalCount: Int = 0,
        lastUsedAt: Date? = nil,
        estimatedCost: Decimal = 0,
        dailyCounts: [String: Int] = [:]
    ) {
        self.feature = feature
        self.totalCount = totalCount
        self.lastUsedAt = lastUsedAt
        self.estimatedCost = estimatedCost
        self.dailyCounts = dailyCounts
    }
    
    func countOnDay(_ date: Date) -> Int {
        let key = Self.dateKey(date)
        return dailyCounts[key] ?? 0
    }
    
    func countInMonth(_ date: Date) -> Int {
        let calendar = Calendar.current
        let components = calendar.dateComponents([.year, .month], from: date)
        return dailyCounts
            .filter { key, _ in
                let parts = key.split(separator: "-")
                guard parts.count == 3,
                      let year = Int(parts[0]),
                      let month = Int(parts[1]) else { return false }
                return year == components.year && month == components.month
            }
            .values
            .reduce(0, +)
    }
    
    static func dateKey(_ date: Date) -> String {
        let formatter = DateFormatter()
        formatter.dateFormat = "yyyy-MM-dd"
        return formatter.string(from: date)
    }
}
