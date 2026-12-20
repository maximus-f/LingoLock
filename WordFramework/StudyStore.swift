import Foundation

/// The app is the only writer after initialization. The widget reads a snapshot
/// when it prepares a new timeline, including while the phone is locked.
public struct StudyStore: Sendable {
    public static let shared = StudyStore(directory: FileManager.default.containerURL(
        forSecurityApplicationGroupIdentifier: "group.me.perotin.LingoLock"
    ))

    private let file: URL?

    init(directory: URL?) {
        file = directory?.appendingPathComponent("study-plan-v1.json")
    }

    public func load() -> StudyPlan {
        let fresh = StudyPlan(start: Date())
        guard let file else { return fresh }
        do {
            return try read(file)
        } catch CocoaError.fileReadNoSuchFile {
            // Either process may be the first to start. Never replace the other's plan.
            do {
                try JSONEncoder().encode(fresh).write(to: file, options: [
                    .withoutOverwriting, .completeFileProtectionUntilFirstUserAuthentication
                ])
                return fresh
            } catch {
                return (try? read(file)) ?? fresh
            }
        } catch {
            return fresh
        }
    }

    @discardableResult
    public func save(_ plan: StudyPlan) -> Bool {
        guard let file else { return false }
        do {
            // Don't overwrite a damaged or temporarily inaccessible plan.
            _ = try read(file)
            try JSONEncoder().encode(plan).write(to: file, options: [
                .atomic, .completeFileProtectionUntilFirstUserAuthentication
            ])
            return true
        } catch {
            return false
        }
    }

    private func read(_ file: URL) throws -> StudyPlan {
        try JSONDecoder().decode(StudyPlan.self, from: Data(contentsOf: file))
    }
}
