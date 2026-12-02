//
//  BottomBar.swift
//  VXWalkthrough
//
//  The opt-in `.bottomBar` navigation style: a pinned bar with the page dots,
//  ONE full-width labeled primary button and a text secondary, in place of the
//  floating corner controls (✕ / ‹ / › / ✓).
//
//  A page that owns an action (login, sign-up, action, input, picker,
//  permission, or a custom page through `walkthroughPrimaryAction`) hands that
//  action to the bar instead of drawing its own button, so a page never shows
//  two competing forward actions. The secondary then skips just that page.
//

import SwiftUI

// MARK: - Page action

/// A page's own call to action, shown as the bar's primary button while that
/// page is current.
public struct WalkthroughBarAction: Equatable, Sendable {
    public var title: String
    public var isEnabled: Bool
    public var isLoading: Bool
    /// An optional text button stacked between the primary and the bar's own
    /// secondary ("Later"): a page's side action (a link, a settings entry) that
    /// would otherwise sit at the bottom of the scrolling content, where the
    /// edge fade hides it at accessibility sizes.
    public var secondary: Secondary?
    let perform: @MainActor @Sendable () -> Void

    public struct Secondary: Equatable, Sendable {
        public var title: String
        public var accessibilityID: String?
        let perform: @MainActor @Sendable () -> Void

        public init(title: String, accessibilityID: String? = nil, perform: @escaping @MainActor @Sendable () -> Void) {
            self.title = title
            self.accessibilityID = accessibilityID
            self.perform = perform
        }

        public static func == (lhs: Self, rhs: Self) -> Bool {
            lhs.title == rhs.title && lhs.accessibilityID == rhs.accessibilityID
        }
    }

    public init(
        title: String,
        isEnabled: Bool = true,
        isLoading: Bool = false,
        secondary: Secondary? = nil,
        perform: @escaping @MainActor @Sendable () -> Void
    ) {
        self.title = title
        self.isEnabled = isEnabled
        self.isLoading = isLoading
        self.secondary = secondary
        self.perform = perform
    }

    /// Equality ignores the closure: the bar only needs to redraw when what it
    /// shows changes. The closure reads the page's live state when called.
    public static func == (lhs: Self, rhs: Self) -> Bool {
        lhs.title == rhs.title && lhs.isEnabled == rhs.isEnabled && lhs.isLoading == rhs.isLoading
            && lhs.secondary == rhs.secondary
    }
}

/// Collects each page's bar action, keyed by step id (the pager lays out every
/// page at once, so the container picks the current page's entry).
struct WalkthroughBarActionKey: PreferenceKey {
    static var defaultValue: [String: WalkthroughBarAction] { [:] }
    static func reduce(value: inout [String: WalkthroughBarAction], nextValue: () -> [String: WalkthroughBarAction]) {
        value.merge(nextValue()) { _, new in new }
    }
}

private struct WalkthroughStepIDKey: EnvironmentKey {
    static let defaultValue: String? = nil
}

private struct WalkthroughHasBottomBarKey: EnvironmentKey {
    static let defaultValue = false
}

extension EnvironmentValues {
    /// The id of the step whose page this view belongs to (set by the container).
    var walkthroughStepID: String? {
        get { self[WalkthroughStepIDKey.self] }
        set { self[WalkthroughStepIDKey.self] = newValue }
    }
}

public extension EnvironmentValues {
    /// `true` inside a walkthrough page when the walkthrough uses the
    /// `.bottomBar` navigation style. A custom page reads it to decide whether
    /// to draw its own call to action or hand it to the bar
    /// (`walkthroughPrimaryAction`), and to drop any clearance it kept for the
    /// floating corner controls.
    var walkthroughHasBottomBar: Bool {
        get { self[WalkthroughHasBottomBarKey.self] }
        set { self[WalkthroughHasBottomBarKey.self] = newValue }
    }
}

