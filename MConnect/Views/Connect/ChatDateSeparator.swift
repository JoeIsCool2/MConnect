//
//  ChatDateSeparator.swift
//  MConnect
//

import SwiftUI

struct ChatDateSeparator: View {
    let text: String

    var body: some View {
        HStack(spacing: AppTheme.Spacing.sm) {
            Rectangle()
                .fill(AppTheme.cardHairline)
                .frame(height: 1)
            Text(text.uppercased())
                .font(.caption2.weight(.semibold))
                .foregroundStyle(.secondary)
                .lineLimit(1)
            Rectangle()
                .fill(AppTheme.cardHairline)
                .frame(height: 1)
        }
        .padding(.vertical, AppTheme.Spacing.xs)
    }
}
