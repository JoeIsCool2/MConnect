//
//  BrandHero.swift
//  MConnect
//

import SwiftUI
import UIKit

struct BrandHero: View {
    var eyebrow: String?
    var title: String
    var subtitle: String?
    var category: DiscoverSegment?
    var backgroundImageAsset: String?
    var textOnGradient: Color = .white
    var minHeight: CGFloat = 200
    var slotDescription: String?
    var slotHeight: CGFloat = 120
    
    private var usesImageBackground: Bool {
        backgroundImageAsset != nil
    }

    var body: some View {
        ZStack {
            backgroundLayer

            VStack(spacing: 0) {
                Spacer(minLength: 0)
                textBlock
                    .frame(maxWidth: .infinity, alignment: .leading)
                    .padding(.horizontal, AppTheme.Spacing.xl)
                    .padding(.vertical, AppTheme.Spacing.lg)
                    .background {
                        if usesImageBackground {
                            LinearGradient(
                                colors: [.black.opacity(0), .black.opacity(0.55)],
                                startPoint: .top,
                                endPoint: .bottom
                            )
                        }
                    }
            }
        }
        .frame(maxWidth: .infinity, minHeight: minHeight)
        .clipShape(RoundedRectangle(cornerRadius: AppTheme.Radius.lg, style: .continuous))
        .shadow(color: AppTheme.elevatedSurfaceShadow, radius: 18, y: 10)
    }

    @ViewBuilder
    private var backgroundLayer: some View {
        if let backgroundImageAsset, let image = UIImage(named: backgroundImageAsset) {
            Color.clear
                .overlay {
                    Image(uiImage: image)
                        .resizable()
                        .scaledToFill()
                }
                .clipped()
        } else if let category {
            AppTheme.categoryGradient(for: category)
        } else {
            AppTheme.brandHeroGradient
        }
    }

    private var textBlock: some View {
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
                .minimumScaleFactor(0.7)
                .fixedSize(horizontal: false, vertical: true)
            if let subtitle, !subtitle.isEmpty {
                Text(subtitle)
                    .font(.subheadline.weight(.medium))
                    .foregroundStyle(textOnGradient.opacity(0.95))
                    .lineLimit(2)
                    .minimumScaleFactor(0.85)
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
    }
}
