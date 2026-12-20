import Foundation

/// The app and widget can independently ask about any hour, including hours
/// in a future timeline. Only explicit feedback changes a learner's progress.
public struct StudyPlan: Codable, Equatable, Sendable {
    private static let newWordsPerDay = 3
    private static let revisitDays = [0, 1, 3, 7, 15]
    private static let recallIntervals = [1, 3, 7, 15, 30]

    private struct Rating: Codable, Equatable, Sendable {
        let hour: Date
        let streak: Int
    }

    private let start: Date
    private var ratings: [String: Rating] = [:]

    public init(start: Date) {
        self.start = start
    }

    public func word(at date: Date, in words: [Word], calendar: Calendar = .current) -> Word? {
        guard !words.isEmpty else { return nil }

        let day = studyDay(at: date, calendar: calendar)
        let hour = calendar.component(.hour, from: date)
        let firstHour = day == 0 ? calendar.component(.hour, from: start) : 6
        let slot = (hour - firstHour + 24) % 24

        // Prioritize a review in its due hour. When several fall together,
        // prefer an "Again" retry and keep the others in the rotation.
        let hourStart = calendar.dateInterval(of: .hour, for: date)?.start ?? date
        var due: [Word] = []
        var dueNow: Word?
        var resting: Set<String> = []
        for word in words where ratings[word.id] != nil {
            guard let review = nextReview(for: word, calendar: calendar) else { continue }
            if review > hourStart {
                resting.insert(word.id)
            } else {
                due.append(word)
                // Travel between time zones with fractional offsets can put
                // an existing review between local hourly boundaries.
                if hourStart.timeIntervalSince(review) < 3_600 {
                    if ratings[word.id]?.streak == 0 { return word }
                    if dueNow == nil { dueNow = word }
                }
            }
        }
        if let dueNow { return dueNow }

        // Interleave today's three words with those introduced 1, 3, 7 and
        // 15 days ago. Wrap the deck and deduplicate overlapping cohorts.
        var rotation: [Word] = []
        var excluded = resting
        for index in 0..<Self.newWordsPerDay {
            for age in Self.revisitDays where age <= day {
                let position = (day - age) * Self.newWordsPerDay + index
                let word = words[position % words.count]
                if excluded.insert(word.id).inserted { rotation.append(word) }
            }
        }

        // Reserve up to three extra hours for overdue cards. A large practice
        // backlog shouldn't crowd new words out of the waking day.
        let reviewSlots = [5, 11, 17]
        for (index, slot) in reviewSlots.prefix(due.count).enumerated() {
            let word = due[(day * reviewSlots.count + index) % due.count]
            if excluded.insert(word.id).inserted {
                rotation.insert(word, at: min(slot, rotation.count))
            }
        }

        if rotation.isEmpty {
            // If every card is resting, keep the widget useful as a passive
            // display. Showing a word never counts as a successful review.
            let available = words.filter { !resting.contains($0.id) }
            rotation = available.isEmpty ? words : available
        }
        return rotation[slot % rotation.count]
    }

    public mutating func rate(
        _ word: Word, remembered: Bool, at date: Date, calendar: Calendar = .current
    ) {
        let streak = rating(for: word)?.streak ?? 0
        // Repeated taps before a scheduled recall don't demonstrate retention.
        if remembered, streak > 0, let due = nextReview(for: word, calendar: calendar), date < due {
            return
        }
        let hour = calendar.dateInterval(of: .hour, for: date)?.start ?? date
        let nextStreak = remembered ? min(streak + 1, Self.recallIntervals.count) : 0
        ratings[word.id] = Rating(hour: hour, streak: nextStreak)
    }

    /// The earliest scheduled recall after explicit feedback. Passive cards
    /// have no recorded due date because we can't tell whether they were seen.
    public func nextReview(for word: Word, calendar: Calendar = .current) -> Date? {
        guard let rating = rating(for: word) else { return nil }
        if rating.streak == 0 {
            return calendar.date(byAdding: .hour, value: 1, to: rating.hour)
        }
        let days = Self.recallIntervals[rating.streak - 1]
        return calendar.date(byAdding: .day, value: days, to: rating.hour)
    }

    public func isLearned(_ word: Word) -> Bool {
        (rating(for: word)?.streak ?? 0) >= 3
    }

    private func rating(for word: Word) -> Rating? {
        // Treat an unknown persisted level as unrated, including when
        // opening a plan written by a version with more review intervals.
        guard let rating = ratings[word.id],
              (0...Self.recallIntervals.count).contains(rating.streak) else { return nil }
        return rating
    }

    private func studyDay(at date: Date, calendar: Calendar) -> Int {
        // Count calendar days rather than 24-hour spans across DST. The day
        // changes at 6 a.m. A late install previews tomorrow's first cohort.
        let elapsed = calendar.dateComponents(
            [.day], from: calendar.startOfDay(for: start), to: calendar.startOfDay(for: date)
        ).day ?? 0
        let overnight = calendar.component(.hour, from: date) < 6
        let lateInstall = calendar.component(.hour, from: start) >= 21
        return max(0, elapsed - (overnight ? 1 : 0) - (lateInstall ? 1 : 0))
    }
}
