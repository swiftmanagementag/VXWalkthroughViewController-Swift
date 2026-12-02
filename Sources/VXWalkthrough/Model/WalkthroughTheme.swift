//
//  WalkthroughTheme.swift
//  VXWalkthrough
//

import SwiftUI

/// Visual styling for a walkthrough. A `Sendable` value type injected through
/// the SwiftUI environment.
public struct WalkthroughTheme: Sendable, Equatable {
    /// How page images are presented.
    public enum ImageStyle: Sendable, Equatable {
        /// Circular, bordered image (the legacy default).
        case round
        /// Image fills the available space.
        case fullBleed
        /// Rounded-rectangle card.
        case card
        /// Full-width, aspect-fit image with rounded corners: the whole
        /// illustration is shown without cropping (ideal for wide artwork).
        case fit
    }

    /// Styling for the circular (`ImageStyle.round`) image.
    ///
    /// The circle's diameter is resolved at runtime to the largest size that
    /// fits across every page (leaving `margin` on all sides), capped by
    /// `maxDiameter`, and recalculated on rotation / size change. These knobs
    /// configure the cap, the margin, and the border/shadow chrome. Defaults
    /// mirror the pre-2.x look (white border, soft shadow).
    public struct CircleStyle: Sendable, Equatable {
        /// Upper bound on the circle diameter. `nil` means uncapped (the circle
        /// grows to fill the available space minus `margin`).
        public var maxDiameter: CGFloat?
        /// Space left around the circle on every side when sizing it.
        public var margin: CGFloat
        /// Border width (0 hides the border).
        public var borderWidth: CGFloat
        /// Border color.
        public var borderColor: Color
        /// Whether to draw a soft drop shadow behind the circle.
        public var showsShadow: Bool
        /// Upper bound on the diameter at accessibility text sizes, so the art
        /// gives the room to the text. `nil` (default) applies `maxDiameter` alone.
        public var accessibilityMaxDiameter: CGFloat? = nil

        public init(
            maxDiameter: CGFloat? = 320,
            margin: CGFloat = 24,
            borderWidth: CGFloat = 3,
            borderColor: Color = .white,
            showsShadow: Bool = true
        ) {
            self.maxDiameter = maxDiameter
            self.margin = margin
            self.borderWidth = borderWidth
            self.borderColor = borderColor
            self.showsShadow = showsShadow
        }

        /// The default circle style (responsive, white 3pt border, soft shadow).
        public static let `default` = CircleStyle()
    }

    /// Fill, label color, and corner treatment for a call-to-action button.
    ///
    /// Lets the host guarantee adequate contrast for the primary CTA against any
    /// brand background, independent of the title/body colors.
    public struct WalkthroughButtonStyle: Sendable, Equatable {
        /// Corner treatment for the button.
        public enum CornerStyle: Sendable, Equatable {
            /// Rounded rectangle with the given corner radius.
            case radius(CGFloat)
            /// Fully-rounded (pill) shape.
            case capsule
        }

        /// Button fill color.
        public var background: Color
        /// Label (and progress spinner) color.
        public var foreground: Color
        /// Corner treatment.
        public var cornerStyle: CornerStyle

        public init(
            background: Color,
            foreground: Color = .white,
            cornerStyle: CornerStyle = .radius(12)
        ) {
            self.background = background
            self.foreground = foreground
            self.cornerStyle = cornerStyle
        }
    }

    /// How the walkthrough offers navigation.
    public enum NavigationStyle: Sendable, Equatable {
        /// Floating corner controls: a close ✕ at the top, ‹ / page dots / › (✓ on
        /// the last page) at the bottom. The legacy look and the default.
        case cornerControls
        /// A pinned bottom bar: page dots, one full-width labeled primary button
        /// and a text secondary. A page's own action (login, sign-up, action, …
        /// or `walkthroughPrimaryAction` on a custom page) becomes the primary,
        /// so a page never shows two forward actions.
        case bottomBar(BottomBarStyle)
    }

