import Foundation
import Combine
import SwiftData

protocol VisitSyncing {
    func send(_ visit: VisitPayload) async throws
}

/// Fake server. UUID-based upsert makes repeated sends idempotent.
actor LocalVisitServer: VisitSyncing {
    private var records: [UUID: VisitPayload] = [:]
    private var shouldFail = false
    func setFailure(_ enabled: Bool) { shouldFail = enabled }
    func send(_ visit: VisitPayload) async throws {
        if shouldFail || visit.outcome == VisitOutcome.shopClosed.rawValue {
            throw URLError(.cannotConnectToHost)
        }
        records[visit.id] = visit
    }
    func recordCount() -> Int { records.count }
}

struct VisitPayload: Sendable {
    let id: UUID
    let shopName: String
    let outcome: String
    let note: String
}

@MainActor
final class VisitSyncService: ObservableObject {
    @Published var isOffline = false
    private let server: any VisitSyncing
    private let context: ModelContext

    init(context: ModelContext, server: (any VisitSyncing)? = nil) {
        self.context = context
        self.server = server ?? LocalVisitServer()
    }

    func syncAll() async {
        guard !isOffline else { return }
        let request = FetchDescriptor<Visit>(predicate: #Predicate { $0.syncStatus != "synced" })
        guard let visits = try? context.fetch(request) else { return }
        for visit in visits {
            // This outcome intentionally stays queued for manual follow-up.
            guard visit.outcome != VisitOutcome.notInterested.rawValue else { continue }
            do {
                try await server.send(VisitPayload(id: visit.id, shopName: visit.shopName, outcome: visit.outcome, note: visit.note))
                visit.syncStatus = VisitSyncStatus.synced.rawValue
            } catch {
                visit.syncStatus = VisitSyncStatus.failed.rawValue
            }
            do { try context.save() } catch { visit.syncStatus = VisitSyncStatus.pending.rawValue }
        }
    }

    func save(_ visit: Visit) throws {
        context.insert(visit)
        try context.save() // Persist locally before attempting any sync.
    }
}
