import Foundation

/// 독서 기록 날짜들로부터 연속 독서일(streak)을 계산하는 유틸.
enum StreakCalculator {

    /// 오늘 기준 현재 연속 독서일.
    /// 오늘 또는 어제 기록이 있어야 streak가 유지되며, 하루라도 비면 0/끊김.
    static func currentStreak(from dates: [Date], calendar: Calendar = .current, now: Date = Date()) -> Int {
        let days = uniqueDays(from: dates, calendar: calendar)
        guard !days.isEmpty else { return 0 }

        let today = calendar.startOfDay(for: now)
        guard let yesterday = calendar.date(byAdding: .day, value: -1, to: today) else { return 0 }

        // 가장 최근 기록이 오늘도 어제도 아니면 streak 끊김.
        guard let latest = days.first, latest == today || latest == yesterday else { return 0 }

        var streak = 0
        var cursor = latest
        let daySet = Set(days)
        while daySet.contains(cursor) {
            streak += 1
            guard let prev = calendar.date(byAdding: .day, value: -1, to: cursor) else { break }
            cursor = prev
        }
        return streak
    }

    /// 전체 기록 중 가장 길었던 연속 독서일.
    static func longestStreak(from dates: [Date], calendar: Calendar = .current) -> Int {
        let days = uniqueDays(from: dates, calendar: calendar).reversed().map { $0 } // 오래된 → 최신
        guard !days.isEmpty else { return 0 }

        var longest = 1
        var run = 1
        for i in 1..<days.count {
            if let next = calendar.date(byAdding: .day, value: 1, to: days[i - 1]), next == days[i] {
                run += 1
            } else {
                run = 1
            }
            longest = max(longest, run)
        }
        return longest
    }

    /// 날짜들을 "일(day)" 단위로 중복 제거하고 최신순으로 정렬.
    private static func uniqueDays(from dates: [Date], calendar: Calendar) -> [Date] {
        let startOfDays = dates.map { calendar.startOfDay(for: $0) }
        return Array(Set(startOfDays)).sorted(by: >)
    }
}