    /// Labels and styling for the `.bottomBar` navigation style.
    public struct BottomBarStyle: Sendable, Equatable {
        /// Primary label on a page without its own action.
        public var nextTitle: String
        /// Primary label on the last page.
        public var doneTitle: String
        /// Secondary label on a page without its own action: closes the walkthrough.
        public var skipTitle: String
        /// Secondary label on a page with its own action: skips just that page.
        public var laterTitle: String
        /// Primary button fill / label / corners. `nil` = filled with `accent`,
        /// white label, `buttonCornerRadius`.
        public var primaryStyle: WalkthroughButtonStyle?
        /// Fill of a disabled primary button (its label keeps its color).
        public var disabledBackground: Color
        /// Secondary text color. `nil` = `titleColor`.
        public var secondaryColor: Color?
        /// Whether the page dots sit above the primary button.
        public var showsPageIndicator: Bool
        /// Largest Dynamic Type size the bar follows, so at the largest sizes it
        /// does not take the room the page's own text needs.
        public var maximumDynamicTypeSize: DynamicTypeSize
        /// Readable width of the bar on wide screens.
        public var maxWidth: CGFloat
        public var horizontalPadding: CGFloat
        public var spacing: CGFloat
        /// How the bar arranges the page indicator and its buttons (default
        /// `.stacked`, the original look).
        public var layout: Layout

        /// The arrangement of the bar.
        public enum Layout: Sendable, Equatable {
            /// The page indicator above a full-width primary button, the text
            /// secondary below it.
            case stacked
            /// One row: the page indicator on the leading side, `[secondary]
            /// [primary]` side by side on the trailing side, to save height.
            /// Falls back to `.stacked` by itself below 375 pt, at accessibility
            /// text sizes, when a page adds its own side action, and when the
            /// labels would not fit at 80 % of their size
            /// (`BottomBarLayoutResolver`).
            case compactRow
        }

        public init(
            nextTitle: String = "Next",
            doneTitle: String = "Done",
            skipTitle: String = "Skip",
            laterTitle: String = "Not now",
            primaryStyle: WalkthroughButtonStyle? = nil,
            disabledBackground: Color = .white.opacity(0.22),
            secondaryColor: Color? = nil,
            showsPageIndicator: Bool = true,
            maximumDynamicTypeSize: DynamicTypeSize = .accessibility2,
            maxWidth: CGFloat = 560,
            horizontalPadding: CGFloat = 24,
            spacing: CGFloat = 12,
            layout: Layout = .stacked
        ) {
            self.nextTitle = nextTitle
            self.doneTitle = doneTitle
            self.skipTitle = skipTitle
            self.laterTitle = laterTitle
            self.primaryStyle = primaryStyle
            self.disabledBackground = disabledBackground
            self.secondaryColor = secondaryColor
            self.showsPageIndicator = showsPageIndicator
            self.maximumDynamicTypeSize = maximumDynamicTypeSize
            self.maxWidth = maxWidth
            self.horizontalPadding = horizontalPadding
            self.spacing = spacing
            self.layout = layout
        }
    }

    /// Horizontal alignment of a stock page's image, title and body.
    public enum ContentAlignment: Sendable, Equatable {
        /// Centered column (the legacy look and the default).
        case center
        /// Leading-aligned column, for a page that sits between leading-aligned
        /// host pages (set it through the step's `theme` override).
        case leading

        var horizontal: HorizontalAlignment { self == .leading ? .leading : .center }
        var text: TextAlignment { self == .leading ? .leading : .center }
        var frame: Alignment { self == .leading ? .leading : .center }
    }

    /// Motion intensity for scroll-driven parallax effects.
    public enum MotionStyle: Sendable, Equatable {
        case none
        case subtle
        case standard
    }

    public var background: Color
    public var accent: Color
    public var titleColor: Color
    public var bodyColor: Color
    public var titleFont: Font
    public var bodyFont: Font
    public var imageStyle: ImageStyle
    /// Styling for the circular (`ImageStyle.round`) image.
    public var circleStyle: CircleStyle
    public var motion: MotionStyle
    public var buttonCornerRadius: CGFloat
    /// Fill / label / corner for primary CTA buttons. `nil` keeps the legacy
    /// look (filled with `accent`, white label, `buttonCornerRadius`).
    public var actionButtonStyle: WalkthroughButtonStyle?
    /// Color of the unselected page-indicator dots. `nil` falls back to
    /// `titleColor` (rendered at 35% opacity, matching the legacy look).
    /// Fill behind the login page's text fields. `nil` keeps the system look.
    ///
    /// ⚠️ Optional WITH a default so this stays source-compatible: every existing
    /// caller constructs the theme without it and keeps working.
    public var fieldBackground: Color = Color.white.opacity(0.12)
    /// Text color inside the form fields. `nil` keeps the system color.
    public var fieldForeground: Color? = nil
    /// Placeholder color inside the form fields. `nil` keeps the system color.
    public var fieldPlaceholderColor: Color? = nil
    /// Font of the labels above the form fields (default `.caption`).
    public var fieldLabelFont: Font = .caption
    /// When `true` the sign-up and input pages draw the login page's filled
    /// field (`fieldBackground`, 44 pt, rounded) instead of the system
    /// `.roundedBorder` style, so every form in the walkthrough matches.
    public var usesFilledFields: Bool = false
    /// Navigation chrome (default `.cornerControls`, the legacy look).
    public var navigationStyle: NavigationStyle = .cornerControls
    /// Largest Dynamic Type size the walkthrough follows. `nil` (default)
    /// follows every size. A short, single-screen flow can cap it so a page's
    /// text and its control fit one screen at the largest sizes.
    public var maximumDynamicTypeSize: DynamicTypeSize? = nil
    /// Hide the page images at accessibility text sizes so the text and the
    /// controls keep the room (default `false`).
    public var hidesImagesAtAccessibilitySizes: Bool = false
    /// Alignment of the stock pages' image, title and body (default `.center`).
    public var contentAlignment: ContentAlignment = .center
    /// Side margin of the stock pages' content column (default 32 pt), so a
    /// page can line up with host pages that use a different margin.
    public var contentHorizontalPadding: CGFloat = 32

