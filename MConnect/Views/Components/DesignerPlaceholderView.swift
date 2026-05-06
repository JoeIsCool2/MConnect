//
//  DesignerPlaceholderView.swift
//  MConnect
//

import SwiftUI
import UIKit

struct DesignerPlaceholderView: View {
    var slotDescription: String
    var minHeight: CGFloat = 120
    var tint: Color = AppTheme.brandMaroon

    var body: some View {
        let fill = resolvedFillColor(for: tint)
        let strokeTint = resolvedStrokeTint(for: tint)
        let textColor = resolvedTextColor(for: tint)

        ZStack {
            RoundedRectangle(cornerRadius: AppTheme.Radius.md, style: .continuous)
                .fill(fill)
            RoundedRectangle(cornerRadius: AppTheme.Radius.md, style: .continuous)
                .strokeBorder(style: StrokeStyle(lineWidth: 1.5, dash: [6, 4]))
                .foregroundStyle(strokeTint)
            Text("Digital design needed here — \(slotDescription)")
                .font(.footnote.weight(.medium))
                .multilineTextAlignment(.center)
                .foregroundStyle(textColor)
                .lineLimit(2)
                .minimumScaleFactor(0.85)
                .padding(.horizontal, AppTheme.Spacing.md)
        }
        .frame(maxWidth: .infinity, minHeight: minHeight)
        .accessibilityLabel("Designer placeholder: \(slotDescription)")
    }

    /// Light tints (e.g. white on maroon hero): subtle contrasting wash; slightly stronger in dark mode.
    private func resolvedFillColor(for tint: Color) -> Color {
        if isLightTint(tint) {
            return Color(
                UIColor { trait in
                    trait.userInterfaceStyle == .dark
                        ? UIColor.white.withAlphaComponent(0.13)
                        : UIColor.black.withAlphaComponent(0.07)
                }
            )
        }
        return AppTheme.accentFill(tint, strength: .subtle)
    }

    private func resolvedStrokeTint(for tint: Color) -> Color {
        if isLightTint(tint) {
            return Color.white.opacity(0.58)
        }
        return Color(
            UIColor { trait in
                UIColor(tint).withAlphaComponent(trait.userInterfaceStyle == .dark ? 0.50 : 0.42)
            }
        )
    }

    /// On neutral cards use primary text; on vibrant heroes keep high-contrast light text.
    private func resolvedTextColor(for tint: Color) -> Color {
        isLightTint(tint) ? Color.white.opacity(0.97) : Color.primary
    }

    private func isLightTint(_ color: Color) -> Bool {
        let ui = UIColor(color)
        var r: CGFloat = 0, g: CGFloat = 0, b: CGFloat = 0, a: CGFloat = 0
        ui.getRed(&r, green: &g, blue: &b, alpha: &a)
        let lum = 0.2126 * r + 0.7152 * g + 0.0722 * b
        return lum > 0.82 && a > 0.5
    }
}
