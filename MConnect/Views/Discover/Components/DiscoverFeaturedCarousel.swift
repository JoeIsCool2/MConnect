//
//  DiscoverFeaturedCarousel.swift
//  MConnect
//

import SwiftUI

struct DiscoverFeaturedCarousel<Item: Identifiable, Card: View>: View {
    let eyebrow: String
    let title: String
    let accent: Color
    let items: [Item]
    var cardWidth: CGFloat = 280
    @ViewBuilder var card: (Item) -> Card

    var body: some View {
        if items.isEmpty {
            EmptyView()
        } else {
            VStack(alignment: .leading, spacing: AppTheme.Layout.headerToContent) {
                VStack(alignment: .leading, spacing: AppTheme.Layout.headerEyebrowToTitle) {
                    Text(eyebrow.uppercased())
                        .font(AppTheme.eyebrow)
                        .foregroundStyle(accent)
                    Text(title)
                        .font(AppTheme.sectionTitle)
                        .foregroundStyle(.primary)
                }

                ScrollView(.horizontal, showsIndicators: false) {
                    HStack(spacing: AppTheme.Spacing.md) {
                        ForEach(items) { item in
                            card(item)
                                .frame(width: cardWidth)
                        }
                    }
                    .padding(.leading, AppTheme.screenPadding)
                    .padding(.trailing, AppTheme.screenPadding)
                }
                .padding(.horizontal, -AppTheme.screenPadding)
            }
            .padding(.horizontal, AppTheme.screenPadding)
        }
    }
}
