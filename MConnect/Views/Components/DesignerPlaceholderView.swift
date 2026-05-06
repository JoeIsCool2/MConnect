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

    /// Light tints (e.g. white on maroon hero) need a dark subtle fill so the box is visible.
    private func resolvedFillColor(for tint: Color) -> Color {
        if isLightTint(tint) {
            return Color.black.opacity(0.06)
        }
        return tint.opacity(0.08)
    }

    private func resolvedStrokeTint(for tint: Color) -> Color {
        isLightTint(tint) ? Color.white.opacity(0.55) : tint.opacity(0.5)
    }

    private func resolvedTextColor(for tint: Color) -> Color {
        isLightTint(tint) ? Color.white.opacity(0.96) : tint.opacity(0.92)
    }

    private func isLightTint(_ color: Color) -> Bool {
        let ui = UIColor(color)
        var r: CGFloat = 0, g: CGFloat = 0, b: CGFloat = 0, a: CGFloat = 0
        ui.getRed(&r, green: &g, blue: &b, alpha: &a)
        let lum = 0.2126 * r + 0.7152 * g + 0.0722 * b
        return lum > 0.82 && a > 0.5
    }
}
