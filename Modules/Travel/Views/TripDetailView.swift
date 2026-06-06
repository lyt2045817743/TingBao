import SwiftUI
import SwiftData

struct TripDetailView: View {
    @Bindable var trip: Trip
    @Environment(\.modelContext) private var modelContext
    
    @State private var showAddCity = false
    @State private var showAddExperience = false
    @State private var showTimeline = false
    
    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: TBSpacing.md) {
                tripHeader
                
                citiesSection
                
                experiencesSection
                
                Spacer()
            }
            .padding()
        }
        .navigationTitle(trip.name)
        .navigationBarTitleDisplayMode(.large)
        .toolbar {
            ToolbarItem(placement: .topBarTrailing) {
                Menu {
                    Button {
                        showAddCity = true
                    } label: {
                        Label(TravelText.addCity.localized, systemImage: "building.2")
                    }
                    Button {
                        showAddExperience = true
                    } label: {
                        Label(TravelText.addExperience.localized, systemImage: "sparkles")
                    }
                    Button {
                        showTimeline = true
                    } label: {
                        Label("时间线", systemImage: "calendar.day.timeline.left")
                    }
                } label: {
                    Image(systemName: "plus.circle")
                }
            }
        }
        .sheet(isPresented: $showAddCity) {
            CityEditView(trip: trip)
        }
        .sheet(isPresented: $showAddExperience) {
            ExperienceEditView(trip: trip)
        }
        .sheet(isPresented: $showTimeline) {
            TimelineView(trip: trip)
        }
    }
    
    private var tripHeader: some View {
        TBCard {
            VStack(alignment: .leading, spacing: TBSpacing.xs) {
                HStack {
                    Image(systemName: TripStatus(rawValue: trip.status)?.iconName ?? "airplane")
                        .foregroundStyle(.tbAccent)
                    Text(TripStatus(rawValue: trip.status)?.displayName ?? "计划中")
                        .font(TBFont.bodyEmphasized)
                    Spacer()
                }
                
                LabeledContent("开始", value: trip.startDate.formatted(date: .abbreviated, time: .omitted))
                if let endDate = trip.endDate {
                    LabeledContent("结束", value: endDate.formatted(date: .abbreviated, time: .omitted))
                }
                
                if let notes = trip.notes, !notes.isEmpty {
                    Text(notes)
                        .font(TBFont.body)
                        .foregroundStyle(.secondary)
                }
            }
        }
    }
    
    private var citiesSection: some View {
        VStack(alignment: .leading, spacing: TBSpacing.xs) {
            HStack {
                Text("城市")
                    .font(TBFont.title3)
                Spacer()
                Button {
                    showAddCity = true
                } label: {
                    Image(systemName: "plus.circle")
                }
            }
            
            if trip.cities.isEmpty {
                TBCard {
                    Text("还没有添加城市")
                        .font(TBFont.body)
                        .foregroundStyle(.secondary)
                        .frame(maxWidth: .infinity)
                        .padding()
                }
            } else {
                ForEach(trip.cities) { city in
                    NavigationLink(destination: CityDetailView(city: city)) {
                        TBCard {
                            HStack {
                                Image(systemName: "building.2.fill")
                                    .foregroundStyle(.tbAccent)
                                VStack(alignment: .leading) {
                                    Text(city.name)
                                        .font(TBFont.bodyEmphasized)
                                        .foregroundStyle(.primary)
                                    if let country = city.country {
                                        Text(country)
                                            .font(TBFont.caption)
                                            .foregroundStyle(.secondary)
                                    }
                                }
                                Spacer()
                                Text("\(city.places.count)")
                                    .font(TBFont.caption)
                                    .foregroundStyle(.secondary)
                            }
                        }
                    }
                    .buttonStyle(.plain)
                }
            }
        }
    }
    
    private var experiencesSection: some View {
        VStack(alignment: .leading, spacing: TBSpacing.xs) {
            HStack {
                Text("见闻")
                    .font(TBFont.title3)
                Spacer()
                Button {
                    showAddExperience = true
                } label: {
                    Image(systemName: "plus.circle")
                }
            }
            
            if trip.experiences.isEmpty {
                TBCard {
                    Text("还没有记录见闻")
                        .font(TBFont.body)
                        .foregroundStyle(.secondary)
                        .frame(maxWidth: .infinity)
                        .padding()
                }
            } else {
                ForEach(trip.experiences.prefix(5)) { exp in
                    NavigationLink(destination: ExperienceDetailView(experience: exp)) {
                        ExperienceRowView(experience: exp)
                            .padding()
                            .background(Color.backgroundSecondary)
                            .clipShape(RoundedRectangle(cornerRadius: TBRadius.md))
                    }
                    .buttonStyle(.plain)
                }
                
                if trip.experiences.count > 5 {
                    Button {
                        showTimeline = true
                    } label: {
                        Text("查看全部 \(trip.experiences.count) 个见闻")
                            .font(TBFont.bodyEmphasized)
                            .foregroundStyle(.tbAccent)
                    }
                }
            }
        }
    }
}
