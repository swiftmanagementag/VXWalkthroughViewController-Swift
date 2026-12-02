//
//  SideActionRow.swift
//  VXWalkthrough
//
//  A page action with a side action beside it (the login page's Login + scan),
//  laid out side by side only while both labels fit on one line.
//

import SwiftUI

/// The pure rule behind `SideActionRowLayout` (unit-tested).
///
/// The two buttons share the row in equal halves, as before 2.4.1. Once the wider
/// label no longer fits its half, the buttons stack full width instead, where the
/// label has the whole width to wrap at word boundaries.
/// ⛔ Not shrinking the label (`minimumScaleFactor`) and not truncating it: at
/// XXXL on a 320 pt screen that produced "Cod…" and a mid-word "Cod / e scan".
enum SideActionRowRule {
    /// Smallest height of either button (touch target).
    static let minimumTarget: CGFloat = 44

    /// `true` when every button's ideal (one-line) width fits an equal share of
    /// `available`, `spacing` apart.
    static func fitsSideBySide(idealWidths: [CGFloat], available: CGFloat, spacing: CGFloat) -> Bool {
        guard idealWidths.count > 1 else { return true }
        let count = CGFloat(idealWidths.count)
        let share = (available - spacing * (count - 1)) / count
        return (idealWidths.max() ?? 0) <= share
    }
}

/// Equal-width row while the labels fit (`SideActionRowRule`), otherwise a
/// full-width stack.
///
/// ⛔ Not `ViewThatFits` with an `HStack`: the row's ideal width is the SUM of the
/// labels, so a short "Login" next to a long "Code scannen" passes the check and
/// the HStack's equal split then truncates the long one anyway.
struct SideActionRowLayout: Layout {
    var spacing: CGFloat = 12

    private func sideBySide(_ subviews: Subviews, width: CGFloat) -> Bool {
        let ideals = subviews.map { $0.sizeThatFits(.unspecified).width }
        return SideActionRowRule.fitsSideBySide(idealWidths: ideals, available: width, spacing: spacing)
    }

    private func share(_ count: Int, width: CGFloat) -> CGFloat {
        guard count > 0 else { return 0 }
        return (width - spacing * CGFloat(count - 1)) / CGFloat(count)
    }

    func sizeThatFits(proposal: ProposedViewSize, subviews: Subviews, cache _: inout ()) -> CGSize {
        let ideals = subviews.map { $0.sizeThatFits(.unspecified) }
        guard let width = proposal.width, width.isFinite else {
            // Ideal size: one row of the ideal labels.
            let total = ideals.reduce(0) { $0 + $1.width } + spacing * CGFloat(max(subviews.count - 1, 0))
            return CGSize(width: total, height: ideals.map(\.height).max() ?? 0)
        }
        if sideBySide(subviews, width: width) {
            let column = share(subviews.count, width: width)
            let height = subviews.map { $0.sizeThatFits(ProposedViewSize(width: column, height: nil)).height }.max() ?? 0
            return CGSize(width: width, height: height)
        }
        let heights = subviews.map { $0.sizeThatFits(ProposedViewSize(width: width, height: nil)).height }
        return CGSize(width: width, height: heights.reduce(0, +) + spacing * CGFloat(max(subviews.count - 1, 0)))
    }

    func placeSubviews(in bounds: CGRect, proposal _: ProposedViewSize, subviews: Subviews, cache _: inout ()) {
        if sideBySide(subviews, width: bounds.width) {
            let column = share(subviews.count, width: bounds.width)
            let row = ProposedViewSize(width: column, height: bounds.height)
            var x = bounds.minX
            for subview in subviews {
                subview.place(at: CGPoint(x: x, y: bounds.minY), proposal: row)
                x += column + spacing
            }
            return
        }
        var y = bounds.minY
        for subview in subviews {
            let size = subview.sizeThatFits(ProposedViewSize(width: bounds.width, height: nil))
            subview.place(at: CGPoint(x: bounds.minX, y: y), proposal: ProposedViewSize(width: bounds.width, height: size.height))
            y += size.height + spacing
        }
    }
}
