//
//  TeammateRowView.swift
//  MConnect
//

import SwiftUI

struct TeammateRowView: View {
    let request: TeammateRequest

    private var accent: Color { AppTheme.teammatesColor }

    var body: some View {
        CategoryAccentCard(segment: .teammates) {
            VStack(alignment: .leading, spacing: AppTheme.Spacing.md) {
                HStack(alignment: .top, spacing: AppTheme.Spacing.sm) {
                    Image(systemName: CategoryStyle.systemImage(for: .teammates))
                        .font(.subheadline.weight(.semibold))
                        .foregroundStyle(accent)
                    Text(request.title)
                        .font(.headline.weight(.semibold))
                        .foregroundStyle(.primary)
                        .lineLimit(2)
                        .minimumScaleFactor(0.9)
                        .frame(maxWidth: .infinity, alignment: .leading)
                }

                Text(RelativeDateFormatting.postedPhrase(request.postedAt))
                    .font(.caption)
                    .foregroundStyle(Color.secondary.opacity(0.9))

                WrappingHStack(horizontalSpacing: AppTheme.Spacing.sm, verticalSpacing: AppTheme.Spacing.sm) {
                    MetadataPill(text: request.programTag.rawValue, systemImage: "graduationcap.fill", tint: accent)
                    if let deadline = request.deadline {
                        MetadataPill(
                            text: RelativeDateFormatting.duePhrase(deadline),
                            systemImage: "flag.fill",
                            tint: accent
                        )
                    }
                }

                Text(request.neededSkills.prefix(3).joined(separator: ", "))
                    .font(.caption)
                    .foregroundStyle(.tertiary)
                    .lineLimit(1)
                    .truncationMode(.tail)
            }
            .padding(AppTheme.Spacing.md)
        }
    }
}
