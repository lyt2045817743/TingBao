import Foundation
import SwiftData

protocol Repository: Sendable {
    associatedtype Entity: PersistentModel
    
    func save() async throws
    func delete(_ entity: Entity) async throws
}

protocol ReadableRepository: Repository {
    func all() async throws -> [Entity]
    func find(id: PersistentIdentifier) async throws -> Entity?
}

protocol SearchableRepository: ReadableRepository {
    associatedtype Query
    func search(_ query: Query) async throws -> [Entity]
}
