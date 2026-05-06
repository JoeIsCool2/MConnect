//
//  ProjectRowView.swift
//  MConnect
//

import SwiftUI

struct ProjectRowView: View {
    let project: CompletedProject

    private var accent: Color { AppTheme.projectsColor }

    private var hasShowcaseImage: Bool {
        guard let s = project.imageURL, !s.isEmpty, URL(string: s) != nil else { return false }
        return true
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
                Group {
                    if let imageURL = project.imageURL, let url = URL(string: imageURL) {
                        AsyncImage(url: url) { phase in
                            switch phase {
                            case .success(let image):
                                image
                                    .resizable()
                                    .scaledToFill()
                            default:
                                Color(.tertiarySystemFill)
                                    .overlay { ProgressView() }
                            }
                        }
                    }
                }
                .frame(maxWidth: .infinity)
                .aspectRatio(16 / 9, contentMode: .fill)
                .clipped()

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
                .padding(AppTheme.Spacing.md)
            }
        }
    }

    private var compactCard: some View {
        CategoryAccentCard(segment: .projects) {
            HStack(alignment: .top, spacing: AppTheme.Spacing.md) {
                thumbnail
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
            .padding(AppTheme.Spacing.md)
        }
    }

    @ViewBuilder private var thumbnail: some View {
        Group {
            if let imageURL = project.imageURL, let url = URL(string: imageURL) {
                AsyncImage(url: url) { phase in
                    switch phase {
                    case .success(let image):
                        image.resizable().scaledToFill()
                    default:
                        Color(.tertiarySystemFill)
                            .overlay { ProgressView() }
                    }
                }
            } else {
                DesignerPlaceholderView(
                    slotDescription: "project thumbnail",
                    minHeight: 96,
                    tint: AppTheme.projectsColor
                )
            }
        }
        .frame(width: 96, height: 96)
        .clipShape(RoundedRectangle(cornerRadius: AppTheme.Radius.sm, style: .continuous))
    }
}
