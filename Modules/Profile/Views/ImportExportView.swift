import SwiftUI
import SwiftData
import UniformTypeIdentifiers

struct ImportExportView: View {
    @Environment(\.modelContext) private var modelContext
    @Environment(\.dismiss) private var dismiss
    
    @State private var isExporting = false
    @State private var isImporting = false
    @State private var exportURL: URL?
    @State private var showShareSheet = false
    @State private var showImporter = false
    
    var body: some View {
        NavigationStack {
            List {
                Section {
                    Button {
                        exportData()
                    } label: {
                        HStack {
                            Image(systemName: "square.and.arrow.up")
                                .foregroundStyle(.tbPrimary)
                            Text("导出所有数据")
                            Spacer()
                            if isExporting {
                                ProgressView()
                            }
                        }
                    }
                    .disabled(isExporting)
                    
                    if let url = exportURL {
                        VStack(alignment: .leading) {
                            Text("已导出到：\(url.lastPathComponent)")
                                .font(TBFont.caption)
                                .foregroundStyle(.secondary)
                            Button("分享文件") {
                                showShareSheet = true
                            }
                            .font(TBFont.caption)
                        }
                    }
                } header: {
                    Text("导出")
                } footer: {
                    Text("数据将以 JSON 格式导出到 Documents 目录，可用于备份或迁移。")
                }
                
                Section {
                    Button {
                        showImporter = true
                    } label: {
                        HStack {
                            Image(systemName: "square.and.arrow.down")
                                .foregroundStyle(.tbAccent)
                            Text("从 JSON 导入")
                            Spacer()
                            if isImporting {
                                ProgressView()
                            }
                        }
                    }
                    .disabled(isImporting)
                } header: {
                    Text("导入")
                } footer: {
                    Text("导入会覆盖现有数据，请谨慎操作。建议先导出当前数据作为备份。")
                }
            }
            .navigationTitle("数据管理")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .cancellationAction) {
                    Button("完成") { dismiss() }
                }
            }
            .sheet(isPresented: $showShareSheet) {
                if let url = exportURL {
                    ShareSheet(items: [url])
                }
            }
            .fileImporter(
                isPresented: $showImporter,
                allowedContentTypes: [.json]
            ) { result in
                handleImport(result: result)
            }
        }
    }
    
    private func exportData() {
        isExporting = true
        Task {
            do {
                let url = try await DataExporter.export(modelContext: modelContext)
                await MainActor.run {
                    exportURL = url
                    isExporting = false
                    ToastManager.shared.show("导出成功", variant: .success)
                }
            } catch {
                await MainActor.run {
                    isExporting = false
                    ToastManager.shared.show("导出失败：\(error.localizedDescription)", variant: .error)
                }
            }
        }
    }
    
    private func handleImport(result: Result<URL, Error>) {
        switch result {
        case .success(let url):
            isImporting = true
            Task {
                do {
                    try await DataImporter.importData(from: url, modelContext: modelContext)
                    await MainActor.run {
                        isImporting = false
                        ToastManager.shared.show("导入成功", variant: .success)
                    }
                } catch {
                    await MainActor.run {
                        isImporting = false
                        ToastManager.shared.show("导入失败：\(error.localizedDescription)", variant: .error)
                    }
                }
            }
        case .failure(let error):
            ToastManager.shared.show("选择文件失败：\(error.localizedDescription)", variant: .error)
        }
    }
}

struct ShareSheet: UIViewControllerRepresentable {
    let items: [Any]
    
    func makeUIViewController(context: Context) -> UIActivityViewController {
        UIActivityViewController(activityItems: items, applicationActivities: nil)
    }
    
    func updateUIViewController(_ uiViewController: UIActivityViewController, context: Context) {}
}

@MainActor
enum DataExporter {
    static func export(modelContext: ModelContext) async throws -> URL {
        let dateFormatter = DateFormatter()
        dateFormatter.dateFormat = "yyyyMMdd_HHmmss"
        let filename = "TingBao_Backup_\(dateFormatter.string(from: Date())).json"
        
        let documentsURL = try FileManager.default.url(
            for: .documentDirectory,
            in: .userDomainMask,
            appropriateFor: nil,
            create: true
        )
        let fileURL = documentsURL.appendingPathComponent(filename)
        
        let backup = try collectData(modelContext: modelContext)
        let encoder = JSONEncoder()
        encoder.dateEncodingStrategy = .iso8601
        encoder.outputFormatting = [.prettyPrinted, .sortedKeys]
        let data = try encoder.encode(backup)
        try data.write(to: fileURL)
        return fileURL
    }
    
