//
//  DetailContentCard.swift
//  MConnect
//

import SwiftUI

/// Groups detail metadata + description + actions with consistent padding and card chrome.
struct DetailContentCard<Content: View>: View {
    @ViewBuilder var content: () -> Content

    var body: some View {
        content()
            .padding(AppTheme.Spacing.lg)
            .frame(maxWidth: .infinity, alignment: .leading)
            .background(Color(.secondarySystemBackground), in: RoundedRectangle(cornerRadius: AppTheme.Radius.lg, style: .continuous))
            .overlay(
                RoundedRectangle(cornerRadius: AppTheme.Radius.lg, style: .continuous)
                    .strokeBorder(AppTheme.cardHairline, lineWidth: 1)
            )
    }
}
