import SwiftUI

struct FeatureBadge: View {
    let feature: Feature
    
    var body: some View {
        if feature.tier == .paid {
            HStack(spacing: 2) {
                Image(systemName: "sparkles")
                    .font(.caption2)
                Text("AI")
                    .font(.caption2)
                    .fontWeight(.medium)
            }
            .padding(.horizontal, 6)
            .padding(.vertical, 2)
            .background(Color.yellow.opacity(0.2))
            .foregroundStyle(.orange)
            .clipShape(Capsule())
        }
    }
}

struct UsageStatsView: View {
    @Bindable var featureGate: FeatureGate = .shared
    @State private var monthlyStats: [Feature: UsageStat] = [:]
    @State private var totalCost: Decimal = 0
    
    var body: some View {
        List {
            Section {
                HStack {
                    Text("本月调用次数")
                    Spacer()
                    Text("\(monthlyTotalCount())")
                        .foregroundStyle(.secondary)
                }
                HStack {
                    Text("本月预估费用")
                    Spacer()
                    Text(costString(totalCost))
                        .foregroundStyle(.secondary)
                }
            } header: {
                Text("本月统计")
            }
            
            if !monthlyStats.isEmpty {
                Section("按功能") {
                    ForEach(sortedFeatures(), id: \.self) { feature in
                        if let stat = monthlyStats[feature] {
                            HStack {
                                Image(systemName: feature.iconName)
                                    .frame(width: 24)
                                    .foregroundStyle(.secondary)
                                VStack(alignment: .leading) {
                                    Text(feature.displayName)
                                        .font(TBFont.body)
                                    Text("每次约 \(costString(feature.estimatedCostPerCall))")
                                        .font(TBFont.caption)
                                        .foregroundStyle(.secondary)
                                }
                                Spacer()
                                VStack(alignment: .trailing) {
                                    Text("\(stat.totalCount) 次")
                                        .font(TBFont.bodyEmphasized)
                                    Text(costString(stat.estimatedCost))
                                        .font(TBFont.caption)
                                        .foregroundStyle(.secondary)
                                }
                            }
                        }
                    }
                }
            }
            
            if monthlyStats.isEmpty {
                Section {
                    Text("本月还没有使用付费功能")
                        .foregroundStyle(.secondary)
                        .frame(maxWidth: .infinity, alignment: .center)
                        .padding()
                }
            }
        }
        .navigationTitle("用量统计")
        .onAppear {
            refresh()
        }
    }
    
    private func sortedFeatures() -> [Feature] {
        monthlyStats.keys.sorted { a, b in
            (monthlyStats[a]?.totalCount ?? 0) > (monthlyStats[b]?.totalCount ?? 0)
        }
    }
    
    private func monthlyTotalCount() -> Int {
        monthlyStats.values.reduce(0) { $0 + $1.totalCount }
    }
    
    private func costString(_ cost: Decimal) -> String {
        let formatter = NumberFormatter()
        formatter.numberStyle = .currency
        formatter.locale = Locale(identifier: "zh_CN")
        formatter.currencyCode = "CNY"
        return formatter.string(from: NSDecimalNumber(decimal: cost)) ?? "¥0"
    }
    
    private func refresh() {
        monthlyStats = featureGate.monthlyUsage()
        totalCost = featureGate.monthlyEstimatedCost()
    }
}

#Preview {
    NavigationStack {
        UsageStatsView()
    }
}
