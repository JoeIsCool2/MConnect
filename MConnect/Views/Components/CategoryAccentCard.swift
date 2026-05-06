//
//  CategoryAccentCard.swift
//  MConnect
//

import SwiftUI

struct CategoryAccentCard<Content: View>: View {
    let segment: DiscoverSegment
    @ViewBuilder var content: () -> Content

    var body: some View {
        HStack(alignment: .top, spacing: 0) {
            Rectangle()
                .fill(CategoryStyle.color(for: segment))
                .frame(width: 4)
            content()
                .frame(maxWidth: .infinity, alignment: .leading)
        }
        .background(Color(.secondarySystemBackground), in: RoundedRectangle(cornerRadius: AppTheme.Radius.md, style: .continuous))
        .overlay(
            RoundedRectangle(cornerRadius: AppTheme.Radius.md, style: .continuous)
                .strokeBorder(AppTheme.cardHairline, lineWidth: 1)
        )
    }
}

struct CategoryIconChip: View {
    let segment: DiscoverSegment

    var body: some View {
        Image(systemName: CategoryStyle.systemImage(for: segment))
            .font(.system(size: 16, weight: .bold))
            .foregroundStyle(CategoryStyle.color(for: segment))
            .frame(width: 40, height: 40)
            .background(AppTheme.accentFill(CategoryStyle.color(for: segment), strength: .standard), in: RoundedRectangle(cornerRadius: AppTheme.Radius.sm, style: .continuous))
    }
}
