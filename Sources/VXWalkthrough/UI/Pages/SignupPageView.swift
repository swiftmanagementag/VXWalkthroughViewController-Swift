//
//  SignupPageView.swift
//  VXWalkthrough
//

import SwiftUI

/// Email signup page.
struct SignupPageView: View {
    let step: WalkthroughStep
    let spec: SignupSpec
    let proxy: WalkthroughPageProxy

    @State private var email: String = ""
    @FocusState private var focused: Bool
    @Environment(\.walkthroughTheme) private var theme

    private var isValid: Bool { Validation.isValidEmail(email) }

    var body: some View {
        PageScaffold(step: step, state: proxy.state) {
            VStack(spacing: 16) {
                if theme.usesFilledFields {
                    // The login page's filled field, so both forms match.
                    WalkthroughFieldChrome.labeled(spec.emailPrompt, theme: theme) { emailField }
                } else {
                    VStack(alignment: .leading, spacing: 4) {
                        if !spec.emailPrompt.isEmpty {
                            Text(spec.emailPrompt).font(theme.fieldLabelFont).foregroundStyle(theme.bodyColor)
                        }
                        emailField
                            .textFieldStyle(.roundedBorder)
                    }
                }

                WalkthroughPrimaryButton(
                    title: spec.buttonTitle,
                    isLoading: proxy.state.isLoading,
                    isEnabled: isValid
                ) {
                    focused = false
                    Task { await proxy.submit(.signup(email: email)) }
                }
            }
        }
        .onAppear { if email.isEmpty { email = spec.emailValue } }
    }

    private var placeholder: String {
        spec.placeholder.isEmpty ? "info@domain.com" : spec.placeholder
    }

    private var emailField: some View {
        TextField(text: $email, prompt: WalkthroughFieldChrome.prompt(placeholder, theme: theme)) { Text(placeholder) }
            .focused($focused)
            .emailFieldConfiguration()
            .accessibilityIdentifier("walkthrough.signup.email")
    }
}
