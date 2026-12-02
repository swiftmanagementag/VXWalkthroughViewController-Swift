//
//  BottomBarLayout.swift
//  VXWalkthrough
//
//  The `.compactRow` bottom bar: when it applies (a pure rule, unit-tested), and
//  the host's own page indicator, which can replace the stock dots.
//

import SwiftUI

// MARK: - Layout rule

/// Decides whether a bar that asks for `.compactRow` gets it. The row puts the
/// page indicator on the leading side and `[secondary] [primary]` on the
/// trailing side, which only works while everything fits on one line at a
/// legible size; otherwise the bar keeps the stacked layout, which wraps.
enum BottomBarLayoutResolver {
    /// Narrower screens (an iPhone with Display Zoom, 320 pt) keep the stack.
    static let minimumWidth: CGFloat = 375
    /// The row's labels may shrink to this much of their size, no further.
    static let minimumScaleFactor: CGFloat = 0.8
    /// Gap between the indicator and the buttons, and between the two buttons.
    static let indicatorGap: CGFloat = 16
    static let buttonGap: CGFloat = 8
    /// Horizontal label padding inside the primary and the secondary button.
    static let primaryPadding: CGFloat = 16
    static let secondaryPadding: CGFloat = 12
    /// Smallest touch target of either button.
    static let minimumTarget: CGFloat = 44

    /// The bar's measurements, as the bar reports them.
    struct Input: Equatable {
        /// Width of the screen (or window) the bar sits in. `0` = not measured yet.
        var screenWidth: CGFloat
        /// Width the bar's content may use (inside its padding and `maxWidth`).
        var availableWidth: CGFloat
        var isAccessibilitySize: Bool
        /// The current page adds a side action of its own (three buttons do not
        /// fit one row).
        var hasPageSecondary: Bool
        /// Measured width of the page indicator (`0` when none is shown).
        var indicatorWidth: CGFloat
        /// Natural (unscaled) width of the primary label.
        var primaryLabelWidth: CGFloat
        /// Natural width of the secondary label, `nil` when there is none (last page).
        var secondaryLabelWidth: CGFloat?
    }

    static func resolve(_ requested: WalkthroughTheme.BottomBarStyle.Layout, _ input: Input) -> WalkthroughTheme.BottomBarStyle.Layout {
        guard requested == .compactRow else { return .stacked }
        guard input.screenWidth >= minimumWidth,
              !input.isAccessibilitySize,
              !input.hasPageSecondary
        else { return .stacked }
        return rowWidth(input, scale: minimumScaleFactor) <= input.availableWidth ? .compactRow : .stacked
    }

    /// Width of the one-row layout with its labels at `scale` of their size.
    static func rowWidth(_ input: Input, scale: CGFloat = 1) -> CGFloat {
        let primary = max(input.primaryLabelWidth * scale + 2 * primaryPadding, minimumTarget)
        let secondary = input.secondaryLabelWidth.map { max($0 * scale + 2 * secondaryPadding, minimumTarget) + buttonGap } ?? 0
        let indicator = input.indicatorWidth > 0 ? input.indicatorWidth + indicatorGap : 0
        return (indicator + secondary + primary).rounded(.up)
    }
}

// MARK: - Host page indicator

/// What a host page indicator gets: the page count and the current page as a
/// binding. Writing the binding navigates the walkthrough (tap or scrub on the
/// dots), and it follows every swipe and button press.
public struct WalkthroughPageIndicatorContext {
    public let count: Int
    public let page: Binding<Int>

    public init(count: Int, page: Binding<Int>) {
        self.count = count
        self.page = page
    }

    /// The current page, 0-based.
    public var current: Int { page.wrappedValue }
}

extension WalkthroughModel {
    /// The current page index as a binding: reads `currentIndex`, and a write
    /// goes through `go(to:)`, which clamps and reports the page change.
    var pageBinding: Binding<Int> {
        Binding(
            get: { self.currentIndex },
            set: { self.go(to: $0) }
        )
    }

    var pageIndicatorContext: WalkthroughPageIndicatorContext {
        WalkthroughPageIndicatorContext(count: numberOfPages, page: pageBinding)
    }
}

/// A host-provided page indicator (`WalkthroughView.walkthroughPageIndicator`).
typealias WalkthroughPageIndicatorProvider = @MainActor (WalkthroughPageIndicatorContext) -> AnyView
