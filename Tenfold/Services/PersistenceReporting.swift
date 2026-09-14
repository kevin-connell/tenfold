import OSLog
import SwiftData

extension ModelContext {
    private static let persistenceLogger = Logger(
        subsystem: "com.tenfold.app",
        category: "Persistence"
    )

    func fetchReporting<Model>(
        _ descriptor: FetchDescriptor<Model>
    ) -> [Model] where Model: PersistentModel {
        do {
            return try fetch(descriptor)
        } catch {
            Self.persistenceLogger.error("Fetch failed: \(error.localizedDescription, privacy: .public)")
            return []
        }
    }

    func saveReporting() {
        do {
            try save()
        } catch {
            Self.persistenceLogger.error("Save failed: \(error.localizedDescription, privacy: .public)")
        }
    }
}
