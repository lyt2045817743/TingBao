import SwiftUI
import SwiftData

struct TravelTabView: View {
    @Environment(\.modelContext) private var modelContext
    @Query(sort: \Trip.startDate, order: .reverse) private var trips: [Trip]
    @Query(sort: \Experience.occurredAt, order: .reverse) private var experiences: [Experience]
    
    @State private var showAddTrip = false
    
    var body: some View {
        NavigationStack {
            Group {
                if trips.isEmpty && experiences.isEmpty {
                    TBEmptyState(
                        icon: "airplane",
                        title: "还没有旅行记录",
                        message: "添加第一次旅行，开始你的旅行锦囊",
                        actionTitle: TravelText.addTrip.localized
                    ) {
                        showAddTrip = true
                    }
                } else {
                    contentList
                }
            }
            .navigationTitle(TravelText.title.localized)
            .toolbar {
                ToolbarItem(placement: .topBarTrailing) {
                    Button {
                        showAddTrip = true
                    } label: {
                        Image(systemName: "plus.circle.fill")
                            .font(.title2)
                    }
                }
            }
            .sheet(isPresented: $showAddTrip) {
                TripEditView()
            }
        }
    }
    
    private var contentList: some View {
        List {
            if !trips.isEmpty {
                Section("旅行") {
                    ForEach(trips) { trip in
                        NavigationLink(destination: TripDetailView(trip: trip)) {
                            TripRowView(trip: trip)
                        }
                    }
                    .onDelete(perform: deleteTrips)
                }
            }
            
            if !experiences.isEmpty {
                Section("最近见闻") {
                    ForEach(experiences.prefix(10)) { exp in
                        NavigationLink(destination: ExperienceDetailView(experience: exp)) {
                            ExperienceRowView(experience: exp)
                        }
                    }
                }
            }
        }
        .listStyle(.insetGrouped)
    }
    
    private func deleteTrips(at offsets: IndexSet) {
        for index in offsets {
            modelContext.delete(trips[index])
        }
        try? modelContext.save()
    }
}

struct TripRowView: View {
    let trip: Trip
    
    var body: some View {
        HStack(spacing: TBSpacing.sm) {
            Image(systemName: TripStatus(rawValue: trip.status)?.iconName ?? "airplane")
                .font(.title2)
                .foregroundStyle(.tbAccent)
                .frame(width: 40, height: 40)
                .background(Color.tbAccent.opacity(0.15))
                .clipShape(RoundedRectangle(cornerRadius: TBRadius.md))
            
            VStack(alignment: .leading, spacing: 4) {
                Text(trip.name)
                    .font(TBFont.bodyEmphasized)
                
                Text(dateRangeString)
                    .font(TBFont.caption)
                    .foregroundStyle(.secondary)
                
                HStack(spacing: 4) {
                    TBTag("\(trip.cities.count) 个城市", color: .tbAccent, icon: "building.2")
                    TBTag("\(trip.experiences.count) 个见闻", color: .tbPrimary, icon: "sparkles")
                }
            }
            
            Spacer()
        }
        .padding(.vertical, 4)
    }
    
    private var dateRangeString: String {
        let formatter = DateFormatter()
        formatter.dateFormat = "yyyy-MM-dd"
        let start = formatter.string(from: trip.startDate)
        if let end = trip.endDate {
            return "\(start) → \(formatter.string(from: end))"
        }
        return start
    }
}

struct ExperienceRowView: View {
    let experience: Experience
    
    var body: some View {
        HStack(spacing: TBSpacing.sm) {
            Image(systemName: ExperienceType(rawValue: experience.type)?.iconName ?? "sparkles")
                .font(.title3)
                .foregroundStyle(Color(hex: ExperienceType(rawValue: experience.type)?.color ?? "#999999"))
                .frame(width: 32)
            
            VStack(alignment: .leading, spacing: 4) {
                Text(experience.title)
                    .font(TBFont.bodyEmphasized)
                
                HStack(spacing: 4) {
                    if let type = ExperienceType(rawValue: experience.type) {
                        TBTag(type.displayName, color: Color(hex: type.color))
                    }
                    Text(experience.occurredAt.formatted(date: .abbreviated, time: .omitted))
                        .font(TBFont.caption)
                        .foregroundStyle(.secondary)
                }
            }
            
            Spacer()
        }
        .padding(.vertical, 4)
    }
}