    private static func collectData(modelContext: ModelContext) throws -> DataBackup {
        let rooms = try modelContext.fetch(FetchDescriptor<Room>())
        let items = try modelContext.fetch(FetchDescriptor<Item>())
        let tags = try modelContext.fetch(FetchDescriptor<Tag>())
        let shopping = try modelContext.fetch(FetchDescriptor<ShoppingItem>())
        let trips = try modelContext.fetch(FetchDescriptor<Trip>())
        let cities = try modelContext.fetch(FetchDescriptor<City>())
        let places = try modelContext.fetch(FetchDescriptor<Place>())
        let experiences = try modelContext.fetch(FetchDescriptor<Experience>())
        
        return DataBackup(
            version: "1.0",
            exportDate: Date(),
            rooms: rooms.map { $0.toDTO() },
            items: items.map { $0.toDTO() },
            tags: tags.map { $0.toDTO() },
            shoppingItems: shopping.map { $0.toDTO() },
            trips: trips.map { $0.toDTO() },
            cities: cities.map { $0.toDTO() },
            places: places.map { $0.toDTO() },
            experiences: experiences.map { $0.toDTO() }
        )
    }
}

@MainActor
enum DataImporter {
    static func importData(from url: URL, modelContext: ModelContext) async throws {
        let access = url.startAccessingSecurityScopedResource()
        defer {
            if access {
                url.stopAccessingSecurityScopedResource()
            }
        }
        
        let data = try Data(contentsOf: url)
        let decoder = JSONDecoder()
        decoder.dateDecodingStrategy = .iso8601
        let backup = try decoder.decode(DataBackup.self, from: data)
        
        try clearAll(modelContext: modelContext)
        
        let roomMap: [UUID: Room] = Dictionary(uniqueKeysWithValues: backup.rooms.map { dto in
            let room = Room(
                name: dto.name,
                iconName: dto.iconName,
                colorHex: dto.colorHex,
                sortIndex: dto.sortIndex
            )
            room.id = dto.id
            room.createdAt = dto.createdAt
            room.updatedAt = dto.updatedAt
            return (dto.id, room)
        })
        roomMap.values.forEach { modelContext.insert($0) }
        
        let tagMap: [UUID: Tag] = Dictionary(uniqueKeysWithValues: backup.tags.map { dto in
            let tag = Tag(name: dto.name, iconName: dto.iconName, colorHex: dto.colorHex)
            tag.id = dto.id
            tag.createdAt = dto.createdAt
            return (dto.id, tag)
        })
        tagMap.values.forEach { modelContext.insert($0) }
        
        for dto in backup.items {
            let item = Item(
                name: dto.name,
                locationDescription: dto.locationDescription,
                notes: dto.notes,
                quantity: dto.quantity,
                lowStockThreshold: dto.lowStockThreshold
            )
            item.id = dto.id
            item.imagePath = dto.imagePath
            item.createdAt = dto.createdAt
            item.updatedAt = dto.updatedAt
            item.lastUsedAt = dto.lastUsedAt
            if let roomId = dto.roomId, let room = roomMap[roomId] {
                item.room = room
            }
            item.tags = dto.tagIds.compactMap { tagMap[$0] }
            modelContext.insert(item)
        }
        
        for dto in backup.shoppingItems {
            let item = ShoppingItem(
                name: dto.name,
                category: dto.category,
                quantity: dto.quantity,
                priority: dto.priority
            )
            item.id = dto.id
            item.isPurchased = dto.isPurchased
            item.purchasedAt = dto.purchasedAt
            item.notes = dto.notes
            item.createdAt = dto.createdAt
            modelContext.insert(item)
        }
        
        let tripMap: [UUID: Trip] = Dictionary(uniqueKeysWithValues: backup.trips.map { dto in
            let trip = Trip(name: dto.name, startDate: dto.startDate, endDate: dto.endDate)
            trip.id = dto.id
            trip.notes = dto.notes
            trip.coverImagePath = dto.coverImagePath
            trip.status = dto.status
            trip.createdAt = dto.createdAt
            trip.updatedAt = dto.updatedAt
            return (dto.id, trip)
        })
        tripMap.values.forEach { modelContext.insert($0) }
        
        let cityMap: [UUID: City] = Dictionary(uniqueKeysWithValues: backup.cities.map { dto in
            let city = City(name: dto.name, country: dto.country)
            city.id = dto.id
            city.historicalBackground = dto.historicalBackground
            city.backgroundGeneratedAt = dto.backgroundGeneratedAt
            city.visitDate = dto.visitDate
            city.sortIndex = dto.sortIndex
            city.createdAt = dto.createdAt
            if let tripId = dto.tripId, let trip = tripMap[tripId] {
                city.trip = trip
            }
            return (dto.id, city)
        })
        cityMap.values.forEach { modelContext.insert($0) }
        
        for dto in backup.places {
            let place = Place(
                name: dto.name,
                category: PlaceCategory(rawValue: dto.category) ?? .other,
                city: nil
            )
            place.id = dto.id
            place.historicalBackground = dto.historicalBackground
            place.backgroundGeneratedAt = dto.backgroundGeneratedAt
            place.address = dto.address
            place.visitStatus = dto.visitStatus
            place.rating = dto.rating
            place.notes = dto.notes
            place.sortIndex = dto.sortIndex
            place.createdAt = dto.createdAt
            place.visitedAt = dto.visitedAt
            if let cityId = dto.cityId, let city = cityMap[cityId] {
                place.city = city
            }
            modelContext.insert(place)
        }
        
        for dto in backup.experiences {
            let exp = Experience(
                title: dto.title,
                type: ExperienceType(rawValue: dto.type) ?? .place
            )
            exp.id = dto.id
            exp.aiIntroduction = dto.aiIntroduction
            exp.introductionGeneratedAt = dto.introductionGeneratedAt
            exp.userNotes = dto.userNotes
            exp.imagePaths = dto.imagePaths
            exp.occurredAt = dto.occurredAt
            exp.createdAt = dto.createdAt
            exp.flavorRating = dto.flavorRating
            exp.priceRange = dto.priceRange
            if let tripId = dto.tripId, let trip = tripMap[tripId] {
                exp.trip = trip
            }
            if let cityId = dto.cityId, let city = cityMap[cityId] {
                exp.city = city
            }
            modelContext.insert(exp)
        }
        
        try modelContext.save()
    }
    
