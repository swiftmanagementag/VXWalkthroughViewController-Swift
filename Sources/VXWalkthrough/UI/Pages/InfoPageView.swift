//
//  InfoPageView.swift
//  VXWalkthrough
//

import SwiftUI

/// The display-only page: image + styled title and optional body.
struct InfoPageView: View {
    let step: WalkthroughStep
    @Environment(\.walkthroughTheme) private var theme
    @Environment(\.dynamicTypeSize) private var dynamicTypeSize

    var body: some View {
        VStack(alignment: theme.contentAlignment.horizontal, spacing: 24) {
            Spacer(minLength: 0)

            if !step.image.isEmpty, !(theme.hidesImagesAtAccessibilitySizes && dynamicTypeSize.isAccessibilitySize) {
                WalkthroughImageView(image: step.image, style: theme.imageStyle)
            }

            VStack(alignment: theme.contentAlignment.horizontal, spacing: 24) {
                if !step.title.isEmpty {
                    Text(step.title.attributedString())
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
                        .accessibilityIdentifier("walkthrough.page.body")
                }
            }
            .measureWalkthroughContentHeight()

            Spacer(minLength: 0)
        }
        .padding(.horizontal, theme.contentHorizontalPadding)
        .frame(maxWidth: .infinity, maxHeight: .infinity, alignment: theme.contentAlignment.frame)
        .walkthroughBarModeScrolling()
    }
}
