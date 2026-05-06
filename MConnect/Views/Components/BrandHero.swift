//
//  BrandHero.swift
//  MConnect
//

import SwiftUI

struct BrandHero: View {
    var eyebrow: String?
    var title: String
    var subtitle: String?
    var category: DiscoverSegment?
    var textOnGradient: Color = .white
    var minHeight: CGFloat = 200
    var slotDescription: String?
    var slotHeight: CGFloat = 120

    var body: some View {
        ZStack(alignment: .bottomLeading) {
            Group {
                if let category {
                    AppTheme.categoryGradient(for: category)
                } else {
                    AppTheme.brandHeroGradient
                }
            }

            VStack(alignment: .leading, spacing: AppTheme.Spacing.sm) {
                if let eyebrow, !eyebrow.isEmpty {
                    Text(eyebrow.uppercased())
                        .font(AppTheme.eyebrow)
                        .foregroundStyle(textOnGradient.opacity(0.92))
                }
                Text(title)
                    .font(AppTheme.displayTitle)
                    .foregroundStyle(textOnGradient)
                    .lineLimit(2)
                    .minimumScaleFactor(0.85)
                    .fixedSize(horizontal: false, vertical: true)
                if let subtitle, !subtitle.isEmpty {
                    Text(subtitle)
                        .font(.subheadline.weight(.medium))
                        .foregroundStyle(textOnGradient.opacity(0.95))
                        .lineLimit(3)
                        .minimumScaleFactor(0.9)
                        .fixedSize(horizontal: false, vertical: true)
                }

                if let slotDescription {
                    DesignerPlaceholderView(
                        slotDescription: slotDescription,
                        minHeight: slotHeight,
                        tint: textOnGradient
                    )
                }
            }
            .padding(AppTheme.Spacing.xl)
        }
        .frame(maxWidth: .infinity, minHeight: minHeight)
        .clipShape(RoundedRectangle(cornerRadius: AppTheme.Radius.lg, style: .continuous))
        .shadow(color: Color.black.opacity(0.09), radius: 18, y: 10)
    }
}
