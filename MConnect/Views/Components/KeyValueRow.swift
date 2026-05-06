//
//  KeyValueRow.swift
//  MConnect
//

import SwiftUI

struct KeyValueRow: View {
    let systemImage: String
    let label: String
    let value: String
    var tint: Color = AppTheme.brandMaroon

    var body: some View {
        HStack(alignment: .top, spacing: AppTheme.Spacing.md) {
            Image(systemName: systemImage)
                .font(.body.weight(.semibold))
                .foregroundStyle(tint)
                .frame(width: 28, alignment: .center)
            VStack(alignment: .leading, spacing: AppTheme.Spacing.xs) {
                Text(label)
                    .font(.caption.weight(.semibold))
                    .foregroundStyle(.secondary)
                Text(value)
                    .font(.body)
                    .foregroundStyle(.primary)
                    .fixedSize(horizontal: false, vertical: true)
            }
            Spacer(minLength: 0)
        }
        .padding(.vertical, AppTheme.Spacing.sm)
    }
}
