//
//  SideActionRowTests.swift
//  VXWalkthroughTests
//
//  The login page's Login + scan row: side by side only while the wider label
//  fits its half, otherwise stacked full width (SML1130-10).
//

import CoreGraphics
import Testing
@testable import VXWalkthrough

@Suite("Side action row")
struct SideActionRowTests {
    typealias Rule = SideActionRowRule

    @Test("Short labels share the row in equal halves")
    func shortLabelsShareTheRow() {
        // 402 pt iPhone 17 Pro, 32 pt page padding: 338 pt, halves of 163 pt.
        #expect(Rule.fitsSideBySide(idealWidths: [80, 150], available: 338, spacing: 12))
    }

    @Test("A long label stacks although the SUM of both labels would fit")
    func longLabelStacksEvenWhenTheSumFits() {
        // "Anmelden" 70 + "Code scannen" 200 = 282 < 288, but 200 > the 138 pt half.
        #expect(!Rule.fitsSideBySide(idealWidths: [70, 200], available: 288, spacing: 12))
    }

    @Test("A label exactly at its half still fits")
    func exactHalfFits() {
        #expect(Rule.fitsSideBySide(idealWidths: [100, 138], available: 288, spacing: 12))
        #expect(!Rule.fitsSideBySide(idealWidths: [100, 138.5], available: 288, spacing: 12))
    }

    @Test("A single button always fits")
    func singleButtonFits() {
        #expect(Rule.fitsSideBySide(idealWidths: [900], available: 288, spacing: 12))
        #expect(Rule.fitsSideBySide(idealWidths: [], available: 288, spacing: 12))
    }

    @Test("The touch target stays at least 44 pt")
    func minimumTarget() {
        #expect(Rule.minimumTarget >= 44)
    }
}