    private static func clearAll(modelContext: ModelContext) throws {
        try modelContext.delete(model: Item.self)
        try modelContext.delete(model: Room.self)
        try modelContext.delete(model: Tag.self)
        try modelContext.delete(model: ShoppingItem.self)
        try modelContext.delete(model: Trip.self)
        try modelContext.delete(model: City.self)
        try modelContext.delete(model: Place.self)
        try modelContext.delete(model: Experience.self)
        try modelContext.save()
    }
}

struct DataBackup: Codable {
    let version: String
    let exportDate: Date
    let rooms: [RoomDTO]
    let items: [ItemDTO]
    let tags: [TagDTO]
    let shoppingItems: [ShoppingItemDTO]
    let trips: [TripDTO]
    let cities: [CityDTO]
    let places: [PlaceDTO]
    let experiences: [ExperienceDTO]
}

extension Room {
    func toDTO() -> RoomDTO {
        RoomDTO(
            id: id,
            name: name,
            iconName: iconName,
            colorHex: colorHex,
            sortIndex: sortIndex,
            createdAt: createdAt,
            updatedAt: updatedAt
        )
    }
}

extension Item {
    func toDTO() -> ItemDTO {
        ItemDTO(
            id: id,
            name: name,
            locationDescription: locationDescription,
            notes: notes,
            imagePath: imagePath,
            quantity: quantity,
            lowStockThreshold: lowStockThreshold,
            createdAt: createdAt,
            updatedAt: updatedAt,
            lastUsedAt: lastUsedAt,
            roomId: room?.id,
            tagIds: tags.map { $0.id }
        )
    }
}

extension Tag {
    func toDTO() -> TagDTO {
        TagDTO(
            id: id,
            name: name,
            iconName: iconName,
            colorHex: colorHex,
            createdAt: createdAt
        )
    }
}

