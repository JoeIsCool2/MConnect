//
//  DiscoverFeaturedCards.swift
//  MConnect
//

import SwiftUI

struct DiscoverJobFeaturedCard: View {
    let job: JobListing

    var body: some View {
        VStack(alignment: .leading, spacing: AppTheme.Spacing.sm) {
            Image(systemName: CategoryStyle.systemImage(for: .jobs))
                .font(.title3.weight(.bold))
                .foregroundStyle(AppTheme.jobsColor)
            Text(job.title)
                .font(.headline.weight(.semibold))
                .foregroundStyle(.primary)
                .lineLimit(2)
                .minimumScaleFactor(0.9)
            Text("\(job.role) · \(job.company)")
                .font(.caption)
                .foregroundStyle(.secondary)
                .lineLimit(2)
            if let deadline = job.deadline {
                let u = DeadlineUrgency.urgency(for: deadline)
                Text(RelativeDateFormatting.duePhrase(deadline))
                    .font(.caption.weight(.semibold))
                    .foregroundStyle(u.foregroundStyle)
            }
        }
        .padding(AppTheme.Spacing.md)
        .frame(maxWidth: .infinity, maxHeight: .infinity, alignment: .leading)
        .background(Color(.secondarySystemBackground), in: RoundedRectangle(cornerRadius: AppTheme.Radius.md, style: .continuous))
        .overlay(
            RoundedRectangle(cornerRadius: AppTheme.Radius.md, style: .continuous)
                .strokeBorder(AppTheme.cardHairline, lineWidth: 1)
        )
    }
}

struct DiscoverProjectFeaturedCard: View {
    let project: CompletedProject

    var body: some View {
        VStack(alignment: .leading, spacing: 0) {
            Group {
                if let urlString = project.imageURL, let url = URL(string: urlString) {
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
                } else {
                    Color(.tertiarySystemFill)
                }
            }
            .frame(height: 158)
            .frame(maxWidth: .infinity)
            .clipped()

            VStack(alignment: .leading, spacing: AppTheme.Spacing.xs) {
                Text(project.title)
                    .font(.headline.weight(.semibold))
                    .foregroundStyle(.primary)
                    .lineLimit(2)
                    .minimumScaleFactor(0.9)
                Text(project.programTag.rawValue)
                    .font(.caption.weight(.semibold))
                    .foregroundStyle(AppTheme.projectsColor)
            }
            .padding(AppTheme.Spacing.md)
            .frame(maxWidth: .infinity, alignment: .leading)
            .background(Color(.secondarySystemBackground))
        }
        .clipShape(RoundedRectangle(cornerRadius: AppTheme.Radius.md, style: .continuous))
        .overlay(
            RoundedRectangle(cornerRadius: AppTheme.Radius.md, style: .continuous)
                .strokeBorder(AppTheme.cardHairline, lineWidth: 1)
        )
    }
}

struct DiscoverTeammateFeaturedCard: View {
    let request: TeammateRequest

    var body: some View {
        VStack(alignment: .leading, spacing: AppTheme.Spacing.sm) {
            Image(systemName: CategoryStyle.systemImage(for: .teammates))
                .font(.title3.weight(.bold))
                .foregroundStyle(AppTheme.teammatesColor)
            Text(request.title)
                .font(.headline.weight(.semibold))
                .foregroundStyle(.primary)
                .lineLimit(2)
                .minimumScaleFactor(0.9)
            Text(request.neededSkills.prefix(3).joined(separator: ", "))
                .font(.caption)
                .foregroundStyle(.secondary)
                .lineLimit(2)
            if let deadline = request.deadline {
                let u = DeadlineUrgency.urgency(for: deadline)
                Text(RelativeDateFormatting.duePhrase(deadline))
                    .font(.caption.weight(.semibold))
                    .foregroundStyle(u.foregroundStyle)
            }
        }
        .padding(AppTheme.Spacing.md)
        .frame(maxWidth: .infinity, maxHeight: .infinity, alignment: .leading)
        .background(Color(.secondarySystemBackground), in: RoundedRectangle(cornerRadius: AppTheme.Radius.md, style: .continuous))
        .overlay(
            RoundedRectangle(cornerRadius: AppTheme.Radius.md, style: .continuous)
                .strokeBorder(AppTheme.cardHairline, lineWidth: 1)
        )
    }
}

struct DiscoverMeetupFeaturedCard: View {
    let meetup: Meetup

    var body: some View {
        VStack(alignment: .leading, spacing: AppTheme.Spacing.sm) {
            Image(systemName: CategoryStyle.systemImage(for: .meetups))
                .font(.title3.weight(.bold))
                .foregroundStyle(AppTheme.meetupsColor)
            Text(meetup.title)
                .font(.headline.weight(.semibold))
                .foregroundStyle(.primary)
                .lineLimit(2)
                .minimumScaleFactor(0.9)
            Text(meetup.date.formatted(date: .abbreviated, time: .shortened))
                .font(.caption.weight(.semibold))
                .foregroundStyle(AppTheme.meetupsColor)
            Text(meetup.location)
                .font(.caption)
                .foregroundStyle(.secondary)
                .lineLimit(2)
        }
        .padding(AppTheme.Spacing.md)
        .frame(maxWidth: .infinity, maxHeight: .infinity, alignment: .leading)
        .background(Color(.secondarySystemBackground), in: RoundedRectangle(cornerRadius: AppTheme.Radius.md, style: .continuous))
        .overlay(
            RoundedRectangle(cornerRadius: AppTheme.Radius.md, style: .continuous)
                .strokeBorder(AppTheme.cardHairline, lineWidth: 1)
        )
    }
}
