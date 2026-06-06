import Foundation

@Observable
final class FeatureGate {
    static let shared = FeatureGate()
    
    private(set) var usageStats: [Feature: UsageStat] = [:]
    private let storageKey = "featuregate.usageStats"
    
    private init() {
        load()
    }
    
    func record(_ feature: Feature, metadata: [String: String] = [:]) {
        let today = Date()
        let dateKey = UsageStat.dateKey(today)
        var stat = usageStats[feature] ?? UsageStat(feature: feature)
        stat.totalCount += 1
        stat.lastUsedAt = today
        stat.estimatedCost += feature.estimatedCostPerCall
        stat.dailyCounts[dateKey, default: 0] += 1
        usageStats[feature] = stat
        save()
    }
    
    func monthlyUsage(referenceDate: Date = Date()) -> [Feature: UsageStat] {
        var result: [Feature: UsageStat] = [:]
        for (feature, stat) in usageStats {
            let monthlyCount = stat.countInMonth(referenceDate)
            if monthlyCount > 0 {
                let ratio = Decimal(monthlyCount) / Decimal(stat.totalCount == 0 ? 1 : stat.totalCount)
                let monthlyCost = stat.estimatedCost * ratio
                var monthlyStat = UsageStat(
                    feature: feature,
                    totalCount: monthlyCount,
                    lastUsedAt: stat.lastUsedAt,
                    estimatedCost: monthlyCost
                )
                monthlyStat.dailyCounts = stat.dailyCounts
                result[feature] = monthlyStat
            }
        }
        return result
    }
    
    func monthlyEstimatedCost(referenceDate: Date = Date()) -> Decimal {
        return monthlyUsage(referenceDate: referenceDate)
            .values
            .reduce(0) { $0 + $1.estimatedCost }
    }
    
    func isOverSoftLimit(_ feature: Feature) -> Bool {
        let today = Date()
        let stat = usageStats[feature]
        let count = stat?.countOnDay(today) ?? 0
        let perFeatureLimit = max(1, AppConfig.shared.dailySoftLimit / 10)
        return count > perFeatureLimit
    }
    
    func totalUsageCount() -> Int {
        return usageStats.values.reduce(0) { $0 + $1.totalCount }
    }
    
    func resetMonthly() {
        let calendar = Calendar.current
        let now = Date()
        for (feature, stat) in usageStats {
            let filtered = stat.dailyCounts.filter { key, _ in
                let parts = key.split(separator: "-")
                guard parts.count == 3,
                      let year = Int(parts[0]),
                      let month = Int(parts[1]) else { return false }
                let comps = calendar.dateComponents([.year, .month], from: now)
                return year == comps.year && month == comps.month
            }
            var newStat = stat
            newStat.dailyCounts = filtered
            usageStats[feature] = newStat
        }
        save()
    }
    
    private func load() {
        guard let data = UserDefaults.standard.data(forKey: storageKey),
              let stats = try? JSONDecoder().decode([String: UsageStat].self, from: data) else {
            return
        }
        for (key, stat) in stats {
            if let feature = Feature(rawValue: key) {
                usageStats[feature] = stat
            }
        }
    }
    
    private func save() {
        let dict = Dictionary(uniqueKeysWithValues: usageStats.map { ($0.key.rawValue, $0.value) })
        if let data = try? JSONEncoder().encode(dict) {
            UserDefaults.standard.set(data, forKey: storageKey)
        }
    }
}
