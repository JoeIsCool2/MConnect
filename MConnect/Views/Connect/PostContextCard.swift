//
//  PostContextCard.swift
//  MConnect
//

import SwiftUI

struct PostContextCard: View {
    let context: ChatPostContext
    var onViewPost: (() -> Void)?

    var body: some View {
        VStack(alignment: .leading, spacing: AppTheme.Spacing.sm) {
            Text(context.postType.uppercased())
                .font(AppTheme.eyebrow)
                .foregroundStyle(AppTheme.brandMaroon)

            Text(context.postTitle)
                .font(.headline.weight(.semibold))
                .foregroundStyle(.primary)
                .fixedSize(horizontal: false, vertical: true)

            Text(context.postSubtitle)
                .font(.subheadline)
                .foregroundStyle(.secondary)
                .fixedSize(horizontal: false, vertical: true)

            if let onViewPost {
                Button("View post", action: onViewPost)
                    .font(.subheadline.weight(.semibold))
                    .buttonStyle(.bordered)
                    .tint(AppTheme.brandMaroon)
            }
        }
        .padding(AppTheme.Spacing.md)
        .frame(maxWidth: .infinity, alignment: .leading)
        .background(Color(.secondarySystemBackground), in: RoundedRectangle(cornerRadius: AppTheme.Radius.md, style: .continuous))
        .overlay(
            RoundedRectangle(cornerRadius: AppTheme.Radius.md, style: .continuous)
                .strokeBorder(AppTheme.cardHairline, lineWidth: 1)
        )
    }
}
