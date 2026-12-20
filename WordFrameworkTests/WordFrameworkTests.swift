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

    @Test func dailyIsDefaultAndPracticeNeverReplacesTheFeaturedWord() {
        let start = date(0, 23, 57)
        var plan = StudyPlan(start: start)
        #expect(plan.frequency == .daily)
        #expect(plan.word(at: start, in: deck, calendar: utc) == deck[0])
        #expect(plan.word(at: start, in: [], calendar: utc) == nil)
        plan.rate(deck[0], remembered: false, at: start, calendar: utc)
        #expect(plan.nextReview(for: deck[0], calendar: utc) == date(1, 0))
        plan.rate(deck[1], remembered: true, at: date(1, 6), calendar: utc)
        for hour in 0..<24 {
            #expect(plan.word(at: date(1, hour, 59), in: deck, calendar: utc) == deck[1])
        }
        let cycle = (0..<deck.count).compactMap { plan.word(at: date($0, 0), in: deck, calendar: utc) }
        #expect(cycle == deck)
        #expect(plan.word(at: date(deck.count, 0), in: deck, calendar: utc) == deck[0])
    }

    @Test func changingFrequencyKeepsTheWordAndResumesAtTheNextBoundary() throws {
        var plan = StudyPlan(start: date(0, 12))
        let now = date(4, 11, 45)
        #expect(plan.word(at: now, in: deck, calendar: utc) == deck[4])
        plan.setFrequency(.everyTwoHours, at: now, in: deck, calendar: utc)
        #expect(plan.word(at: now, in: deck, calendar: utc) == deck[4])
        #expect(plan.word(at: date(4, 12), in: deck, calendar: utc) == deck[5])
        #expect(plan.word(at: date(4, 13, 59), in: deck, calendar: utc) == deck[5])
        plan.setFrequency(.daily, at: date(4, 14, 15), in: deck, calendar: utc)
        let restored = try JSONDecoder().decode(StudyPlan.self, from: JSONEncoder().encode(plan))
        #expect(restored.word(at: date(4, 23, 59), in: deck, calendar: utc) == deck[6])
        #expect(restored.word(at: date(5, 0), in: deck, calendar: utc) == deck[7])
    }

    @Test func fixedTimelinesAdvanceOneWordPerLocalSlot() {
        let now = date(0, 11, 41)
        for frequency in WordFrequency.allCases where frequency != .hourlyReview {
            let plan = StudyPlan(start: now, frequency: frequency)
            let dates = plan.timelineDates(from: now, calendar: utc)
            #expect(dates.first == now)
            #expect(dates[1] == (frequency == .daily ? date(1, 0) : date(0, 12)))
            for (index, boundary) in dates.dropFirst().enumerated() {
                #expect(utc.component(.hour, from: boundary) % frequency.rawValue == 0)
                #expect(plan.word(at: boundary.addingTimeInterval(-1), in: deck, calendar: utc) == deck[index])
                #expect(plan.word(at: boundary, in: deck, calendar: utc) == deck[index + 1])
            }
        }
    }

    @Test func dailyAndTwoHourTimelinesFollowBothClockChanges() throws {
        var local = utc
        local.timeZone = try #require(TimeZone(identifier: "America/New_York"))
        for (month, day) in [(3, 9), (11, 2)] {
            let start = try #require(local.date(from: DateComponents(
                year: 2025, month: month, day: day, hour: 0)))
            let daily = StudyPlan(start: start)
            let dates = daily.timelineDates(from: start, calendar: local)
            #expect(dates.count == 8)
            #expect(dates[1].timeIntervalSince(start) == (month == 3 ? 23.0 : 25.0) * 3_600)
            #expect(dates.allSatisfy { local.startOfDay(for: $0) == $0 })
            let faster = StudyPlan(start: start, frequency: .everyTwoHours)
            let slots = faster.timelineDates(from: start, calendar: local)
            #expect(slots[12] == dates[1])
            for plan in [daily, faster] {
                for (index, boundary) in plan.timelineDates(from: start, calendar: local).enumerated() {
                    #expect(plan.word(at: boundary, in: deck, calendar: local) == deck[index])
                }
            }
        }
    }

    @Test func legacyPlansKeepRatingsAndStartOnDaily() throws {
        let data = Data(#"{"start":0,"ratings":{"word-0":{"hour":0,"streak":1}}}"#.utf8)
        let plan = try JSONDecoder().decode(StudyPlan.self, from: data)
        let tomorrow = Date(timeIntervalSinceReferenceDate: 86_400)
        #expect(plan.frequency == .daily)
        #expect(plan.nextReview(for: deck[0], calendar: utc) == tomorrow)
        #expect(plan.word(at: tomorrow, in: deck, calendar: utc) == deck[1])
    }

    @Test func passiveRepetitionsAreSpacedAndDoNotRecordProgress() {
        let plan = StudyPlan(start: date(0, 6), frequency: .hourlyReview)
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
        let plan = StudyPlan(start: date(0, hour, 35), frequency: .hourlyReview)
        #expect(plan.word(at: date(0, hour, 35), in: deck, calendar: utc) == deck[0])
        #expect(plan.word(at: date(0, hour, 59), in: deck, calendar: utc) == deck[0])

        let firstDay = hour >= 21 ? 1 : 0
        #expect(Set(daytimeWords(plan, day: firstDay)) == Set(deck[0..<3]))
        #expect(plan.word(at: date(firstDay + 1, 5, 59), in: deck, calendar: utc) != deck[3])
        #expect(plan.word(at: date(firstDay + 1, 6), in: deck, calendar: utc) == deck[3])
    }

    @Test func smallAndExhaustedDecksWrap() {
        let plan = StudyPlan(start: date(0, 6), frequency: .hourlyReview)
        #expect(plan.word(at: date(0, 6), in: [], calendar: utc) == nil)
        #expect(plan.word(at: date(365, 12), in: [deck[0]], calendar: utc) == deck[0])
        #expect(plan.word(at: date(20, 6), in: deck, calendar: utc) == deck[0])
        let pair = Array(deck.prefix(2))
        let rotation = (6...9).compactMap { plan.word(at: date(15, $0), in: pair, calendar: utc) }
        #expect(rotation == [deck[1], deck[0], deck[1], deck[0]])
    }

    @Test func successfulRecallsRequireSpacingAndAgainResetsProgress() {
        var plan = StudyPlan(start: date(0, 6), frequency: .hourlyReview)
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
        var plan = StudyPlan(start: date(0, 6), frequency: .hourlyReview)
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
        var plan = StudyPlan(start: date(0, 6), frequency: .hourlyReview)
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
        var plan = StudyPlan(start: start, frequency: .hourlyReview)
        let tomorrow = start.addingTimeInterval(23 * 3_600)
        #expect(plan.word(at: tomorrow, in: deck, calendar: local) == deck[3])
        plan.rate(deck[0], remembered: true, at: start, calendar: local)
        #expect(plan.nextReview(for: deck[0], calendar: local) == tomorrow)
    }

    @Test func aRetrySurvivesTravelAcrossFractionalTimeZones() throws {
        var local = utc
        local.timeZone = try #require(TimeZone(identifier: "Asia/Kolkata"))
        var plan = StudyPlan(start: date(0, 6), frequency: .hourlyReview)
        plan.rate(deck[50], remembered: false, at: date(0, 6, 15), calendar: utc)
        #expect(plan.word(at: date(0, 6, 30), in: deck, calendar: local) != deck[50])
        #expect(plan.word(at: date(0, 7, 30), in: deck, calendar: local) == deck[50])
    }
}
