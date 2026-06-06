import SwiftUI
import SwiftData

struct ExperienceEditView: View {
    @Environment(\.modelContext) private var modelContext
    @Environment(\.dismiss) private var dismiss
    
    let trip: Trip?
    
    @State private var title: String = ""
    @State private var type: ExperienceType = .place
    @State private var userNotes: String = ""
    @State private var occurredAt: Date = Date()
    @State private var flavorRating: Int = 3
    @State private var priceRange: String = ""
    
    @Query private var cities: [City]
    @State private var selectedCity: City?
    @State private var selectedPlace: Place?
    
    init(trip: Trip? = nil) {
        self.trip = trip
    }
    
    private var availablePlaces: [Place] {
        selectedCity?.places ?? []
    }
    
    var body: some View {
        NavigationStack {
            Form {
                Section("基本信息") {
                    TextField("标题（如：唐三彩骆驼载乐俑）", text: $title)
                    
                    Picker("类型", selection: $type) {
                        ForEach(ExperienceType.allCases) { t in
                            Label(t.displayName, systemImage: t.iconName)
                                .tag(t)
                        }
                    }
                }
                
                if !cities.isEmpty {
                    Section("关联（可选）") {
                        Picker("城市", selection: $selectedCity) {
                            Text("未选择").tag(City?.none)
                            ForEach(trip?.cities ?? cities) { city in
                                Text(city.name).tag(City?.some(city))
                            }
                        }
                        .onChange(of: selectedCity) { _, _ in
                            selectedPlace = nil
                        }
                        
                        if !availablePlaces.isEmpty {
                            Picker("景点", selection: $selectedPlace) {
                                Text("未选择").tag(Place?.none)
                                ForEach(availablePlaces) { place in
                                    Text(place.name).tag(Place?.some(place))
                                }
                            }
                        }
                    }
                }
                
                if type == .food {
                    Section("美食专属") {
                        VStack(alignment: .leading) {
                            Text("口味评分：\(flavorRating) / 5")
                            Stepper("", value: $flavorRating, in: 1...5)
                                .labelsHidden()
                        }
                        TextField("价格（如：¥30-50）", text: $priceRange)
                    }
                }
                
                Section("时间") {
                    DatePicker("发生时间", selection: $occurredAt)
                }
                
                Section("我的笔记") {
                    TextField("记录你的感受", text: $userNotes, axis: .vertical)
                        .lineLimit(3...6)
                }
            }
            .navigationTitle("记录见闻")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .cancellationAction) {
                    Button(AppText.cancel.localized) { dismiss() }
                }
                ToolbarItem(placement: .confirmationAction) {
                    Button(AppText.save.localized) { save() }
                        .disabled(title.isEmpty)
                }
            }
        }
    }
    
    private func save() {
        let experience = Experience(title: title, type: type, trip: trip, city: selectedCity)
        experience.place = selectedPlace
        experience.occurredAt = occurredAt
        if !userNotes.isEmpty {
            experience.userNotes = userNotes
        }
        if type == .food {
            experience.flavorRating = flavorRating
            if !priceRange.isEmpty {
                experience.priceRange = priceRange
            }
        }
        modelContext.insert(experience)
        try? modelContext.save()
        ToastManager.shared.show("已记录：\(title)", variant: .success)
        dismiss()
    }
}

struct ExperienceDetailView: View {
    @Bindable var experience: Experience
    @Environment(\.modelContext) private var modelContext
    
    @State private var isLoadingAI = false
    @State private var showEdit = false
    
    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: TBSpacing.md) {
                headerCard
                aiIntroSection
                
                if let notes = experience.userNotes, !notes.isEmpty {
                    TBCard {
                        VStack(alignment: .leading, spacing: TBSpacing.xs) {
                            Text("我的笔记")
                                .font(TBFont.bodyEmphasized)
                            Text(notes)
                                .font(TBFont.body)
                        }
                    }
                }
            }
            .padding()
        }
        .navigationTitle(experience.title)
        .navigationBarTitleDisplayMode(.large)
        .toolbar {
            ToolbarItem(placement: .topBarTrailing) {
                Button {
                    showEdit = true
                } label: {
                    Image(systemName: "pencil")
                }
            }
        }
        .sheet(isPresented: $showEdit) {
            ExperienceEditView(trip: experience.trip)
        }
    }
    
    private var headerCard: some View {
        TBCard {
            VStack(alignment: .leading, spacing: TBSpacing.xs) {
                HStack {
                    if let type = ExperienceType(rawValue: experience.type) {
                        Image(systemName: type.iconName)
                            .foregroundStyle(Color(hex: type.color))
                        Text(type.displayName)
                            .font(TBFont.body)
                    }
                    Spacer()
                    Text(experience.occurredAt.formatted(date: .abbreviated, time: .shortened))
                        .font(TBFont.caption)
                        .foregroundStyle(.secondary)
                }
                
                if let city = experience.city {
                    LabeledContent("城市", value: city.name)
                }
                
                if let place = experience.place {
                    LabeledContent("景点", value: place.name)
                }
                
                if experience.type == ExperienceType.food.rawValue {
                    if let rating = experience.flavorRating {
                        HStack {
                            Text("口味评分")
                            ForEach(1...5, id: \.self) { i in
                                Image(systemName: i <= rating ? "star.fill" : "star")
                                    .foregroundStyle(.yellow)
                            }
                        }
                    }
                    if let price = experience.priceRange {
                        LabeledContent("价格", value: price)
                    }
                }
            }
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
                    } else if let intro = experience.aiIntroduction, !intro.isEmpty {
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
                
                if let intro = experience.aiIntroduction, !intro.isEmpty {
                    Text(intro)
                        .font(TBFont.body)
                } else {
                    Text("点击右上角生成 AI 介绍，了解这个东西的故事")
                        .font(TBFont.body)
                        .foregroundStyle(.secondary)
                }
            }
        }
    }
    
    private func generateAIIntro() {
        isLoadingAI = true
        Task {
            do {
                let result = try await ExperienceAIIntroService.shared.generateIntroduction(
                    title: experience.title,
                    type: ExperienceType(rawValue: experience.type) ?? .place,
                    userNotes: experience.userNotes
                )
                await MainActor.run {
                    experience.aiIntroduction = result
                    experience.introductionGeneratedAt = Date()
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
        experience.aiIntroduction = nil
        experience.introductionGeneratedAt = nil
        generateAIIntro()
    }
}
