//
//  DiscoverHeroStrip.swift
//  MConnect
//

import SwiftUI

struct DiscoverHeroStrip: View {
    let segment: DiscoverSegment
    let totalCount: Int
    var highlightSubtitle: String?

    private var accent: Color {
        AppTheme.categoryColor(for: segment)
    }

    private var countTitle: String {
        let n = totalCount
        switch segment {
        case .jobs: return "\(n) opening\(n == 1 ? "" : "s") shared"
        case .projects: return "\(n) project\(n == 1 ? "" : "s")"
        case .teammates: return "\(n) request\(n == 1 ? "" : "s")"
        case .meetups: return "\(n) meetup\(n == 1 ? "" : "s")"
        }
    }

    var body: some View {
        HStack(alignment: .center, spacing: AppTheme.Spacing.md) {
            Image(systemName: CategoryStyle.systemImage(for: segment))
                .font(.system(size: 22, weight: .bold))
                .foregroundStyle(accent)
                .frame(width: 56, height: 56)
                .background(AppTheme.accentFill(accent, strength: .subtle), in: RoundedRectangle(cornerRadius: AppTheme.Radius.md, style: .continuous))

            VStack(alignment: .leading, spacing: AppTheme.Spacing.xs) {
                Text(segment.rawValue.uppercased())
                    .font(AppTheme.eyebrow)
                    .foregroundStyle(accent)
                Text(countTitle)
                    .font(.system(size: 28, weight: .bold, design: .rounded))
                    .foregroundStyle(.primary)
                    .monospacedDigit()
                    .minimumScaleFactor(0.8)
                    .lineLimit(1)
                if let highlightSubtitle, !highlightSubtitle.isEmpty {
                    Text(highlightSubtitle)
                        .font(.subheadline.weight(.medium))
                        .foregroundStyle(.secondary)
                        .lineLimit(2)
                }
            }
            .frame(maxWidth: .infinity, alignment: .leading)
        }
        .padding(.horizontal, AppTheme.Spacing.lg)
        .padding(.vertical, AppTheme.Spacing.md)
        .background(Color(.secondarySystemBackground), in: RoundedRectangle(cornerRadius: AppTheme.Radius.lg, style: .continuous))
        .overlay(
            RoundedRectangle(cornerRadius: AppTheme.Radius.lg, style: .continuous)
                .strokeBorder(AppTheme.cardHairline, lineWidth: 1)
        )
        .padding(.horizontal, AppTheme.screenPadding)
    }
}
