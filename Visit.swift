import Foundation
import SwiftData

enum VisitOutcome: String, CaseIterable, Identifiable {
    case orderPlaced = "Order placed"
    case followUp = "Follow up"
    case notInterested = "Not interested"
    case shopClosed = "Shop closed"
    var id: String { rawValue }
}

enum VisitSyncStatus: String {
    case pending, synced, failed
}

@Model
final class Visit {
    @Attribute(.unique) var id: UUID
    var shopName: String
    var outcome: String
    var note: String
    var photoData: Data?
    var createdAt: Date
    var syncStatus: String

    init(id: UUID = UUID(), shopName: String, outcome: String, note: String = "", photoData: Data? = nil, createdAt: Date = .now, syncStatus: VisitSyncStatus = .pending) {
        self.id = id
        self.shopName = shopName
        self.outcome = outcome
        self.note = note
        self.photoData = photoData
        self.createdAt = createdAt
        self.syncStatus = syncStatus.rawValue
    }
}
