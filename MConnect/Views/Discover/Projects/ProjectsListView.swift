//
//  ProjectsListView.swift
//  MConnect
//

import SwiftUI

struct ProjectsListView: View {
    @Bindable var viewModel: ProjectsViewModel
    let segment: DiscoverSegment
    var onCompose: () -> Void

    private var accent: Color {
        AppTheme.categoryColor(for: segment)
    }

    private var featuredProjects: [CompletedProject] {
        viewModel.filteredProjects
            .filter { ($0.imageURL ?? "").isEmpty == false }
            .sorted { $0.postedAt > $1.postedAt }
            .prefix(8)
            .map { $0 }
    }

    private var buckets: [(label: String, items: [CompletedProject])] {
        DiscoverDateGroup.buckets(viewModel.filteredProjects) { $0.postedAt }
    }

    var body: some View {
        Group {
            if viewModel.filteredProjects.isEmpty && !viewModel.isLoading {
                EmptyStateView(
                    title: "No projects yet",
                    message: "Share something you have completed and the tools you used.",
                    systemImage: "folder.badge.gear",
                    accentTint: accent,
                    actionLabel: "Share a project",
                    action: onCompose
                )
            } else {
                LazyVStack(spacing: AppTheme.Layout.sectionGap) {
                    DiscoverFeaturedCarousel(
                        eyebrow: "Highlights",
                        title: "Latest showcase",
                        accent: accent,
                        items: featuredProjects
                    ) { project in
                        NavigationLink {
                            ProjectDetailView(project: project)
                        } label: {
                            DiscoverProjectFeaturedCard(project: project)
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
    private func bucketSection(_ bucket: (label: String, items: [CompletedProject])) -> some View {
        VStack(alignment: .leading, spacing: AppTheme.Layout.headerToContent) {
            Text(bucket.label)
                .font(.caption.weight(.semibold).smallCaps())
                .foregroundStyle(.secondary)
                .padding(.horizontal, AppTheme.screenPadding)

            LazyVStack(spacing: AppTheme.Spacing.md) {
                ForEach(bucket.items) { project in
                    NavigationLink {
                        ProjectDetailView(project: project)
                    } label: {
                        ProjectRowView(project: project)
                    }
                    .buttonStyle(.plain)
                }
            }
            .padding(.horizontal, AppTheme.screenPadding)
        }
    }
}
