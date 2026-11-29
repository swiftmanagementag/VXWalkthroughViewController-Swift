//
//  PageScaffold.swift
//  VXWalkthrough
//
//  Shared layout for interactive pages: image + title + body + content slot,
//  with an inline state message for success/failure.
//

import SwiftUI

struct PageScaffold<Content: View>: View {
    let step: WalkthroughStep
    let state: StepState
    @ViewBuilder var content: () -> Content

    @Environment(\.walkthroughTheme) private var theme
    @Environment(\.dynamicTypeSize) private var dynamicTypeSize

    var body: some View {
        VStack(alignment: theme.contentAlignment.horizontal, spacing: 20) {
            Spacer(minLength: 0)

            if !step.image.isEmpty, !(theme.hidesImagesAtAccessibilitySizes && dynamicTypeSize.isAccessibilitySize) {
                WalkthroughImageView(image: step.image, style: theme.imageStyle)
            }

            VStack(alignment: theme.contentAlignment.horizontal, spacing: 20) {
                if !displayTitle.isEmpty {
                    Text(displayTitleAttributed)
                        .font(theme.titleFont)
                        .foregroundStyle(theme.titleColor)
                        .multilineTextAlignment(theme.contentAlignment.text)
                        .accessibilityIdentifier("walkthrough.page.title")
                }

                if let body = step.body, !body.isEmpty {
                    Text(body.attributedString())
                        .font(theme.bodyFont)
                        .foregroundStyle(theme.bodyColor)
                        .multilineTextAlignment(theme.contentAlignment.text)
                }

                // The success/failure message replaces controls when terminal.
                // Parsed through AttributedTitle so inline markup (*…* / <b>…</b>)
                // renders bold, consistent with the title.
                if state.isTerminal, let message = state.message, !message.isEmpty {
                    Text(AttributedTitle(message).attributedString())
                        .font(theme.bodyFont)
                        .foregroundStyle(isFailure ? .red : theme.bodyColor)
                        .multilineTextAlignment(theme.contentAlignment.text)
                        .accessibilityIdentifier("walkthrough.page.stateMessage")
                } else {
                    content()
                }
            }
            .measureWalkthroughContentHeight()

            Spacer(minLength: 0)
        }
        .padding(.horizontal, theme.contentHorizontalPadding)
        .frame(maxWidth: .infinity, maxHeight: .infinity, alignment: theme.contentAlignment.frame)
        .walkthroughBarModeScrolling()
    }

    private var isFailure: Bool {
        if case .failure = state { return true }
        return false
    }

    private var displayTitle: AttributedTitle { step.title }
    private var displayTitleAttributed: AttributedString { step.title.attributedString() }
}
