//
//  JobRowView.swift
//  MConnect
//

import SwiftUI

struct JobRowNavigationLabel: View {
    let job: JobListing

    private var accent: Color { AppTheme.jobsColor }

    var body: some View {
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
        .frame(maxWidth: .infinity, alignment: .leading)
    }

    private var footerLine: some View {
        let posted = RelativeDateFormatting.postedPhrase(job.postedAt)
        return HStack(spacing: 0) {
            Text(posted)
                .foregroundStyle(.secondary)
            if let deadline = job.deadline {
                let u = DeadlineUrgency.urgency(for: deadline)
                Text(" · ")
                    .foregroundStyle(.secondary)
                Text(RelativeDateFormatting.duePhrase(deadline))
                    .foregroundStyle(u.foregroundStyle)
                    .fontWeight(u == .urgent ? .bold : .medium)
            }
        }
        .font(.caption)
    }
}

struct JobRowView: View {
    let job: JobListing
    private var accent: Color { AppTheme.jobsColor }

    var body: some View {
        CategoryAccentCard(segment: .jobs) {
            VStack(alignment: .leading, spacing: 0) {
                NavigationLink {
                    JobDetailView(job: job)
                } label: {
                    JobRowNavigationLabel(job: job)
                }
                .buttonStyle(.plain)

            }
            .padding(AppTheme.Spacing.md)
        }
    }
}
