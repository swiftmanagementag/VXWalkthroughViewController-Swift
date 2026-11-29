//
//  BottomBarTests.swift
//  VXWalkthroughTests
//
//  The opt-in `.bottomBar` navigation style and the form-field / circle knobs
//  that came with it. Every addition defaults to the previous behavior.
//

import Foundation
import SwiftUI
import Testing
@testable import VXWalkthrough

@MainActor
@Suite("Bottom bar navigation and form fields")
struct BottomBarTests {
    @Test("Defaults keep the corner controls and the legacy fields")
    func defaultsUnchanged() {
        let theme = WalkthroughTheme.default
        #expect(theme.navigationStyle == .cornerControls)
        #expect(theme.bottomBarStyle == nil)
        #expect(theme.usesFilledFields == false)
        #expect(theme.fieldForeground == nil)
        #expect(theme.fieldPlaceholderColor == nil)
        #expect(theme.fieldLabelFont == .caption)
        #expect(theme.circleStyle.accessibilityMaxDiameter == nil)
        #expect(theme.maximumDynamicTypeSize == nil)
        #expect(theme.hidesImagesAtAccessibilitySizes == false)
    }

    @Test("The bottom bar style is reachable from the theme with its labels")
    func bottomBarStyleResolves() {
        var theme = WalkthroughTheme.default
        let style = WalkthroughTheme.BottomBarStyle(nextTitle: "Weiter", doneTitle: "Los", skipTitle: "Überspringen",
                                                    laterTitle: "Später")
        theme.navigationStyle = .bottomBar(style)
        #expect(theme.bottomBarStyle?.nextTitle == "Weiter")
        #expect(theme.bottomBarStyle?.laterTitle == "Später")
        #expect(theme.bottomBarStyle?.maximumDynamicTypeSize == .accessibility2)
    }

    @Test("A bar action compares by what the bar shows, not by its closure")
    func barActionEquality() {
        let first = WalkthroughBarAction(title: "Anmelden", isEnabled: false) {}
        let same = WalkthroughBarAction(title: "Anmelden", isEnabled: false) {}
        let enabled = WalkthroughBarAction(title: "Anmelden", isEnabled: true) {}
        #expect(first == same)
        #expect(first != enabled)
    }

    @Test("Bar actions from every page are kept, keyed by step")
    func barActionPreferenceMerges() {
        var value: [String: WalkthroughBarAction] = ["login": WalkthroughBarAction(title: "A") {}]
        WalkthroughBarActionKey.reduce(value: &value) { ["notify": WalkthroughBarAction(title: "B") {}] }
        #expect(value.keys.sorted() == ["login", "notify"])
    }
}