    public var pageIndicatorColor: Color?
    /// Color of the selected page-indicator dot. `nil` falls back to
    /// `titleColor` at full opacity.
    public var pageIndicatorSelectedColor: Color?
    /// Tint for the Next / Previous / Close controls. `nil` falls back to
    /// `titleColor`.
    public var navControlTint: Color?
    /// Adopt iOS 26 Liquid Glass chrome when available (falls back gracefully).
    public var usesLiquidGlass: Bool

    public init(
        background: Color = .black,
        accent: Color = .accentColor,
        titleColor: Color = .white,
        bodyColor: Color = .white.opacity(0.85),
        titleFont: Font = .system(size: 24, weight: .regular),
        bodyFont: Font = .body,
        imageStyle: ImageStyle = .round,
        circleStyle: CircleStyle = .default,
        motion: MotionStyle = .standard,
        buttonCornerRadius: CGFloat = 12,
        actionButtonStyle: WalkthroughButtonStyle? = nil,
        pageIndicatorColor: Color? = nil,
        pageIndicatorSelectedColor: Color? = nil,
        navControlTint: Color? = nil,
        usesLiquidGlass: Bool = true
    ) {
        self.background = background
        self.accent = accent
        self.titleColor = titleColor
        self.bodyColor = bodyColor
        self.titleFont = titleFont
        self.bodyFont = bodyFont
        self.imageStyle = imageStyle
        self.circleStyle = circleStyle
        self.motion = motion
        self.buttonCornerRadius = buttonCornerRadius
        self.actionButtonStyle = actionButtonStyle
        self.pageIndicatorColor = pageIndicatorColor
        self.pageIndicatorSelectedColor = pageIndicatorSelectedColor
        self.navControlTint = navControlTint
        self.usesLiquidGlass = usesLiquidGlass
    }

    /// The default theme.
    public static let `default` = WalkthroughTheme()

    // MARK: Resolved values

    /// The primary-button style to use, resolving the legacy fallback (filled
    /// with `accent`, white label, `buttonCornerRadius`) when none is set.
    public var resolvedActionButtonStyle: WalkthroughButtonStyle {
        actionButtonStyle
            ?? WalkthroughButtonStyle(
                background: accent,
                foreground: .white,
                cornerStyle: .radius(buttonCornerRadius)
            )
    }

    /// The bottom-bar style when `navigationStyle` is `.bottomBar`.
    public var bottomBarStyle: BottomBarStyle? {
        if case let .bottomBar(style) = navigationStyle { return style }
        return nil
    }

    /// Tint for the Next / Previous / Close controls (falls back to `titleColor`).
    public var resolvedNavControlTint: Color { navControlTint ?? titleColor }

    /// Selected page-indicator dot color (falls back to `titleColor`).
    public var resolvedPageIndicatorSelectedColor: Color {
        pageIndicatorSelectedColor ?? titleColor
    }
}

// MARK: - Environment

private struct WalkthroughThemeKey: EnvironmentKey {
    static let defaultValue = WalkthroughTheme.default
}

public extension EnvironmentValues {
    var walkthroughTheme: WalkthroughTheme {
        get { self[WalkthroughThemeKey.self] }
        set { self[WalkthroughThemeKey.self] = newValue }
    }
}

public extension View {
    /// Injects a `WalkthroughTheme` into the environment.
    func walkthroughTheme(_ theme: WalkthroughTheme) -> some View {
        environment(\.walkthroughTheme, theme)
    }
}
