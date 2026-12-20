import Foundation
import Testing
@testable import WordFramework

struct StudyStoreTests {
    private let word = Word(word: "l’amico", definition: "friend", example: "Ecco l’amico.", translation: "Here’s the friend.")

    @Test func appAndWidgetShareStartAndReviewsAcrossLaunches() throws {
        let folder = FileManager.default.temporaryDirectory.appendingPathComponent(UUID().uuidString)
        try FileManager.default.createDirectory(at: folder, withIntermediateDirectories: true)
        defer { try? FileManager.default.removeItem(at: folder) }
        let widget = StudyStore(directory: folder)
        let app = StudyStore(directory: folder)
        let initial = widget.load()
        #expect(app.load() == initial)
        let plan = try #require(app.rate(word, remembered: false, at: .now))
        #expect(widget.load() == plan)
        let updated = try #require(app.setFrequency(.everyTwoHours, at: .now, in: [word]))
        #expect(widget.load() == updated)
        #expect(widget.load().frequency == .everyTwoHours)
        #expect(StudyStore(directory: folder).load().nextReview(for: word) != nil)
    }

    @Test func displayFallbackNeverReplacesReviewsWhenStorageRecovers() throws {
        let folder = FileManager.default.temporaryDirectory.appendingPathComponent(UUID().uuidString)
        try FileManager.default.createDirectory(at: folder, withIntermediateDirectories: true)
        defer { try? FileManager.default.removeItem(at: folder) }
        let store = StudyStore(directory: folder)
        let original = try #require(store.rate(word, remembered: true, at: .now))
        let file = try #require(FileManager.default.contentsOfDirectory(
            at: folder, includingPropertiesForKeys: nil).first)
        let saved = try Data(contentsOf: file)
        try Data().write(to: file)
        #expect(store.load().nextReview(for: word) == nil)
        try saved.write(to: file)
        let other = Word(word: "oggi", definition: "today", example: "Oggi.", translation: "Today.")
        let recovered = try #require(store.rate(other, remembered: false, at: .now))
        #expect(recovered.nextReview(for: word) == original.nextReview(for: word))
        #expect(recovered.nextReview(for: other) != nil)
    }

    @Test func corruptDataIsPreservedAndWriteFailureIsReported() throws {
        let folder = FileManager.default.temporaryDirectory.appendingPathComponent(UUID().uuidString)
        try FileManager.default.createDirectory(at: folder, withIntermediateDirectories: true)
        defer { try? FileManager.default.removeItem(at: folder) }
        let store = StudyStore(directory: folder)
        _ = store.load()
        let contents = try FileManager.default.contentsOfDirectory(at: folder, includingPropertiesForKeys: nil)
        let file = try #require(contents.first)
        let corrupt = Data("partial".utf8)
        try corrupt.write(to: file)
        _ = store.load()
        #expect(store.rate(word, remembered: true, at: .now) == nil)
        #expect(store.setFrequency(.daily, at: .now, in: [word]) == nil)
        #expect(try Data(contentsOf: file) == corrupt)
        #expect(StudyStore(directory: nil).rate(word, remembered: true, at: .now) == nil)
    }

    @Test func timelineStartsImmediatelyAndCrossesDaylightSavingTime() throws {
        var calendar = Calendar(identifier: .gregorian)
        calendar.timeZone = try #require(TimeZone(identifier: "America/New_York"))
        for (month, day) in [(3, 9), (11, 2)] {
            let start = try #require(calendar.date(from: DateComponents(
                year: 2025, month: month, day: day, hour: 0, minute: 42)))
            let plan = StudyPlan(start: start, frequency: .hourlyReview)
            let dates = plan.timelineDates(from: start, calendar: calendar)
            #expect(dates.count == 49)
            #expect(dates.first == start)
            #expect(dates[1].timeIntervalSince(start) == 18 * 60)
            #expect(dates.dropFirst().allSatisfy { calendar.component(.minute, from: $0) == 0 })
            #expect(zip(dates, dates.dropFirst()).allSatisfy { $1 > $0 })
        }
    }

    @Test func incompleteOrDuplicateDecksAreRejected() throws {
        let bad = Word(word: "  ", definition: "friend", example: "Ecco.", translation: "Here.")
        for deck in [[], [word, word], [bad]] {
            let data = try JSONEncoder().encode(deck)
            #expect(throws: CocoaError.self) { try WordManager.decode(data) }
        }
        let data = try JSONEncoder().encode([word])
        #expect(try WordManager.decode(data) == [word])
    }
}
