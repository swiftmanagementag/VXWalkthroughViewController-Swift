//
//  BottomBarLayoutTests.swift
//  VXWalkthroughTests
//
//  The `.compactRow` bottom bar: when the row applies and when it falls back to
//  the stack, and the page binding a host indicator gets.
//

import SwiftUI
import Testing
@testable import VXWalkthrough

@MainActor
@Suite("Bottom bar compact row")
struct BottomBarLayoutTests {
    typealias Resolver = BottomBarLayoutResolver

    /// iPhone 17 Pro: 402 pt screen, 354 pt inside the 24 pt padding; dots 100 pt,
    /// "Skip" 36 pt, "Continue" 70 pt.
    private func input(
        screen: CGFloat = 402,
        accessibility: Bool = false,
        pageSecondary: Bool = false,
        indicator: CGFloat = 100,
        primary: CGFloat = 70,
        secondary: CGFloat? = 36
    ) -> Resolver.Input {
        Resolver.Input(
            screenWidth: screen,
            availableWidth: min(screen, 560) - 48,
            isAccessibilitySize: accessibility,
            hasPageSecondary: pageSecondary,
            indicatorWidth: indicator,
            primaryLabelWidth: primary,
            secondaryLabelWidth: secondary
        )
    }

    @Test("The default stays the stacked bar, so other hosts are unaffected")
    func defaultIsStacked() {
        #expect(WalkthroughTheme.BottomBarStyle().layout == .stacked)
        #expect(Resolver.resolve(.stacked, input()) == .stacked)
    }

    @Test("A phone at the default size gets the row")
    func rowOnAStockPhone() {
        #expect(Resolver.resolve(.compactRow, input()) == .compactRow)
        #expect(Resolver.resolve(.compactRow, input(screen: 375)) == .compactRow)
    }

    @Test("Below 375 pt the bar keeps the stack")
    func narrowFallsBack() {
        #expect(Resolver.resolve(.compactRow, input(screen: 374)) == .stacked)
        #expect(Resolver.resolve(.compactRow, input(screen: 320)) == .stacked)
    }

    @Test("Not measured yet: the stack")
    func unmeasuredIsStacked() {
        #expect(Resolver.resolve(.compactRow, input(screen: 0)) == .stacked)
    }

    @Test("Accessibility text sizes keep the stack")
    func accessibilityFallsBack() {
        #expect(Resolver.resolve(.compactRow, input(accessibility: true)) == .stacked)
    }

    @Test("A page with its own side action keeps the stack (three buttons)")
    func pageSecondaryFallsBack() {
        #expect(Resolver.resolve(.compactRow, input(pageSecondary: true)) == .stacked)
    }

    @Test("Labels may shrink to 80 %, not further")
    func shrinkLimit() {
        // Fixed parts: dots 100 + 16 gap + 24 secondary padding + 8 gap + 32 primary padding = 180,
        // so 174 pt of labels fit at full size in 354 pt, and 217.5 pt at 80 %.
        let fullSize = input(primary: 138, secondary: 36)
        #expect(Resolver.rowWidth(fullSize) == 354)
        #expect(Resolver.resolve(.compactRow, fullSize) == .compactRow)
        let shrunk = input(primary: 181, secondary: 36)
        #expect(Resolver.rowWidth(shrunk) > 354)
        #expect(Resolver.rowWidth(shrunk, scale: 0.8) <= 354)
        #expect(Resolver.resolve(.compactRow, shrunk) == .compactRow)
        let tooLong = input(primary: 190, secondary: 36)
        #expect(Resolver.rowWidth(tooLong, scale: 0.8) > 354)
        #expect(Resolver.resolve(.compactRow, tooLong) == .stacked)
    }

    @Test("Buttons keep a 44 pt target and the last page drops the secondary")
    func targetsAndLastPage() {
        let tiny = input(indicator: 0, primary: 4, secondary: 4)
        #expect(Resolver.rowWidth(tiny) == CGFloat(44 + 8 + 44))
        let last = input(secondary: nil)
        #expect(Resolver.rowWidth(last) == CGFloat(100 + 16 + 70 + 32))
    }

    @Test("The page binding follows the model and navigates it, clamped")
    func pageBinding() {
        let model = WalkthroughModel(steps: [
            WalkthroughStep(id: "a", kind: .info, sort: 0),
            WalkthroughStep(id: "b", kind: .info, sort: 1),
            WalkthroughStep(id: "c", kind: .info, sort: 2),
        ])
        var changes: [Int] = []
        model.onPageChange = { changes.append($0) }
        let context = model.pageIndicatorContext
        #expect(context.count == 3)
        #expect(context.current == 0)

        context.page.wrappedValue = 2
        #expect(model.currentIndex == 2)
        model.goPrevious()
        #expect(context.page.wrappedValue == 1)
        context.page.wrappedValue = 9
        #expect(model.currentIndex == 2)
        #expect(changes == [2, 1, 2])
    }

    @Test("The bar style carries the requested layout")
    func styleCarriesLayout() {
        var theme = WalkthroughTheme.default
        theme.navigationStyle = .bottomBar(.init(layout: .compactRow))
        #expect(theme.bottomBarStyle?.layout == .compactRow)
    }
}
