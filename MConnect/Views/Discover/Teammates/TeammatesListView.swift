//
//  TeammatesListView.swift
//  MConnect
//

import SwiftUI

struct TeammatesListView: View {
    @Bindable var viewModel: TeammatesViewModel
    let segment: DiscoverSegment
    var onCompose: () -> Void

    private var accent: Color {
        AppTheme.categoryColor(for: segment)
    }

    private var featuredRequests: [TeammateRequest] {
        viewModel.filteredRequests
            .filter { $0.isOpen }
            .sorted {
                ($0.deadline ?? .distantFuture) < ($1.deadline ?? .distantFuture)
            }
            .prefix(8)
            .map { $0 }
    }

    private var buckets: [(label: String, items: [TeammateRequest])] {
        DiscoverDateGroup.buckets(viewModel.filteredRequests) { $0.postedAt }
    }

    var body: some View {
        Group {
            if viewModel.filteredRequests.isEmpty && !viewModel.isLoading {
                EmptyStateView(
                    title: "No teammate requests",
                    message: "Post what roles or skills you need for a project.",
                    systemImage: "person.3.sequence",
                    accentTint: accent,
                    actionLabel: "Post a request",
                    action: onCompose
                )
            } else {
                LazyVStack(spacing: AppTheme.Layout.sectionGap) {
                    DiscoverFeaturedCarousel(
                        eyebrow: "Highlights",
                        title: "Open now",
                        accent: accent,
                        items: featuredRequests
                    ) { request in
                        NavigationLink {
                            TeammateDetailView(request: request)
                        } label: {
                            DiscoverTeammateFeaturedCard(request: request)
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
    private func bucketSection(_ bucket: (label: String, items: [TeammateRequest])) -> some View {
        VStack(alignment: .leading, spacing: AppTheme.Layout.headerToContent) {
            Text(bucket.label)
                .font(.caption.weight(.semibold).smallCaps())
                .foregroundStyle(.secondary)
                .padding(.horizontal, AppTheme.screenPadding)

            LazyVStack(spacing: AppTheme.Spacing.md) {
                ForEach(bucket.items) { request in
                    NavigationLink {
                        TeammateDetailView(request: request)
                    } label: {
                        TeammateRowView(request: request)
                    }
                    .buttonStyle(.plain)
                }
            }
            .padding(.horizontal, AppTheme.screenPadding)
        }
    }
}
