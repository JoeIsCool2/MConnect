//
//  InitialsAvatarView.swift
//  MConnect
//

import SwiftUI

struct InitialsAvatarView: View {
    let name: String
    var size: CGFloat = 52
    var borderColor: Color = AppTheme.brandWhite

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
            .foregroundStyle(AppTheme.textOnBrand)
            .frame(width: size, height: size)
            .background(AppTheme.brandMaroon, in: Circle())
            .overlay(Circle().strokeBorder(borderColor, lineWidth: 3))
    }
}
