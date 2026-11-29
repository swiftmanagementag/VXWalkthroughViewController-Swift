//
//  ContentAlignmentTests.swift
//  VXWalkthroughTests
//
//  Covers the additive `WalkthroughTheme.contentAlignment` (stock pages
//  centered by default, leading when a host opts in per step).
//

import SwiftUI
import Testing
@testable import VXWalkthrough

@MainActor
struct ContentAlignmentTests {
    @Test("Stock pages stay centered by default (non-breaking)")
    func defaultIsCentered() {
        #expect(WalkthroughTheme.default.contentAlignment == .center)
        #expect(WalkthroughTheme.ContentAlignment.center.text == .center)
        #expect(WalkthroughTheme.ContentAlignment.center.horizontal == .center)
        #expect(WalkthroughTheme.default.contentHorizontalPadding == 32)
    }

    @Test("A per-step theme can lead-align one page")
    func perStepLeading() {
        var theme = WalkthroughTheme.default
        theme.contentAlignment = .leading
        let step = WalkthroughStep(id: "ask", kind: .action(ActionSpec(buttonTitle: "Go")), theme: theme)
        #expect(step.theme?.contentAlignment == .leading)
        #expect(WalkthroughTheme.ContentAlignment.leading.text == .leading)
        #expect(WalkthroughTheme.ContentAlignment.leading.horizontal == .leading)
        #expect(WalkthroughTheme.ContentAlignment.leading.frame == .leading)
    }
}