private struct WalkthroughPrimaryActionModifier: ViewModifier {
    let action: WalkthroughBarAction
    @Environment(\.walkthroughStepID) private var stepID
    @Environment(\.walkthroughHasBottomBar) private var hasBottomBar

    func body(content: Content) -> some View {
        if hasBottomBar, let stepID {
            content.preference(key: WalkthroughBarActionKey.self, value: [stepID: action])
        } else {
            content
        }
    }
}

public extension View {
    /// Hands this page's call to action to the walkthrough's bottom bar, as its
    /// primary button, while the page is current. A no-op outside a walkthrough
    /// page or with the `.cornerControls` style (the page then draws its own
    /// button; check `walkthroughHasBottomBar`).
    func walkthroughPrimaryAction(
        _ title: String,
        isEnabled: Bool = true,
        isLoading: Bool = false,
        secondary: WalkthroughBarAction.Secondary? = nil,
        action: @escaping @MainActor @Sendable () -> Void
    ) -> some View {
        modifier(WalkthroughPrimaryActionModifier(
            action: WalkthroughBarAction(
                title: title, isEnabled: isEnabled, isLoading: isLoading, secondary: secondary, perform: action
            )
        ))
    }
}

// MARK: - Bar

/// The pinned bottom bar for the `.bottomBar` navigation style.
struct WalkthroughBottomBar: View {
    @Bindable var model: WalkthroughModel
    let style: WalkthroughTheme.BottomBarStyle
    /// The current page's own action, if it has one.
    let pageAction: WalkthroughBarAction?
    /// The host's own page indicator, in place of the stock dots.
    var pageIndicator: WalkthroughPageIndicatorProvider?

    @Environment(\.walkthroughTheme) private var theme
    @Environment(\.dynamicTypeSize) private var dynamicTypeSize

    /// `.compactRow` measurements (see `BottomBarLayoutResolver`).
    @State private var screenWidth: CGFloat = 0
    @State private var indicatorWidth: CGFloat = 0
    @State private var primaryLabelWidth: CGFloat = 0
    @State private var secondaryLabelWidth: CGFloat = 0

    /// The one forward action and the one way out the bar shows on this page.
    private struct Buttons {
        var primaryTitle: String
        var primaryEnabled = true
        var primaryLoading = false
        var primaryID: String
        var primary: () -> Void
        var secondaryTitle: String?
        var secondaryID: String
        var secondary: () -> Void
        var pageSecondary: WalkthroughBarAction.Secondary?
    }

    private var buttons: Buttons {
        if let pageAction {
            return Buttons(
                primaryTitle: pageAction.title,
                primaryEnabled: pageAction.isEnabled,
                primaryLoading: pageAction.isLoading,
                primaryID: "walkthrough.primaryButton",
                primary: { pageAction.perform() },
                secondaryTitle: style.laterTitle,
                secondaryID: "walkthrough.later",
                secondary: { model.goNext() },
                pageSecondary: pageAction.secondary
            )
        }
        return Buttons(
            primaryTitle: model.isLast ? style.doneTitle : style.nextTitle,
            primaryID: "walkthrough.next",
            primary: { model.goNext() },
            secondaryTitle: model.isLast ? nil : style.skipTitle,
            secondaryID: "walkthrough.close",
            secondary: { model.finish() }
        )
    }

    private var showsIndicator: Bool {
        style.showsPageIndicator && model.numberOfPages > 1
    }

    /// The layout this bar draws now: the requested one, or the stack when the
    /// row does not fit.
    var resolvedLayout: WalkthroughTheme.BottomBarStyle.Layout {
        let buttons = buttons
        let content = min(screenWidth, style.maxWidth) - 2 * style.horizontalPadding
        return BottomBarLayoutResolver.resolve(style.layout, .init(
            screenWidth: screenWidth,
            availableWidth: content,
            isAccessibilitySize: dynamicTypeSize.isAccessibilitySize,
            hasPageSecondary: buttons.pageSecondary != nil,
            indicatorWidth: showsIndicator ? indicatorWidth : 0,
            primaryLabelWidth: primaryLabelWidth,
            secondaryLabelWidth: buttons.secondaryTitle == nil ? nil : secondaryLabelWidth
        ))
    }

