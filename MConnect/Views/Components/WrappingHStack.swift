//
//  WrappingHStack.swift
//  MConnect
//

import SwiftUI

/// Flow layout: children wrap to the next line when width exceeds the proposed width (e.g. metadata pills on narrow phones).
struct WrappingHStack: Layout {
    var horizontalSpacing: CGFloat = AppTheme.Spacing.sm
    var verticalSpacing: CGFloat = AppTheme.Spacing.sm

    /// SwiftUI often passes `.infinity` for width during layout; treating that as “unbounded” keeps a single row’s intrinsic size instead of collapsing to zero height.
    private func wrappingWidth(proposal: ProposedViewSize) -> CGFloat {
        guard let w = proposal.width else { return .greatestFiniteMagnitude }
        if w.isInfinite { return .greatestFiniteMagnitude }
        if w > 0 { return w }
        return .greatestFiniteMagnitude
    }

    func sizeThatFits(proposal: ProposedViewSize, subviews: Subviews, cache: inout ()) -> CGSize {
        guard !subviews.isEmpty else { return .zero }

        let maxWidth = wrappingWidth(proposal: proposal)

        var rowWidth: CGFloat = 0
        var rowHeight: CGFloat = 0
        var totalHeight: CGFloat = 0
        var contentWidth: CGFloat = 0

        for subview in subviews {
            let size = subview.sizeThatFits(.unspecified)
            let w = size.width
            let h = size.height

            if rowWidth > 0, rowWidth + horizontalSpacing + w > maxWidth {
                contentWidth = max(contentWidth, rowWidth)
                totalHeight += rowHeight + verticalSpacing
                rowWidth = 0
                rowHeight = 0
            }

            let gap = rowWidth > 0 ? horizontalSpacing : 0
            rowWidth += gap + w
            rowHeight = max(rowHeight, h)
        }

        contentWidth = max(contentWidth, rowWidth)
        totalHeight += rowHeight

        return CGSize(width: min(contentWidth, maxWidth), height: totalHeight)
    }

    func placeSubviews(in bounds: CGRect, proposal: ProposedViewSize, subviews: Subviews, cache: inout ()) {
        guard !subviews.isEmpty else { return }

        var x = bounds.minX
        var y = bounds.minY
        var rowHeight: CGFloat = 0

        for subview in subviews {
            let size = subview.sizeThatFits(.unspecified)

            if x > bounds.minX, x + size.width > bounds.maxX {
                x = bounds.minX
                y += rowHeight + verticalSpacing
                rowHeight = 0
            }

            let proposalSize = ProposedViewSize(width: size.width, height: size.height)
            subview.place(
                at: CGPoint(x: x, y: y),
                anchor: .topLeading,
                proposal: proposalSize
            )

            x += size.width + horizontalSpacing
            rowHeight = max(rowHeight, size.height)
        }
    }
}
