//
//  CategoryStyle.swift
//  MConnect
//

import SwiftUI

enum CategoryStyle {
    static func color(for segment: DiscoverSegment) -> Color {
        AppTheme.categoryColor(for: segment)
    }

    static func systemImage(for segment: DiscoverSegment) -> String {
        switch segment {
        case .jobs: "briefcase.fill"
        case .projects: "folder.badge.gearshape"
        case .teammates: "person.3.fill"
        case .meetups: "mappin.and.ellipse"
        }
    }

    static func label(for segment: DiscoverSegment) -> String {
        segment.rawValue
    }
}