    var body: some View {
        let buttons = buttons
        Group {
            if resolvedLayout == .compactRow {
                row(buttons)
            } else {
                stack(buttons)
            }
        }
        .padding(.horizontal, style.horizontalPadding)
        .padding(.top, style.spacing)
        .padding(.bottom, 8)
        .frame(maxWidth: style.maxWidth)
        .background { if style.layout == .compactRow { labelMeasurement(buttons) } }
        .frame(maxWidth: .infinity)
        .onGeometryChange(for: CGFloat.self) { $0.size.width } action: { screenWidth = $0 }
        .dynamicTypeSize(...style.maximumDynamicTypeSize)
    }

    // MARK: Layouts

    private func stack(_ buttons: Buttons) -> some View {
        VStack(spacing: style.spacing) {
            if showsIndicator {
                indicator
            }

            BarPrimaryButton(
                title: buttons.primaryTitle,
                isEnabled: buttons.primaryEnabled,
                isLoading: buttons.primaryLoading,
                style: style,
                accessibilityID: buttons.primaryID,
                action: buttons.primary
            )

            if let side = buttons.pageSecondary {
                secondary(side.title, id: side.accessibilityID ?? "walkthrough.pageSecondary") { side.perform() }
            }
            if let title = buttons.secondaryTitle {
                secondary(title, id: buttons.secondaryID, action: buttons.secondary)
            }
        }
    }

    /// Indicator leading, `[secondary] [primary]` trailing, one line each.
    private func row(_ buttons: Buttons) -> some View {
        HStack(spacing: 0) {
            if showsIndicator {
                indicator
            }
            Spacer(minLength: BottomBarLayoutResolver.indicatorGap)
            HStack(spacing: BottomBarLayoutResolver.buttonGap) {
                if let title = buttons.secondaryTitle {
                    secondary(title, id: buttons.secondaryID, compact: true, action: buttons.secondary)
                }
                BarPrimaryButton(
                    title: buttons.primaryTitle,
                    isEnabled: buttons.primaryEnabled,
                    isLoading: buttons.primaryLoading,
                    style: style,
                    accessibilityID: buttons.primaryID,
                    compact: true,
                    action: buttons.primary
                )
            }
        }
    }

    /// The host's indicator when it gave one, else the stock dots; measured for
    /// the row rule. Never stretched: it keeps its own size in both layouts.
    private var indicator: some View {
        Group {
            if let pageIndicator {
                pageIndicator(model.pageIndicatorContext)
            } else {
                PageIndicator(
                    count: model.numberOfPages,
                    current: model.currentIndex,
                    baseColor: theme.pageIndicatorColor,
                    selectedColor: theme.resolvedPageIndicatorSelectedColor,
                    fallbackColor: theme.titleColor
                )
            }
        }
        .fixedSize()
        .onGeometryChange(for: CGFloat.self) { $0.size.width } action: { indicatorWidth = $0 }
    }

    /// The labels at their natural width, invisible, so the row rule knows
    /// whether they fit before the row is drawn (⛔ not `ViewThatFits`: it
    /// compares natural sizes only, so it cannot allow the 80 % shrink).
    private func labelMeasurement(_ buttons: Buttons) -> some View {
        ZStack {
            Text(buttons.primaryTitle)
                .font(.headline)
                .fixedSize()
                .onGeometryChange(for: CGFloat.self) { $0.size.width } action: { primaryLabelWidth = $0 }
            Text(buttons.secondaryTitle ?? "")
                .font(Self.secondaryFont)
                .fixedSize()
                .onGeometryChange(for: CGFloat.self) { $0.size.width } action: { secondaryLabelWidth = $0 }
        }
        .hidden()
        .accessibilityHidden(true)
    }

