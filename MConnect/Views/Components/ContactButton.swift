//
//  ContactButton.swift
//  MConnect
//

import SwiftUI

struct ContactButton: View {
    let email: String
    var subject: String = ""

    @Environment(\.openURL) private var openURL

    var body: some View {
        Button {
            mailtoURL.flatMap { openURL($0) }
        } label: {
            Label("Contact", systemImage: "envelope.fill")
                .frame(maxWidth: .infinity)
        }
        .buttonStyle(.borderedProminent)
        .controlSize(.large)
        .tint(AppTheme.brandMaroon)
        .disabled(email.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty)
    }

    private var mailtoURL: URL? {
        let trimmed = email.trimmingCharacters(in: .whitespacesAndNewlines)
        guard !trimmed.isEmpty else { return nil }
        var parts = "mailto:\(trimmed)"
        if !subject.isEmpty {
            let q = "subject=\(subject.addingPercentEncoding(withAllowedCharacters: .urlQueryAllowed) ?? "")"
            parts += "?\(q)"
        }
        return URL(string: parts)
    }
}
