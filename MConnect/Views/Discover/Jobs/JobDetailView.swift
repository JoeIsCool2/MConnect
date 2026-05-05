//
//  JobDetailView.swift
//  MConnect
//

import SwiftUI

struct JobDetailView: View {
    let job: JobListing

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 12) {
                Text(job.title)
                    .font(.title2.weight(.semibold))
                Text("\(job.role) at \(job.company)")
                    .font(.subheadline)
                Text("Location: \(job.location)")
                Text("Program: \(job.programTag.rawValue)")
                    .font(.footnote)
                    .foregroundStyle(.secondary)
                if let deadline = job.deadline {
                    Text("Apply by: \(deadline.formatted(date: .abbreviated, time: .omitted))")
                        .font(.footnote)
                }
                Divider()
                Text(job.description)
                ContactButton(
                    email: job.contactEmail,
                    subject: "Re: \(job.title)"
                )
            }
            .frame(maxWidth: .infinity, alignment: .leading)
            .padding()
        }
        .navigationTitle("Job")
        .navigationBarTitleDisplayMode(.inline)
    }
}
