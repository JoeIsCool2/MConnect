//
//  ProjectRowView.swift
//  MConnect
//

import SwiftUI

struct ProjectRowView: View {
    let project: CompletedProject
    private var accent: Color { AppTheme.projectsColor }

    private var hasShowcaseImage: Bool {
        if let d = project.imageData, !d.isEmpty { return true }
        if let s = project.imageURL, !s.isEmpty, let url = URL(string: s) {
            return url.scheme == "http" || url.scheme == "https"
        }
        return false
    }

    var body: some View {
        if hasShowcaseImage {
            imageForwardCard
        } else {
            compactCard
        }
    }

    private var imageForwardCard: some View {
        CategoryAccentCard(segment: .projects) {
            VStack(alignment: .leading, spacing: 0) {
                NavigationLink {
                    ProjectDetailView(project: project)
                } label: {
                    VStack(alignment: .leading, spacing: 0) {
                        ZStack {
                            Color(.tertiarySystemFill)
                            ProjectImageView(imageData: project.imageData, imageURL: project.imageURL, contentMode: .fit) {
                                Image(systemName: "photo")
                                    .foregroundStyle(.secondary)
                            }
                        }
                        .frame(maxWidth: .infinity)
                        .frame(height: 176)
                        .clipped()

                        projectTextStack
                            .padding(AppTheme.Spacing.md)
                    }
                }
                .buttonStyle(.plain)

            }
        }
    }

    private var compactCard: some View {
        CategoryAccentCard(segment: .projects) {
            VStack(alignment: .leading, spacing: 0) {
                NavigationLink {
                    ProjectDetailView(project: project)
                } label: {
                    HStack(alignment: .top, spacing: AppTheme.Spacing.md) {
                        thumbnail
                        projectTextStack
                            .frame(maxWidth: .infinity, alignment: .leading)
                    }
                }
                .buttonStyle(.plain)

            }
            .padding(AppTheme.Spacing.md)
        }
    }

    private var projectTextStack: some View {
        VStack(alignment: .leading, spacing: AppTheme.Spacing.md) {
            HStack(alignment: .top, spacing: AppTheme.Spacing.sm) {
                Image(systemName: CategoryStyle.systemImage(for: .projects))
                    .font(.subheadline.weight(.semibold))
                    .foregroundStyle(accent)
                Text(project.title)
                    .font(.headline.weight(.semibold))
                    .foregroundStyle(.primary)
                    .lineLimit(2)
                    .minimumScaleFactor(0.9)
                    .frame(maxWidth: .infinity, alignment: .leading)
            }

            Text(project.toolsUsed.prefix(3).joined(separator: ", "))
                .font(.caption)
                .foregroundStyle(.secondary)
                .lineLimit(1)
                .truncationMode(.tail)

            WrappingHStack(horizontalSpacing: AppTheme.Spacing.sm, verticalSpacing: AppTheme.Spacing.sm) {
                MetadataPill(text: project.programTag.rawValue, systemImage: "graduationcap.fill", tint: accent)
                MetadataPill(
                    text: RelativeDateFormatting.compactRelative(project.postedAt),
                    systemImage: "calendar",
                    tint: accent
                )
            }
        }
        .frame(maxWidth: .infinity, alignment: .leading)
    }

    @ViewBuilder private var thumbnail: some View {
        ProjectImageView(imageData: project.imageData, imageURL: project.imageURL, contentMode: .fill) {
            DesignerPlaceholderView(
                slotDescription: "project thumbnail",
                minHeight: 96,
                tint: AppTheme.projectsColor
            )
        }
        .frame(width: 96, height: 96)
        .clipShape(RoundedRectangle(cornerRadius: AppTheme.Radius.sm, style: .continuous))
    }
}
