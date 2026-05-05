//
//  MeetupDetailView.swift
//  MConnect
//

import SwiftUI

struct MeetupDetailView: View {
    let meetup: Meetup

    @Environment(\.openURL) private var openURL

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 12) {
                Text(meetup.title)
                    .font(.title2.weight(.semibold))
                Text(meetup.date.formatted(date: .complete, time: .shortened))
                    .font(.subheadline)
                Text("Location: \(meetup.location)")
                Text("Program: \(meetup.programTag.rawValue)")
                    .font(.footnote)
                    .foregroundStyle(.secondary)
                Divider()
                Text(meetup.description)
                Button("Open in Maps") {
                    let encoded = meetup.location.addingPercentEncoding(withAllowedCharacters: .urlQueryAllowed) ?? ""
                    if let url = URL(string: "https://maps.apple.com/?q=\(encoded)") {
                        openURL(url)
                    }
                }
                .buttonStyle(.bordered)
                ContactButton(
                    email: meetup.contactEmail,
                    subject: "Re: \(meetup.title)"
                )
            }
            .frame(maxWidth: .infinity, alignment: .leading)
            .padding()
        }
        .navigationTitle("Meetup")
        .navigationBarTitleDisplayMode(.inline)
    }
}
