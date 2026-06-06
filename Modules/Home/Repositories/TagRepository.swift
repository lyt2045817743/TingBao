import Foundation
import SwiftData

protocol TagRepository: Sendable {
    func allTags() async throws -> [Tag]
    func tag(name: String) async throws -> Tag?
    func save(_ tag: Tag) async throws
    func delete(_ tag: Tag) async throws
    func initializeDefaultTags() async throws
}

@ModelActor
actor SwiftDataTagRepository: TagRepository {
    func allTags() async throws -> [Tag] {
        let descriptor = FetchDescriptor<Tag>(
            sortBy: [SortDescriptor(\.name)]
        )
        return try modelContext.fetch(descriptor)
    }
    
    func tag(name: String) async throws -> Tag? {
        let descriptor = FetchDescriptor<Tag>(
            predicate: #Predicate { $0.name == name }
        )
        return try modelContext.fetch(descriptor).first
    }
    
    func save(_ tag: Tag) async throws {
        if tag.modelContext == nil {
            modelContext.insert(tag)
        }
        try modelContext.save()
    }
    
    func delete(_ tag: Tag) async throws {
        modelContext.delete(tag)
        try modelContext.save()
    }
    
    func initializeDefaultTags() async throws {
        let existing = try await allTags()
        guard existing.isEmpty else { return }
        
        for defaultTag in Tag.defaultTags {
            let tag = Tag(
                name: defaultTag.name,
                iconName: defaultTag.icon,
                colorHex: defaultTag.color
            )
            modelContext.insert(tag)
        }
        try modelContext.save()
    }
}
