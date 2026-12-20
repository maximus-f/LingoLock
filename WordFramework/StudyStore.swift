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
        // If the phone hasn't been unlocked since reboot, the deck still works.
        // This display fallback must never be written back over the saved plan.
        guard let file, let plan = try? loadOrCreate(file) else { return StudyPlan(start: Date()) }
        return plan
    }

    public func rate(_ word: Word, remembered: Bool, at date: Date) -> StudyPlan? {
        update { $0.rate(word, remembered: remembered, at: date) }
    }

    public func setFrequency(_ frequency: WordFrequency, at date: Date, in words: [Word]) -> StudyPlan? {
        update { $0.setFrequency(frequency, at: date, in: words) }
    }

    private func update(_ change: (inout StudyPlan) -> Void) -> StudyPlan? {
        guard let file else { return nil }
        do {
            var plan = try loadOrCreate(file)
            change(&plan)
            try JSONEncoder().encode(plan).write(to: file, options: [
                .atomic, .completeFileProtectionUntilFirstUserAuthentication
            ])
            return plan
        } catch {
            return nil
        }
    }

    private func loadOrCreate(_ file: URL) throws -> StudyPlan {
        do {
            return try read(file)
        } catch CocoaError.fileReadNoSuchFile {
            // Either process may be the first to start. Never replace the other's plan.
            let fresh = StudyPlan(start: Date())
            do {
                try JSONEncoder().encode(fresh).write(to: file, options: [
                    .withoutOverwriting, .completeFileProtectionUntilFirstUserAuthentication
                ])
                return fresh
            } catch CocoaError.fileWriteFileExists {
                return try read(file)
            }
        }
    }

    private func read(_ file: URL) throws -> StudyPlan {
        try JSONDecoder().decode(StudyPlan.self, from: Data(contentsOf: file))
    }
}
