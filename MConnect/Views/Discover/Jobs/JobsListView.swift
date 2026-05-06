//
//  JobsListView.swift
//  MConnect
//

import SwiftUI

struct JobsListView: View {
    @Bindable var viewModel: JobsViewModel
    let segment: DiscoverSegment
    var onCompose: () -> Void

    private var accent: Color {
        AppTheme.categoryColor(for: segment)
    }

    private var featuredJobs: [JobListing] {
        let weekEnd = Date().addingTimeInterval(7 * 86400)
        let now = Date()
        return viewModel.filteredJobs
            .filter {
                guard let d = $0.deadline else { return false }
                return d >= now && d <= weekEnd
            }
            .sorted {
                ($0.deadline ?? .distantFuture) < ($1.deadline ?? .distantFuture)
            }
            .prefix(8)
            .map { $0 }
    }

    private var buckets: [(label: String, items: [JobListing])] {
        DiscoverDateGroup.buckets(viewModel.filteredJobs) { $0.postedAt }
    }

    var body: some View {
        Group {
            if viewModel.filteredJobs.isEmpty && !viewModel.isLoading {
                EmptyStateView(
                    title: "No shared openings yet",
                    message: "Post a role you found, can’t take, or that fits another program—so classmates can apply.",
                    systemImage: "briefcase",
                    accentTint: accent,
                    actionLabel: "Share an opening",
                    action: onCompose
                )
            } else {
                LazyVStack(spacing: AppTheme.Layout.sectionGap) {
                    DiscoverFeaturedCarousel(
                        eyebrow: "Highlights",
                        title: "Deadlines this week",
                        accent: accent,
                        items: featuredJobs
                    ) { job in
                        NavigationLink {
                            JobDetailView(job: job)
                        } label: {
                            DiscoverJobFeaturedCard(job: job)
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
    private func bucketSection(_ bucket: (label: String, items: [JobListing])) -> some View {
        VStack(alignment: .leading, spacing: AppTheme.Layout.headerToContent) {
            Text(bucket.label)
                .font(.caption.weight(.semibold).smallCaps())
                .foregroundStyle(.secondary)
                .padding(.horizontal, AppTheme.screenPadding)

            LazyVStack(spacing: AppTheme.Spacing.md) {
                ForEach(bucket.items) { job in
                    NavigationLink {
                        JobDetailView(job: job)
                    } label: {
                        JobRowView(job: job)
                    }
                    .buttonStyle(.plain)
                }
            }
            .padding(.horizontal, AppTheme.screenPadding)
        }
    }
}
