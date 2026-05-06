//
//  DateGroup.swift
//  MConnect
//

import Foundation

enum DiscoverDateGroup {
    /// Buckets by calendar week / month boundaries; newest first within each bucket.
    static func buckets<T>(_ items: [T], dateKey: @escaping (T) -> Date) -> [(label: String, items: [T])] {
        let cal = Calendar.current
        let now = Date()
        guard let startOfWeek = cal.date(from: cal.dateComponents([.yearForWeekOfYear, .weekOfYear], from: now)),
              let startOfMonth = cal.date(from: cal.dateComponents([.year, .month], from: now))
        else {
            return items.isEmpty ? [] : [("All", items)]
        }

        var thisWeek: [T] = []
        var earlierMonth: [T] = []
        var older: [T] = []

        for item in items {
            let d = dateKey(item)
            if d >= startOfWeek {
                thisWeek.append(item)
            } else if d >= startOfMonth {
                earlierMonth.append(item)
            } else {
                older.append(item)
            }
        }

        let sortNewest: ([T]) -> [T] = { bucket in
            bucket.sorted { dateKey($0) > dateKey($1) }
        }

        var result: [(String, [T])] = []
        if !thisWeek.isEmpty { result.append(("This week", sortNewest(thisWeek))) }
        if !earlierMonth.isEmpty { result.append(("Earlier this month", sortNewest(earlierMonth))) }
        if !older.isEmpty { result.append(("Older", sortNewest(older))) }
        return result
    }
}
