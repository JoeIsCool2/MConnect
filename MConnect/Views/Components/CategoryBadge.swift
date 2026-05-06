//
//  CategoryBadge.swift
//  MConnect
//

import SwiftUI

struct CategoryBadge: View {
    let segment: DiscoverSegment

    var body: some View {
        HStack(spacing: 6) {
            Image(systemName: CategoryStyle.systemImage(for: segment))
                .font(.caption.weight(.semibold))
            Text(CategoryStyle.label(for: segment))
                .font(.caption.weight(.semibold))
        }
        .padding(.horizontal, 10)
        .padding(.vertical, 5)
        .background(AppTheme.accentFill(CategoryStyle.color(for: segment), strength: .standard), in: Capsule())
        .foregroundStyle(CategoryStyle.color(for: segment))
    }
}

struct MetadataPill: View {
    let text: String
    var systemImage: String?
    var tint: Color = AppTheme.brandMaroon

    private var displayText: String {
        AppTheme.truncatedPillText(text)
    }

    var body: some View {
        HStack(spacing: AppTheme.Spacing.xs) {
            if let systemImage {
                Image(systemName: systemImage)
                    .font(.caption2.weight(.semibold))
            }
            Text(displayText)
                .font(.caption2.weight(.semibold))
                .lineLimit(1)
                .truncationMode(.tail)
                .minimumScaleFactor(0.9)
        }
        .padding(.horizontal, 10)
        .padding(.vertical, 5)
        .background(AppTheme.accentFill(tint, strength: .standard), in: Capsule())
        .foregroundStyle(tint)
    }
}
