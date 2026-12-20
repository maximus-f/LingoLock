import Foundation

extension StudyPlan {
    /// Start immediately, then change at local hour boundaries. The first
    /// hour can be short when a widget is installed just before the hour.
    public static func timelineDates(from now: Date, calendar: Calendar = .current) -> [Date] {
        var dates = [now]
        var cursor = now
        for _ in 0..<48 {
            guard let end = calendar.dateInterval(of: .hour, for: cursor)?.end, end > cursor else { break }
            dates.append(end)
            cursor = end
        }
        return dates
    }
}
