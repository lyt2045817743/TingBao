import Foundation
import SwiftData

protocol TripRepository: Sendable {
    func allTrips() async throws -> [Trip]
    func trip(id: UUID) async throws -> Trip?
    func save(_ trip: Trip) async throws
    func delete(_ trip: Trip) async throws
}

@ModelActor
actor SwiftDataTripRepository: TripRepository {
    func allTrips() async throws -> [Trip] {
        let descriptor = FetchDescriptor<Trip>(
            sortBy: [SortDescriptor(\.startDate, order: .reverse)]
        )
        return try modelContext.fetch(descriptor)
    }
    
    func trip(id: UUID) async throws -> Trip? {
        let descriptor = FetchDescriptor<Trip>(
            predicate: #Predicate { $0.id == id }
        )
        return try modelContext.fetch(descriptor).first
    }
    
    func save(_ trip: Trip) async throws {
        trip.updatedAt = Date()
        if trip.modelContext == nil {
            modelContext.insert(trip)
        }
        try modelContext.save()
    }
    
    func delete(_ trip: Trip) async throws {
        modelContext.delete(trip)
        try modelContext.save()
    }
}

protocol CityRepository: Sendable {
    func allCities() async throws -> [City]
    func cities(in trip: Trip) async throws -> [City]
    func city(name: String, in trip: Trip?) async throws -> City?
    func save(_ city: City) async throws
    func delete(_ city: City) async throws
}

@ModelActor
actor SwiftDataCityRepository: CityRepository {
    func allCities() async throws -> [City] {
        let descriptor = FetchDescriptor<City>(
            sortBy: [SortDescriptor(\.name)]
        )
        return try modelContext.fetch(descriptor)
    }
    
    func cities(in trip: Trip) async throws -> [City] {
        let tripId = trip.id
        let descriptor = FetchDescriptor<City>(
            predicate: #Predicate { $0.trip?.id == tripId },
            sortBy: [SortDescriptor(\.sortIndex), SortDescriptor(\.name)]
        )
        return try modelContext.fetch(descriptor)
    }
    
    func city(name: String, in trip: Trip?) async throws -> City? {
        let tripId = trip?.id
        if let tripId = tripId {
            let descriptor = FetchDescriptor<City>(
                predicate: #Predicate { $0.name == name && $0.trip?.id == tripId }
            )
            return try modelContext.fetch(descriptor).first
        } else {
            let descriptor = FetchDescriptor<City>(
                predicate: #Predicate { $0.name == name && $0.trip == nil }
            )
            return try modelContext.fetch(descriptor).first
        }
    }
    
    func save(_ city: City) async throws {
        if city.modelContext == nil {
            modelContext.insert(city)
        }
        try modelContext.save()
    }
    
    func delete(_ city: City) async throws {
        modelContext.delete(city)
        try modelContext.save()
    }
}

protocol ExperienceRepository: Sendable {
    func allExperiences() async throws -> [Experience]
    func experiences(in trip: Trip) async throws -> [Experience]
    func recentExperiences(limit: Int) async throws -> [Experience]
    func save(_ experience: Experience) async throws
    func delete(_ experience: Experience) async throws
}

@ModelActor
actor SwiftDataExperienceRepository: ExperienceRepository {
    func allExperiences() async throws -> [Experience] {
        let descriptor = FetchDescriptor<Experience>(
            sortBy: [SortDescriptor(\.occurredAt, order: .reverse)]
        )
        return try modelContext.fetch(descriptor)
    }
    
    func experiences(in trip: Trip) async throws -> [Experience] {
        let tripId = trip.id
        let descriptor = FetchDescriptor<Experience>(
            predicate: #Predicate { $0.trip?.id == tripId },
            sortBy: [SortDescriptor(\.occurredAt, order: .reverse)]
        )
        return try modelContext.fetch(descriptor)
    }
    
    func recentExperiences(limit: Int) async throws -> [Experience] {
        var descriptor = FetchDescriptor<Experience>(
            sortBy: [SortDescriptor(\.occurredAt, order: .reverse)]
        )
        descriptor.fetchLimit = limit
        return try modelContext.fetch(descriptor)
    }
    
    func save(_ experience: Experience) async throws {
        if experience.modelContext == nil {
            modelContext.insert(experience)
        }
        try modelContext.save()
    }
    
    func delete(_ experience: Experience) async throws {
        modelContext.delete(experience)
        try modelContext.save()
    }
}
