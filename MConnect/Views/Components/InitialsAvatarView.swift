//
//  InitialsAvatarView.swift
//  MConnect
//

import SwiftUI

struct InitialsAvatarView: View {
    let name: String
    var size: CGFloat = 52

    private var initials: String {
        let parts = name.split(separator: " ").filter { !$0.isEmpty }
        if parts.count >= 2 {
            return String(parts[0].prefix(1) + parts[1].prefix(1)).uppercased()
        }
        if let first = parts.first {
            return String(first.prefix(2)).uppercased()
        }
        return "?"
    }

    var body: some View {
        Text(initials)
            .font(.system(size: size * 0.35, weight: .semibold))
            .frame(width: size, height: size)
            .background(Color.accentColor.opacity(0.2), in: Circle())
            .foregroundStyle(.primary)
    }
}
