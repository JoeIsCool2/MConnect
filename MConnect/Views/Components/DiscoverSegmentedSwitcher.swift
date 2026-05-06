//
//  DiscoverSegmentedSwitcher.swift
//  MConnect
//

import SwiftUI

struct DiscoverSegmentedSwitcher: View {
    @Binding var selection: DiscoverSegment
    @Namespace private var segmentPill

    var body: some View {
        HStack(spacing: 4) {
            ForEach(DiscoverSegment.allCases, id: \.self) { segment in
                let accent = AppTheme.categoryColor(for: segment)
                let selected = selection == segment
                Button {
                    withAnimation(.spring(response: 0.35, dampingFraction: 0.86)) {
                        selection = segment
                    }
                } label: {
                    HStack(spacing: 6) {
                        Image(systemName: CategoryStyle.systemImage(for: segment))
                            .font(.system(size: 14, weight: .semibold))
                        Text(segment.rawValue)
                            .lineLimit(1)
                            .minimumScaleFactor(0.65)
                    }
                    .font(.subheadline.weight(.semibold))
                    .foregroundStyle(selected ? accent : Color.secondary)
                    .frame(maxWidth: .infinity)
                    .padding(.vertical, AppTheme.Spacing.sm)
                    .padding(.horizontal, AppTheme.Spacing.xs)
                    .background {
                        if selected {
                            RoundedRectangle(cornerRadius: AppTheme.Radius.md, style: .continuous)
                                .fill(AppTheme.accentFill(accent, strength: .subtle))
                                .matchedGeometryEffect(id: "segmentPill", in: segmentPill)
                        }
                    }
                }
                .buttonStyle(.plain)
            }
        }
        .padding(4)
        .padding(.horizontal, AppTheme.screenPadding)
    }
}
