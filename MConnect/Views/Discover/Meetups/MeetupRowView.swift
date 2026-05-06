//
//  MeetupRowView.swift
//  MConnect
//

import SwiftUI

struct MeetupRowView: View {
    let meetup: Meetup

    private var accent: Color { AppTheme.meetupsColor }

    var body: some View {
        CategoryAccentCard(segment: .meetups) {
            VStack(alignment: .leading, spacing: AppTheme.Spacing.md) {
                HStack(alignment: .top, spacing: AppTheme.Spacing.sm) {
                    Image(systemName: CategoryStyle.systemImage(for: .meetups))
                        .font(.subheadline.weight(.semibold))
                        .foregroundStyle(accent)
                    Text(meetup.title)
                        .font(.headline.weight(.semibold))
                        .foregroundStyle(.primary)
                        .lineLimit(2)
                        .minimumScaleFactor(0.9)
                        .frame(maxWidth: .infinity, alignment: .leading)
                }

                WrappingHStack(horizontalSpacing: AppTheme.Spacing.sm, verticalSpacing: AppTheme.Spacing.sm) {
                    MetadataPill(
                        text: meetup.date.formatted(date: .abbreviated, time: .shortened),
                        systemImage: "clock.fill",
                        tint: accent
                    )
                    MetadataPill(text: meetup.programTag.rawValue, systemImage: "graduationcap.fill", tint: accent)
                }

                Text(meetup.location)
                    .font(.caption)
                    .foregroundStyle(.secondary)
                    .lineLimit(2)

                Text(RelativeDateFormatting.postedPhrase(meetup.postedAt))
                    .font(.caption)
                    .foregroundStyle(.tertiary)
            }
            .padding(AppTheme.Spacing.md)
        }
    }
}