    private static let secondaryFont = Font.body.weight(.semibold)

    private func secondary(_ title: String, id: String, compact: Bool = false, action: @escaping () -> Void) -> some View {
        Button(action: action) {
            Text(title)
                .font(Self.secondaryFont)
                .foregroundStyle(style.secondaryColor ?? theme.titleColor)
                .multilineTextAlignment(.center)
                .lineLimit(compact ? 1 : nil)
                .minimumScaleFactor(compact ? BottomBarLayoutResolver.minimumScaleFactor : 1)
                .padding(.horizontal, compact ? BottomBarLayoutResolver.secondaryPadding : 0)
                .frame(
                    minWidth: BottomBarLayoutResolver.minimumTarget,
                    maxWidth: compact ? nil : .infinity,
                    minHeight: BottomBarLayoutResolver.minimumTarget
                )
                .contentShape(Rectangle())
        }
        .buttonStyle(.plain)
        .accessibilityIdentifier(id)
    }
}

/// Press feedback only: no disabled dimming (the bar draws its own disabled fill).
private struct BarPressStyle: ButtonStyle {
    func makeBody(configuration: Configuration) -> some View {
        configuration.label.opacity(configuration.isPressed ? 0.7 : 1)
    }
}

/// The bar's primary button: labeled, full width in the stack (wraps rather
/// than truncates), its own width in the row (one line, shrinking at most to
/// `BottomBarLayoutResolver.minimumScaleFactor`; the bar falls back to the stack
/// before it would have to shrink further).
private struct BarPrimaryButton: View {
    let title: String
    var isEnabled: Bool = true
    var isLoading: Bool = false
    let style: WalkthroughTheme.BottomBarStyle
    let accessibilityID: String
    var compact = false
    let action: () -> Void

    @Environment(\.walkthroughTheme) private var theme

    private var buttonStyle: WalkthroughTheme.WalkthroughButtonStyle {
        style.primaryStyle
            ?? WalkthroughTheme.WalkthroughButtonStyle(
                background: theme.accent,
                foreground: .white,
                cornerStyle: .radius(theme.buttonCornerRadius)
            )
    }

    var body: some View {
        Button(action: action) {
            ZStack {
                Text(title)
                    .multilineTextAlignment(.center)
                    .lineLimit(compact ? 1 : nil)
                    .minimumScaleFactor(compact ? BottomBarLayoutResolver.minimumScaleFactor : 1)
                    .opacity(isLoading ? 0 : 1)
                if isLoading {
                    ProgressView().tint(buttonStyle.foreground)
                }
            }
            .font(.headline)
            .foregroundStyle(buttonStyle.foreground)
            .padding(.horizontal, BottomBarLayoutResolver.primaryPadding)
            .padding(.vertical, 12)
            .frame(minWidth: BottomBarLayoutResolver.minimumTarget, maxWidth: compact ? nil : .infinity, minHeight: 50)
            .background(fill)
            .contentShape(Rectangle())
        }
        // ⚠️ Not `.plain`: that style halves the whole button when disabled, which turned the
        // label into light-on-light. The disabled look is the fill alone; VoiceOver still
        // reads the button as dimmed through `.disabled`.
        .buttonStyle(BarPressStyle())
        .disabled(!isEnabled || isLoading)
        .accessibilityIdentifier(accessibilityID)
    }

    /// A disabled button keeps its label legible on its own fill instead of
    /// fading the whole control (which left dark text on a muddy fill).
    @ViewBuilder
    private var fill: some View {
        let color = isEnabled ? buttonStyle.background : style.disabledBackground
        switch buttonStyle.cornerStyle {
        case let .radius(radius):
            color.clipShape(.rect(cornerRadius: radius))
        case .capsule:
            color.clipShape(.capsule)
        }
    }
}
