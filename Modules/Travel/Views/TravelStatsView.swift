import SwiftUI
import SwiftData

struct TravelStatsView: View {
    @Query private var trips: [Trip]
    @Query private var cities: [City]
    @Query private var experiences: [Experience]
    
    private var totalCities: Int { Set(cities.map { $0.name }).count }
    private var totalExperiences: Int { experiences.count }
    private var totalTrips: Int { trips.count }
    private var completedTrips: Int { trips.filter { $0.status == TripStatus.completed.rawValue }.count }
    private var totalDays: Int {
        trips.reduce(0) { sum, trip in
            if let end = trip.endDate {
                let days = Calendar.current.dateComponents([.day], from: trip.startDate, to: end).day ?? 0
                return sum + days + 1
            }
            return sum + 1
        }
    }
    private var foodCount: Int { experiences.filter { $0.type == ExperienceType.food.rawValue }.count }
    private var placeCount: Int { experiences.filter { $0.type == ExperienceType.place.rawValue }.count }
    private var objectCount: Int { experiences.filter { $0.type == ExperienceType.object.rawValue }.count }
    
    var body: some View {
        List {
            Section("旅行概况") {
                statRow("旅行次数", value: "\(totalTrips)", icon: "airplane", color: .tbAccent)
                statRow("已完成", value: "\(completedTrips)", icon: "checkmark.circle", color: .tbSuccess)
                statRow("旅行天数", value: "\(totalDays)", icon: "calendar", color: .tbPrimary)
                statRow("城市数", value: "\(totalCities)", icon: "building.2", color: .tbAccent)
            }
            
            Section("见闻统计") {
                statRow("见闻总数", value: "\(totalExperiences)", icon: "sparkles", color: .tbPrimary)
                statRow("地点", value: "\(placeCount)", icon: "mappin.and.ellipse", color: .tbAccent)
                statRow("物品", value: "\(objectCount)", icon: "cube.fill", color: .tbPrimary)
                statRow("美食", value: "\(foodCount)", icon: "fork.knife", color: .tbWarning)
            }
        }
        .navigationTitle("旅行统计")
    }
    
    private func statRow(_ label: String, value: String, icon: String, color: Color) -> some View {
        HStack {
            Image(systemName: icon)
                .foregroundStyle(color)
                .frame(width: 24)
            Text(label)
            Spacer()
            Text(value)
                .font(TBFont.bodyEmphasized)
                .foregroundStyle(.secondary)
        }
    }
}
