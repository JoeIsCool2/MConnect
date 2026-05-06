//
//  MeetupsListView.swift
//  MConnect
//

import SwiftUI

struct MeetupsListView: View {
    @Bindable var viewModel: MeetupsViewModel
    let segment: DiscoverSegment
    var onCompose: () -> Void

    private var accent: Color {
        AppTheme.categoryColor(for: segment)
    }

    private var featuredMeetups: [Meetup] {
        let now = Date()
        let weekEnd = now.addingTimeInterval(7 * 86400)
        return viewModel.filteredMeetups
            .filter { $0.date >= now && $0.date <= weekEnd }
            .sorted { $0.date < $1.date }
            .prefix(8)
            .map { $0 }
    }

    private var buckets: [(label: String, items: [Meetup])] {
        DiscoverDateGroup.buckets(viewModel.filteredMeetups) { $0.date }
    }

    var body: some View {
        Group {
            if viewModel.filteredMeetups.isEmpty && !viewModel.isLoading {
                EmptyStateView(
                    title: "No meetups yet",
                    message: "Plan a place and time to meet other students.",
                    systemImage: "mappin.and.ellipse",
                    accentTint: accent,
                    actionLabel: "Plan a meetup",
                    action: onCompose
                )
            } else {
                LazyVStack(spacing: AppTheme.Layout.sectionGap) {
                    DiscoverFeaturedCarousel(
                        eyebrow: "Highlights",
                        title: "This week",
                        accent: accent,
                        items: featuredMeetups
                    ) { meetup in
                        NavigationLink {
                            MeetupDetailView(meetup: meetup)
                        } label: {
                            DiscoverMeetupFeaturedCard(meetup: meetup)
                        }
                        .buttonStyle(.plain)
                    }

                    ForEach(Array(buckets.enumerated()), id: \.offset) { _, bucket in
                        bucketSection(bucket)
                    }
                }
                .padding(.bottom, AppTheme.Layout.scrollBottomInset)
            }
        }
    }

    @ViewBuilder
    private func bucketSection(_ bucket: (label: String, items: [Meetup])) -> some View {
        VStack(alignment: .leading, spacing: AppTheme.Layout.headerToContent) {
            Text(bucket.label)
                .font(.caption.weight(.semibold).smallCaps())
                .foregroundStyle(.secondary)
                .padding(.horizontal, AppTheme.screenPadding)

            LazyVStack(spacing: AppTheme.Spacing.md) {
                ForEach(bucket.items) { meetup in
                    NavigationLink {
                        MeetupDetailView(meetup: meetup)
                    } label: {
                        MeetupRowView(meetup: meetup)
                    }
                    .buttonStyle(.plain)
                }
            }
            .padding(.horizontal, AppTheme.screenPadding)
        }
    }
}
