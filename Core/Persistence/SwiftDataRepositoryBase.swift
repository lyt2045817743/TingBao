import Foundation
import SwiftData

@ModelActor
actor SwiftDataRepositoryActor {
    func saveContext() throws {
        try modelContext.save()
    }
    
    func fetch<Entity: PersistentModel>(
        _ descriptor: FetchDescriptor<Entity>
    ) throws -> [Entity] {
        return try modelContext.fetch(descriptor)
    }
    
    func insert<Entity: PersistentModel>(_ entity: Entity) {
        modelContext.insert(entity)
    }
    
    func delete<Entity: PersistentModel>(_ entity: Entity) {
        modelContext.delete(entity)
    }
    
    func find<Entity: PersistentModel>(id: PersistentIdentifier) -> Entity? {
        return self[id, as: Entity.self]
    }
}

class SwiftDataRepositoryBase<Entity: PersistentModel> {
    let modelContext: ModelContext
    
    init(modelContext: ModelContext) {
        self.modelContext = modelContext
    }
    
    func save() throws {
        if modelContext.hasChanges {
            try modelContext.save()
        }
    }
    
    func insert(_ entity: Entity) {
        modelContext.insert(entity)
    }
    
    func delete(_ entity: Entity) {
        modelContext.delete(entity)
    }
    
    func all(
        sortBy: [SortDescriptor<Entity>] = []
    ) throws -> [Entity] {
        var descriptor = FetchDescriptor<Entity>()
        descriptor.sortBy = sortBy
        return try modelContext.fetch(descriptor)
    }
    
    func find(id: PersistentIdentifier) -> Entity? {
        return self.modelContext.model(for: id) as? Entity
    }
}
