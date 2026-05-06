//
//  JobRowView.swift
//  MConnect
//

import SwiftUI

struct JobRowView: View {
    let job: JobListing

    private var accent: Color { AppTheme.jobsColor }

    var body: some View {
        CategoryAccentCard(segment: .jobs) {
            VStack(alignment: .leading, spacing: AppTheme.Spacing.md) {
                HStack(alignment: .top, spacing: AppTheme.Spacing.sm) {
                    Image(systemName: CategoryStyle.systemImage(for: .jobs))
                        .font(.subheadline.weight(.semibold))
                        .foregroundStyle(accent)
                    Text(job.title)
                        .font(.headline.weight(.semibold))
                        .foregroundStyle(.primary)
                        .lineLimit(2)
                        .minimumScaleFactor(0.9)
                        .frame(maxWidth: .infinity, alignment: .leading)
                }

                Text("\(job.role) · \(job.company)")
                    .font(.subheadline)
                    .foregroundStyle(.secondary)
                    .lineLimit(1)
                    .truncationMode(.tail)

                footerLine

                WrappingHStack(horizontalSpacing: AppTheme.Spacing.sm, verticalSpacing: AppTheme.Spacing.sm) {
                    MetadataPill(text: job.programTag.rawValue, systemImage: "graduationcap.fill", tint: accent)
                    MetadataPill(text: job.location, systemImage: "mappin.and.ellipse", tint: accent)
                }
            }
            .padding(AppTheme.Spacing.md)
        }
    }

    private var footerLine: some View {
        let posted = RelativeDateFormatting.postedPhrase(job.postedAt)
        return HStack(spacing: 0) {
            Text(posted)
                .foregroundStyle(Color.secondary.opacity(0.9))
            if let deadline = job.deadline {
                let u = DeadlineUrgency.urgency(for: deadline)
                Text(" · ")
                    .foregroundStyle(Color.secondary.opacity(0.9))
                Text(RelativeDateFormatting.duePhrase(deadline))
                    .foregroundStyle(u.foregroundStyle)
                    .fontWeight(u == .urgent ? .bold : .medium)
            }
        }
        .font(.caption)
    }
}
