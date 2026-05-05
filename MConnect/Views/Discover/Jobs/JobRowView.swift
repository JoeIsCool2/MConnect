//
//  JobRowView.swift
//  MConnect
//

import SwiftUI

struct JobRowView: View {
    let job: JobListing

    var body: some View {
        VStack(alignment: .leading, spacing: 6) {
            Text(job.title)
                .font(.headline)
            Text("\(job.role) · \(job.company)")
                .font(.subheadline)
                .foregroundStyle(.secondary)
            HStack {
                Text(job.programTag.rawValue)
                    .font(.caption.weight(.semibold))
                    .foregroundStyle(.secondary)
                Spacer()
                Text(job.postedAt, style: .date)
                    .font(.caption2)
                    .foregroundStyle(.tertiary)
            }
        }
        .padding(12)
        .background(Color(.secondarySystemBackground), in: RoundedRectangle(cornerRadius: 14))
    }
}
