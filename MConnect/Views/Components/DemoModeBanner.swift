//
//  DemoModeBanner.swift
//  MConnect
//

import SwiftUI

struct DemoModeBanner: View {
    @AppStorage("demoBannerDismissed") private var dismissed = false

    var body: some View {
        if dismissed {
            EmptyView()
        } else {
            HStack(spacing: AppTheme.Spacing.sm) {
                Image(systemName: "sparkles")
                    .font(.caption.weight(.bold))
                Text("Demo mode — data is local on this device")
                    .font(.caption.weight(.semibold))
                    .multilineTextAlignment(.leading)
                Spacer(minLength: 0)
                Button {
                    dismissed = true
                } label: {
                    Image(systemName: "xmark.circle.fill")
                        .font(.body.weight(.semibold))
                        .symbolRenderingMode(.hierarchical)
                        .foregroundStyle(.secondary)
                }
                .buttonStyle(.plain)
                .accessibilityLabel("Dismiss demo banner")
            }
            .padding(.horizontal, AppTheme.Spacing.md)
            .padding(.vertical, AppTheme.Spacing.xs)
            .background(AppTheme.accentFill(AppTheme.brandMaroon, strength: .subtle), in: Capsule())
            .foregroundStyle(AppTheme.brandMaroon)
            .frame(maxWidth: .infinity, alignment: .leading)
            .accessibilityElement(children: .combine)
        }
    }
}
