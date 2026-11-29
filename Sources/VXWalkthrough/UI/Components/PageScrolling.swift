//
//  PageScrolling.swift
//  VXWalkthrough
//
//  With the `.bottomBar` navigation style a stock page scrolls when its content
//  is taller than the space above the bar (large text sizes, small screens),
//  and stays centered, unscrolled, when it fits. The legacy corner-controls
//  style keeps its fixed page (no behavior change).
//

import SwiftUI

private struct BarModePageScrolling: ViewModifier {
    @Environment(\.walkthroughHasBottomBar) private var hasBottomBar

    func body(content: Content) -> some View {
        if hasBottomBar {
            GeometryReader { proxy in
                ScrollView(.vertical) {
                    content
                        .frame(maxWidth: .infinity, minHeight: proxy.size.height)
                }
                .scrollBounceBehavior(.basedOnSize)
            }
        } else {
            content
        }
    }
}

extension View {
    /// Lets a stock page scroll above the bottom bar (`.bottomBar` style only).
    func walkthroughBarModeScrolling() -> some View {
        modifier(BarModePageScrolling())
    }
}
