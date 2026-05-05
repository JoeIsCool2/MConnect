//
//  ProjectDetailView.swift
//  MConnect
//

import SwiftUI

struct ProjectDetailView: View {
    let project: CompletedProject

    @Environment(\.openURL) private var openURL

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 12) {
                if let imageURL = project.imageURL,
                   let url = URL(string: imageURL) {
                    AsyncImage(url: url) { phase in
                        switch phase {
                        case .success(let image):
                            image.resizable().scaledToFit()
                        default:
                            ProgressView()
                        }
                    }
                    .frame(maxHeight: 220)
                    .clipShape(RoundedRectangle(cornerRadius: 12))
                }
                Text(project.title)
                    .font(.title2.weight(.semibold))
                Text("Program: \(project.programTag.rawValue)")
                    .font(.footnote)
                    .foregroundStyle(.secondary)
                Text("Tools: \(project.toolsUsed.joined(separator: ", "))")
                    .font(.subheadline)
                Divider()
                Text(project.description)
                if let link = resolvedProjectURL {
                    Button("Open project link") {
                        openURL(link)
                    }
                    .buttonStyle(.borderedProminent)
                }
            }
            .frame(maxWidth: .infinity, alignment: .leading)
            .padding()
        }
        .navigationTitle("Project")
        .navigationBarTitleDisplayMode(.inline)
    }

    private var resolvedProjectURL: URL? {
        guard let raw = project.projectURL?.trimmingCharacters(in: .whitespacesAndNewlines),
              !raw.isEmpty else { return nil }
        if raw.hasPrefix("http://") || raw.hasPrefix("https://") {
            return URL(string: raw)
        }
        return URL(string: "https://\(raw)")
    }
}
