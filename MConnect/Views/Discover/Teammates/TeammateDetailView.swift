//
//  TeammateDetailView.swift
//  MConnect
//

import SwiftUI

struct TeammateDetailView: View {
    let request: TeammateRequest

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 12) {
                Text(request.title)
                    .font(.title2.weight(.semibold))
                Text("Program: \(request.programTag.rawValue)")
                    .font(.footnote)
                    .foregroundStyle(.secondary)
                if let deadline = request.deadline {
                    Text("Target deadline: \(deadline.formatted(date: .abbreviated, time: .omitted))")
                        .font(.footnote)
                }
                Divider()
                Text("Skills needed")
                    .font(.subheadline.weight(.semibold))
                Text(request.neededSkills.joined(separator: ", "))
                Divider()
                Text(request.description)
                ContactButton(
                    email: request.contactEmail,
                    subject: "Re: \(request.title)"
                )
            }
            .frame(maxWidth: .infinity, alignment: .leading)
            .padding()
        }
        .navigationTitle("Teammates")
        .navigationBarTitleDisplayMode(.inline)
    }
}
