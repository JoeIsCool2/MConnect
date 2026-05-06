//
//  EventDetailView.swift
//  MConnect
//

import SwiftUI

struct EventDetailView: View {
    let event: Event

    @Environment(\.openURL) private var openURL

    private let brand = AppTheme.brandMaroon

    private var dateTimeLine: String {
        event.date.formatted(.dateTime.weekday(.wide).month(.abbreviated).day().hour().minute())
    }

    private var mapsQuery: String {
        if let venue = event.venue?.trimmingCharacters(in: .whitespacesAndNewlines), !venue.isEmpty {
            return "\(venue) — \(event.campus.rawValue)"
        }
        return event.campus.rawValue
    }

    var body: some View {
        ScrollView {
            VStack(spacing: AppTheme.Layout.sectionGap) {
                BrandHero(
                    eyebrow: "ALL-STUDENT EVENT",
                    title: event.title,
                    subtitle: dateTimeLine,
                    category: nil,
                    backgroundImageAsset: nil,
                    minHeight: 220,
                    slotDescription: nil
                )
                .padding(.horizontal, AppTheme.screenPadding)

                DetailContentCard {
                    VStack(alignment: .leading, spacing: AppTheme.Spacing.md) {
                        KeyValueRow(systemImage: "clock.fill", label: "Date & time", value: dateTimeLine, tint: brand)
                        KeyValueRow(
                            systemImage: "mappin.and.ellipse",
                            label: "Campus",
                            value: event.campus.rawValue,
                            tint: brand
                        )

                        if let venue = event.venue?.trimmingCharacters(in: .whitespacesAndNewlines), !venue.isEmpty {
                            KeyValueRow(systemImage: "building.2.fill", label: "Venue", value: venue, tint: brand)
                        }

                        if let audience = event.audience?.trimmingCharacters(in: .whitespacesAndNewlines), !audience.isEmpty {
                            KeyValueRow(systemImage: "person.3.fill", label: "Who it’s for", value: audience, tint: brand)
                        }

                        Divider()
                            .padding(.vertical, AppTheme.Spacing.xs)

                        Text("About")
                            .font(.subheadline.weight(.semibold))
                            .foregroundStyle(.secondary)

                        Text(event.description)
                            .font(.body)
                            .foregroundStyle(.primary)
                            .fixedSize(horizontal: false, vertical: true)

                        Button {
                            let encoded = mapsQuery.addingPercentEncoding(withAllowedCharacters: .urlQueryAllowed) ?? ""
                            if let url = URL(string: "https://maps.apple.com/?q=\(encoded)") {
                                openURL(url)
                            }
                        } label: {
                            Label("Open in Maps", systemImage: "map.fill")
                                .frame(maxWidth: .infinity)
                        }
                        .buttonStyle(.bordered)
                        .tint(brand)
                        .padding(.top, AppTheme.Spacing.md)
                    }
                }
                .padding(.horizontal, AppTheme.screenPadding)
                .padding(.bottom, AppTheme.Layout.scrollBottomInset)
            }
        }
        .background(Color(.systemGroupedBackground))
        .navigationTitle("Event")
        .navigationBarTitleDisplayMode(.inline)
        .toolbarBackground(.visible, for: .navigationBar)
    }
}
