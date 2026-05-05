//
//  MeetupRowView.swift
//  MConnect
//

import SwiftUI

struct MeetupRowView: View {
    let meetup: Meetup

    var body: some View {
        VStack(alignment: .leading, spacing: 6) {
            Text(meetup.title)
                .font(.headline)
            Text(meetup.location)
                .font(.subheadline)
                .foregroundStyle(.secondary)
            HStack {
                Text(meetup.date.formatted(date: .abbreviated, time: .shortened))
                    .font(.caption)
                Spacer()
                Text(meetup.programTag.rawValue)
                    .font(.caption2)
                    .foregroundStyle(.tertiary)
            }
        }
        .padding(12)
        .background(Color(.secondarySystemBackground), in: RoundedRectangle(cornerRadius: 14))
    }
}
