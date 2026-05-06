//
//  ComposeHeaderStrip.swift
//  MConnect
//

import SwiftUI

struct ComposeHeaderStrip: View {
    let segment: DiscoverSegment
    var title: String
    var subtitle: String?

    var body: some View {
        HStack(alignment: .center, spacing: 12) {
            Image(systemName: CategoryStyle.systemImage(for: segment))
                .font(.title3.weight(.bold))
                .foregroundStyle(.white)
                .frame(width: 40, height: 40)
                .background(.white.opacity(0.22), in: RoundedRectangle(cornerRadius: 12, style: .continuous))
            VStack(alignment: .leading, spacing: 2) {
                Text(title)
                    .font(.headline.weight(.semibold))
                    .foregroundStyle(.white)
                if let subtitle, !subtitle.isEmpty {
                    Text(subtitle)
                        .font(.caption.weight(.medium))
                        .foregroundStyle(.white.opacity(0.93))
                }
            }
            Spacer(minLength: 0)
        }
        .padding(.horizontal, 16)
        .padding(.vertical, 12)
        .background(AppTheme.categoryGradient(for: segment))
    }
}
