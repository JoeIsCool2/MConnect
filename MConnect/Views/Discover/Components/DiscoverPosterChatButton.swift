//
//  DiscoverPosterChatButton.swift
//  MConnect
//

import SwiftUI

/// Full-width CTA used on Discover rows/detail for DM with poster — keep outside `NavigationLink` so taps are not swallowed.
struct DiscoverPosterChatButton: View {
    let accent: Color
    let action: () -> Void

    var body: some View {
        Button(action: action) {
            Label("Chat", systemImage: "bubble.left.and.bubble.right.fill")
                .frame(maxWidth: .infinity)
        }
        .buttonStyle(.borderedProminent)
        .controlSize(.large)
        .tint(accent)
        .padding(.top, AppTheme.Spacing.sm)
        .accessibilityLabel("Message poster")
    }
}
