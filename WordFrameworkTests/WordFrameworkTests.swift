import Foundation
import Testing
import WordFramework

struct StudyPlanTests {
    private let deck = (0..<60).map {
        Word(word: "word-\($0)", definition: "meaning", example: "sentence", translation: "translation")
    }
    private let utc: Calendar = {
        var calendar = Calendar(identifier: .gregorian)
        calendar.timeZone = .gmt
        return calendar
    }()

    private func date(_ day: Int, _ hour: Int, _ minute: Int = 0) -> Date {
        utc.date(from: DateComponents(year: 2025, month: 1, day: 1 + day, hour: hour, minute: minute))!
    }

    private func daytimeWords(_ plan: StudyPlan, day: Int) -> [Word] {
        (6...23).compactMap { plan.word(at: date(day, $0), in: deck, calendar: utc) }
    }

    @Test func passiveRepetitionsAreSpacedAndDoNotRecordProgress() {
        let plan = StudyPlan(start: date(0, 6))
        let appearances = (0...16).filter { daytimeWords(plan, day: $0).contains(deck[0]) }

        #expect(appearances == [0, 1, 3, 7, 15])
        #expect(Set(daytimeWords(plan, day: 0)) == Set(deck[0..<3]))
        #expect(Set(daytimeWords(plan, day: 1)) == Set(deck[0..<6]))
        #expect(Set(daytimeWords(plan, day: 15).prefix(15)).count == 15)
        #expect(plan.nextReview(for: deck[0], calendar: utc) == nil)
        #expect(!plan.isLearned(deck[0]))
    }

    @Test(arguments: [1, 5, 6, 14, 20, 21, 23])
    func firstHourStartsWithTheFirstWordRegardlessOfLaunchTime(hour: Int) {
        let plan = StudyPlan(start: date(0, hour, 35))
        #expect(plan.word(at: date(0, hour, 35), in: deck, calendar: utc) == deck[0])
        #expect(plan.word(at: date(0, hour, 59), in: deck, calendar: utc) == deck[0])

        let firstDay = hour >= 21 ? 1 : 0
        #expect(Set(daytimeWords(plan, day: firstDay)) == Set(deck[0..<3]))
        #expect(plan.word(at: date(firstDay + 1, 5, 59), in: deck, calendar: utc) != deck[3])
        #expect(plan.word(at: date(firstDay + 1, 6), in: deck, calendar: utc) == deck[3])
    }

    @Test func smallAndExhaustedDecksWrap() {
        let plan = StudyPlan(start: date(0, 6))
        #expect(plan.word(at: date(0, 6), in: [], calendar: utc) == nil)
        #expect(plan.word(at: date(365, 12), in: [deck[0]], calendar: utc) == deck[0])
        #expect(plan.word(at: date(20, 6), in: deck, calendar: utc) == deck[0])
        let pair = Array(deck.prefix(2))
        let rotation = (6...9).compactMap { plan.word(at: date(15, $0), in: pair, calendar: utc) }
        #expect(rotation == [deck[1], deck[0], deck[1], deck[0]])
    }

    @Test func successfulRecallsRequireSpacingAndAgainResetsProgress() {
        var plan = StudyPlan(start: date(0, 6))
        let word = deck[0]
        var day = 0
        for (index, interval) in [1, 3, 7, 15, 30, 30].enumerated() {
            plan.rate(word, remembered: true, at: date(day, 8, 37), calendar: utc)
            plan.rate(word, remembered: true, at: date(day, 8, 49), calendar: utc)
            day += interval
            #expect(plan.nextReview(for: word, calendar: utc) == date(day, 8))
            #expect(plan.isLearned(word) == (index >= 2))
            #expect(plan.word(at: date(day, 8), in: deck, calendar: utc) == word)
        }

        plan.rate(word, remembered: false, at: date(day, 8, 49), calendar: utc)
        #expect(!plan.isLearned(word))
        #expect(plan.nextReview(for: word, calendar: utc) == date(day, 9))
        #expect(plan.word(at: date(day, 8, 55), in: deck, calendar: utc) != word)
        #expect(plan.word(at: date(day, 9), in: deck, calendar: utc) == word)
    }

    @Test func retriesWinTiesAndBacklogsLeaveRoomForNewWords() {
        var plan = StudyPlan(start: date(0, 6))
        for word in deck.prefix(40) {
            plan.rate(word, remembered: true, at: date(0, 7), calendar: utc)
        }
        plan.rate(deck[50], remembered: false, at: date(1, 6), calendar: utc)
        #expect(plan.word(at: date(1, 7), in: deck, calendar: utc) == deck[50])

        let today = Set(daytimeWords(plan, day: 15))
        #expect(Set(deck[45..<48]).isSubset(of: today))
        #expect(!today.isDisjoint(with: deck[0..<40]))
    }

    @Test func aFullyRatedDeckKeepsDisplayingWithoutChangingThePlan() throws {
        var plan = StudyPlan(start: date(0, 6))
        for word in deck {
            plan.rate(word, remembered: true, at: date(0, 6), calendar: utc)
        }
        let data = try JSONEncoder().encode(plan)
        let restored = try JSONDecoder().decode(StudyPlan.self, from: data)
        #expect(plan == restored)
        #expect(restored.word(at: date(0, 8), in: deck, calendar: utc) != nil)
        #expect(daytimeWords(plan, day: 1) == daytimeWords(restored, day: 1))
    }

    @Test func unknownSavedLevelsCanBeRatedAgain() throws {
        let data = Data(#"{"start":0,"ratings":{"word-0":{"hour":0,"streak":99}}}"#.utf8)
        var plan = try JSONDecoder().decode(StudyPlan.self, from: data)
        #expect(plan.nextReview(for: deck[0], calendar: utc) == nil)
        #expect(!plan.isLearned(deck[0]))
        plan.rate(deck[0], remembered: true, at: date(0, 7), calendar: utc)
        #expect(plan.nextReview(for: deck[0], calendar: utc) == date(1, 7))
    }

    @Test func daylightSavingPreservesWallClockDays() throws {
        var local = utc
        local.timeZone = try #require(TimeZone(identifier: "America/New_York"))
        let start = try #require(local.date(from: DateComponents(year: 2025, month: 3, day: 8, hour: 6)))
        var plan = StudyPlan(start: start)
        let tomorrow = start.addingTimeInterval(23 * 3_600)
        #expect(plan.word(at: tomorrow, in: deck, calendar: local) == deck[3])
        plan.rate(deck[0], remembered: true, at: start, calendar: local)
        #expect(plan.nextReview(for: deck[0], calendar: local) == tomorrow)
    }

    @Test func aRetrySurvivesTravelAcrossFractionalTimeZones() throws {
        var local = utc
        local.timeZone = try #require(TimeZone(identifier: "Asia/Kolkata"))
        var plan = StudyPlan(start: date(0, 6))
        plan.rate(deck[50], remembered: false, at: date(0, 6, 15), calendar: utc)
        #expect(plan.word(at: date(0, 6, 30), in: deck, calendar: local) != deck[50])
        #expect(plan.word(at: date(0, 7, 30), in: deck, calendar: local) == deck[50])
    }
}
