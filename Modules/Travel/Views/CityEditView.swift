import SwiftUI
import SwiftData

struct CityEditView: View {
    @Environment(\.modelContext) private var modelContext
    @Environment(\.dismiss) private var dismiss
    
    let trip: Trip?
    
    @State private var name: String = ""
    @State private var country: String = "中国"
    @State private var visitDate: Date = Date()
    @State private var hasVisitDate: Bool = false
    
    init(trip: Trip? = nil) {
        self.trip = trip
    }
    
    var body: some View {
        NavigationStack {
            Form {
                Section("城市信息") {
                    TextField("城市名（如：西安）", text: $name)
                    TextField("国家", text: $country)
                }
                
                Section("到访日期") {
                    Toggle("设置到访日期", isOn: $hasVisitDate)
                    if hasVisitDate {
                        DatePicker("到访日期", selection: $visitDate, displayedComponents: .date)
                    }
                }
            }
            .navigationTitle("添加城市")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .cancellationAction) {
                    Button(AppText.cancel.localized) { dismiss() }
                }
                ToolbarItem(placement: .confirmationAction) {
                    Button(AppText.save.localized) { save() }
                        .disabled(name.isEmpty)
                }
            }
        }
    }
    
    private func save() {
        let city = City(name: name, trip: trip, country: country)
        if hasVisitDate {
            city.visitDate = visitDate
        }
        modelContext.insert(city)
        try? modelContext.save()
        ToastManager.shared.show("已添加城市：\(name)", variant: .success)
        dismiss()
    }
}

struct CityDetailView: View {
    @Bindable var city: City
    @Environment(\.modelContext) private var modelContext
    
    @State private var showAddPlace = false
    @State private var isLoadingAI = false
    
    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: TBSpacing.md) {
                aiIntroSection
                
                placesSection
            }
            .padding()
        }
        .navigationTitle(city.name)
        .navigationBarTitleDisplayMode(.large)
        .toolbar {
            ToolbarItem(placement: .topBarTrailing) {
                Button {
                    showAddPlace = true
                } label: {
                    Image(systemName: "plus.circle")
                }
            }
        }
        .sheet(isPresented: $showAddPlace) {
            PlaceEditView(city: city)
        }
    }
    
    private var aiIntroSection: some View {
        TBCard {
            VStack(alignment: .leading, spacing: TBSpacing.xs) {
                HStack {
                    HStack(spacing: 4) {
                        Image(systemName: "sparkles")
                        Text("AI 介绍")
                    }
                    .font(TBFont.bodyEmphasized)
                    .foregroundStyle(.tbPrimary)
                    
                    Spacer()
                    
                    if isLoadingAI {
                        ProgressView()
                    } else if city.hasBackground {
                        Button {
                            regenerate()
                        } label: {
                            Image(systemName: "arrow.clockwise")
                        }
                    } else {
                        Button {
                            generateAIIntro()
                        } label: {
                            Image(systemName: "sparkles")
                        }
                    }
                }
                
                if let intro = city.historicalBackground, !intro.isEmpty {
                    Text(intro)
                        .font(TBFont.body)
                } else {
                    Text("点击右上角生成 AI 介绍，了解这座城市的历史背景")
                        .font(TBFont.body)
                        .foregroundStyle(.secondary)
                }
            }
        }
    }
    
    private var placesSection: some View {
        VStack(alignment: .leading, spacing: TBSpacing.xs) {
            HStack {
                Text("景点")
                    .font(TBFont.title3)
                Spacer()
                Button {
                    showAddPlace = true
                } label: {
                    Image(systemName: "plus.circle")
                }
            }
            
            if city.places.isEmpty {
                TBCard {
                    Text("还没有添加景点")
                        .font(TBFont.body)
                        .foregroundStyle(.secondary)
                        .frame(maxWidth: .infinity)
                        .padding()
                }
            } else {
                ForEach(city.places) { place in
                    NavigationLink(destination: PlaceDetailView(place: place)) {
                        TBCard {
                            HStack {
                                Image(systemName: PlaceCategory(rawValue: place.category)?.iconName ?? "mappin")
                                    .foregroundStyle(Color(hex: VisitStatus(rawValue: place.visitStatus)?.color ?? "#999999"))
                                VStack(alignment: .leading) {
                                    Text(place.name)
                                        .font(TBFont.bodyEmphasized)
                                        .foregroundStyle(.primary)
                                    if let status = VisitStatus(rawValue: place.visitStatus) {
                                        Text(status.displayName)
                                            .font(TBFont.caption)
                                            .foregroundStyle(.secondary)
                                    }
                                }
                                Spacer()
                            }
                        }
                    }
                    .buttonStyle(.plain)
                }
            }
        }
    }
    
    private func generateAIIntro() {
        isLoadingAI = true
        Task {
            do {
                let result = try await CityAIIntroService.shared.generateBackground(for: city.name)
                await MainActor.run {
                    city.historicalBackground = result
                    city.backgroundGeneratedAt = Date()
                    try? modelContext.save()
                    isLoadingAI = false
                }
            } catch {
                await MainActor.run {
                    isLoadingAI = false
                    ToastManager.shared.show(error.localizedDescription, variant: .error)
                }
            }
        }
    }
    
    private func regenerate() {
        city.historicalBackground = nil
        city.backgroundGeneratedAt = nil
        generateAIIntro()
    }
}
