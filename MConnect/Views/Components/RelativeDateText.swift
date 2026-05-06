//
//  RelativeDateText.swift
//  MConnect
//

import SwiftUI

enum DeadlineUrgency {
    case normal
    case soon
    case urgent

    /// Relative to `now`: urgent under 3 days, soon within 7 days (deadlines only).
    static func urgency(for deadline: Date, relativeTo now: Date = Date()) -> DeadlineUrgency {
        let days = deadline.timeIntervalSince(now) / 86400
        if days < 0 { return .normal }
        if days < 3 { return .urgent }
        if days <= 7 { return .soon }
        return .normal
    }

    var foregroundStyle: Color {
        switch self {
        case .normal: Color.secondary
        case .soon: AppTheme.soon
        case .urgent: AppTheme.urgent
        }
    }
}

enum RelativeDateFormatting {
    private static let shortRelative: RelativeDateTimeFormatter = {
        let f = RelativeDateTimeFormatter()
        f.unitsStyle = .abbreviated
        return f
    }()

    static func postedPhrase(_ date: Date, relativeTo now: Date = Date()) -> String {
        "Posted \(shortRelative.localizedString(for: date, relativeTo: now))"
    }

    static func duePhrase(_ deadline: Date, relativeTo now: Date = Date()) -> String {
        "Due \(shortRelative.localizedString(for: deadline, relativeTo: now))"
    }

    /// Short string for compact pills (e.g. "3 days ago").
    static func compactRelative(_ date: Date, relativeTo now: Date = Date()) -> String {
        shortRelative.localizedString(for: date, relativeTo: now)
    }
}
