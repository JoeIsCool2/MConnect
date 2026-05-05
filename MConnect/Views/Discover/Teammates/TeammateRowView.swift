//
//  TeammateRowView.swift
//  MConnect
//

import SwiftUI

struct TeammateRowView: View {
    let request: TeammateRequest

    var body: some View {
        VStack(alignment: .leading, spacing: 6) {
            Text(request.title)
                .font(.headline)
            Text(request.neededSkills.joined(separator: ", "))
                .font(.caption)
                .foregroundStyle(.secondary)
                .lineLimit(2)
            HStack {
                Text(request.programTag.rawValue)
                    .font(.caption2)
                    .foregroundStyle(.tertiary)
                Spacer()
                if let deadline = request.deadline {
                    Text("Due \(deadline, style: .date)")
                        .font(.caption2)
                        .foregroundStyle(.tertiary)
                }
            }
        }
        .padding(12)
        .background(Color(.secondarySystemBackground), in: RoundedRectangle(cornerRadius: 14))
    }
}