extension ShoppingItem {
    func toDTO() -> ShoppingItemDTO {
        ShoppingItemDTO(
            id: id,
            name: name,
            category: category,
            quantity: quantity,
            isPurchased: isPurchased,
            priority: priority,
            createdAt: createdAt,
            purchasedAt: purchasedAt,
            notes: notes
        )
    }
}

extension Trip {
    func toDTO() -> TripDTO {
        TripDTO(
            id: id,
            name: name,
            startDate: startDate,
            endDate: endDate,
            notes: notes,
            coverImagePath: coverImagePath,
            status: status,
            createdAt: createdAt,
            updatedAt: updatedAt
        )
    }
}

extension City {
    func toDTO() -> CityDTO {
        CityDTO(
            id: id,
            name: name,
            country: country,
            historicalBackground: historicalBackground,
            backgroundGeneratedAt: backgroundGeneratedAt,
            visitDate: visitDate,
            sortIndex: sortIndex,
            createdAt: createdAt,
            tripId: trip?.id
        )
    }
}

extension Place {
    func toDTO() -> PlaceDTO {
        PlaceDTO(
            id: id,
            name: name,
            category: category,
            historicalBackground: historicalBackground,
            backgroundGeneratedAt: backgroundGeneratedAt,
            address: address,
            visitStatus: visitStatus,
            rating: rating,
            notes: notes,
            sortIndex: sortIndex,
            createdAt: createdAt,
            visitedAt: visitedAt,
            cityId: city?.id
        )
    }
}

extension Experience {
    func toDTO() -> ExperienceDTO {
        ExperienceDTO(
            id: id,
            title: title,
            type: type,
            aiIntroduction: aiIntroduction,
            introductionGeneratedAt: introductionGeneratedAt,
            userNotes: userNotes,
            imagePaths: imagePaths,
            occurredAt: occurredAt,
            createdAt: createdAt,
            flavorRating: flavorRating,
            priceRange: priceRange,
            tripId: trip?.id,
            cityId: city?.id,
            placeId: place?.id
        )
    }
}

struct RoomDTO: Codable {
    let id: UUID
    let name: String
    let iconName: String
    let colorHex: String
    let sortIndex: Int
    let createdAt: Date
    let updatedAt: Date
}

struct ItemDTO: Codable {
    let id: UUID
    let name: String
    let locationDescription: String
    let notes: String?
    let imagePath: String?
    let quantity: Int
    let lowStockThreshold: Int?
    let createdAt: Date
    let updatedAt: Date
    let lastUsedAt: Date?
    let roomId: UUID?
    let tagIds: [UUID]
}

struct TagDTO: Codable {
    let id: UUID
    let name: String
    let iconName: String
    let colorHex: String
    let createdAt: Date
}

struct ShoppingItemDTO: Codable {
    let id: UUID
    let name: String
    let category: String?
    let quantity: Int
    let isPurchased: Bool
    let priority: Int
    let createdAt: Date
    let purchasedAt: Date?
    let notes: String?
}

struct TripDTO: Codable {
    let id: UUID
    let name: String
    let startDate: Date
    let endDate: Date?
    let notes: String?
    let coverImagePath: String?
    let status: String
    let createdAt: Date
    let updatedAt: Date
}

struct CityDTO: Codable {
    let id: UUID
    let name: String
    let country: String?
    let historicalBackground: String?
    let backgroundGeneratedAt: Date?
    let visitDate: Date?
    let sortIndex: Int
    let createdAt: Date
    let tripId: UUID?
}

struct PlaceDTO: Codable {
    let id: UUID
    let name: String
    let category: String
    let historicalBackground: String?
    let backgroundGeneratedAt: Date?
    let address: String?
    let visitStatus: String
    let rating: Int?
    let notes: String?
    let sortIndex: Int
    let createdAt: Date
    let visitedAt: Date?
    let cityId: UUID?
}

struct ExperienceDTO: Codable {
    let id: UUID
    let title: String
    let type: String
    let aiIntroduction: String?
    let introductionGeneratedAt: Date?
    let userNotes: String?
    let imagePaths: [String]
    let occurredAt: Date
    let createdAt: Date
    let flavorRating: Int?
    let priceRange: String?
    let tripId: UUID?
    let cityId: UUID?
    let placeId: UUID?
}
