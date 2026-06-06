import SwiftUI
import SwiftData

struct PlaceEditView: View {
    @Environment(\.modelContext) private var modelContext
    @Environment(\.dismiss) private var dismiss
    
    let city: City?
    
    @State private var name: String = ""
    @State private var category: PlaceCategory = .attraction
    @State private var visitStatus: VisitStatus = .planned
    @State private var rating: Int = 3
    @State private var address: String = ""
    @State private var notes: String = ""
    
    init(city: City? = nil) {
        self.city = city
    }
    
    var body: some View {
        NavigationStack {
            Form {
                Section("基本信息") {
                    TextField("名称（如：兵马俑）", text: $name)
                    Picker("类别", selection: $category) {
                        ForEach(PlaceCategory.allCases) { cat in
                            Label(cat.displayName, systemImage: cat.iconName)
                                .tag(cat)
                        }
                    }
                }
                
                Section("状态") {
                    Picker("状态", selection: $visitStatus) {
                        ForEach(VisitStatus.allCases) { status in
                            Text(status.displayName).tag(status)
                        }
                    }
                    
                    if visitStatus == .visited {
                        VStack(alignment: .leading) {
                            Text("评分：\(rating) / 5")
                            Stepper("", value: $rating, in: 1...5)
                                .labelsHidden()
                        }
                    }
                }
                
                Section("地址（可选）") {
                    TextField("地址", text: $address)
                }
                
                Section("笔记") {
                    TextField("补充说明", text: $notes, axis: .vertical)
                        .lineLimit(3...6)
                }
            }
            .navigationTitle("添加景点")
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
        let place = Place(name: name, category: category, city: city)
        place.visitStatus = visitStatus.rawValue
        if visitStatus == .visited {
            place.rating = rating
            place.visitedAt = Date()
        }
        if !address.isEmpty {
            place.address = address
        }
        if !notes.isEmpty {
            place.notes = notes
        }
        modelContext.insert(place)
        try? modelContext.save()
        ToastManager.shared.show("已添加景点：\(name)", variant: .success)
        dismiss()
    }
}

struct PlaceDetailView: View {
    @Bindable var place: Place
    @Environment(\.modelContext) private var modelContext
    
    @State private var isLoadingAI = false
    @State private var showEdit = false
    
    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: TBSpacing.md) {
                headerCard
                aiIntroSection
                
                if let notes = place.notes, !notes.isEmpty {
                    TBCard {
                        VStack(alignment: .leading, spacing: TBSpacing.xs) {
                            Text("笔记")
                                .font(TBFont.bodyEmphasized)
                            Text(notes)
                                .font(TBFont.body)
                        }
                    }
                }
            }
            .padding()
        }
        .navigationTitle(place.name)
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
            PlaceEditView(city: place.city)
        }
    }
    
    private var headerCard: some View {
        TBCard {
            VStack(alignment: .leading, spacing: TBSpacing.xs) {
                HStack {
                    Image(systemName: PlaceCategory(rawValue: place.category)?.iconName ?? "mappin")
                        .foregroundStyle(.tbAccent)
                    Text(PlaceCategory(rawValue: place.category)?.displayName ?? "其他")
                        .font(TBFont.body)
                    Spacer()
                    TBTag(
                        VisitStatus(rawValue: place.visitStatus)?.displayName ?? "未分类",
                        color: Color(hex: VisitStatus(rawValue: place.visitStatus)?.color ?? "#999999")
                    )
                }
                
                if let address = place.address, !address.isEmpty {
                    LabeledContent("地址", value: address)
                }
                
                if let rating = place.rating {
                    HStack {
                        Text("评分")
                        ForEach(1...5, id: \.self) { i in
                            Image(systemName: i <= rating ? "star.fill" : "star")
                                .foregroundStyle(.yellow)
                        }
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
                    } else if let intro = place.historicalBackground, !intro.isEmpty {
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
                
                if let intro = place.historicalBackground, !intro.isEmpty {
                    Text(intro)
                        .font(TBFont.body)
                } else {
                    Text("点击右上角生成 AI 介绍")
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
                let result = try await PlaceAIIntroService.shared.generateIntroduction(
                    placeName: place.name,
                    category: PlaceCategory(rawValue: place.category) ?? .attraction
                )
                await MainActor.run {
                    place.historicalBackground = result
                    place.backgroundGeneratedAt = Date()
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
        place.historicalBackground = nil
        place.backgroundGeneratedAt = nil
        generateAIIntro()
    }
}
