import Foundation
import SwiftData
import SwiftUI

@MainActor
@Observable
final class HomeViewModel {
    var searchQuery: String = ""
    var selectedRoom: Room?
    var error: AppError?
    
    func filterItems(_ items: [Item]) -> [Item] {
        var filtered = items
        if let room = selectedRoom {
            filtered = filtered.filter { $0.room?.id == room.id }
        }
        if !searchQuery.isEmpty {
            let q = searchQuery.lowercased()
            filtered = filtered.filter {
                $0.name.lowercased().contains(q) ||
                $0.locationDescription.lowercased().contains(q) ||
                ($0.notes?.lowercased().contains(q) ?? false)
            }
        }
        return filtered
    }
    
    func groupItemsByRoom(_ items: [Item]) -> [(Room?, [Item])] {
        let grouped = Dictionary(grouping: items) { $0.room }
        return grouped.sorted { lhs, rhs in
            (lhs.key?.sortIndex ?? Int.max) < (rhs.key?.sortIndex ?? Int.max)
        }
    }
}
