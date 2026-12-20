import Foundation

extension StudyPlan {
    /// Keep at least two days of entries ready in case iOS delays a reload.
    public func timelineDates(from now: Date, calendar: Calendar = .current) -> [Date] {
        var dates = [now]
        var cursor = now
        let hours = frequency.rawValue
        let component: Calendar.Component = frequency == .daily ? .day : .hour
        let count = max(7, 48 / hours)
        while dates.count <= count {
            guard let end = calendar.dateInterval(of: component, for: cursor)?.end, end > cursor else { break }
            // At a spring clock change a slot may start at 03:00 instead of
            // 02:00. Compare slots rather than matching a specific hour.
            if frequency == .daily || frequency == .hourlyReview
                || calendar.component(.hour, from: end) / hours != calendar.component(.hour, from: cursor) / hours {
                dates.append(end)
            }
            cursor = end
        }
        return dates
    }
}
