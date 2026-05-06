//
//  AppTheme.swift
//  MConnect
//

import SwiftUI
import UIKit

enum AppTheme {
    enum Spacing {
        static let xs: CGFloat = 4
        static let sm: CGFloat = 8
        static let md: CGFloat = 12
        static let lg: CGFloat = 16
        static let xl: CGFloat = 20
        static let xxl: CGFloat = 28
    }

    enum Radius {
        static let sm: CGFloat = 10
        static let md: CGFloat = 14
        static let lg: CGFloat = 18
        static let xl: CGFloat = 22
    }

    /// Horizontal gutters for screen edges.
    static let screenPadding: CGFloat = Spacing.lg

    /// Shared form-field rhythm so Auth/Profile forms look unified.
    enum Field {
        static let labelSpacing: CGFloat = Spacing.xs + 2
        static let horizontalPadding: CGFloat = Spacing.md
        static let verticalPadding: CGFloat = Spacing.sm + 2
        static let cornerRadius: CGFloat = Radius.sm + 2
    }

    /// Vertical rhythm between sections so scroll screens feel consistent (Discover, Events, Profile).
    enum Layout {
        /// Space between major stacked blocks (carousel ↔ grouped list, Profile hero ↔ cards).
        static let sectionGap: CGFloat = Spacing.xl
        /// Eyebrow → title in a section header.
        static let headerEyebrowToTitle: CGFloat = Spacing.xs
        /// Space below a section header row before its content.
        static let headerToContent: CGFloat = Spacing.sm
        /// Related controls grouped under the nav (switcher ↔ hero, hero ↔ chips).
        static let headerClusterSpacing: CGFloat = Spacing.md
        /// Padding below the header cluster before the main feed.
        static let feedTopInset: CGFloat = Spacing.md
        /// Bottom inset for scroll content above the home indicator.
        static let scrollBottomInset: CGFloat = 12
        /// Discover category wash behind switcher + hero.
        static let discoverHeaderGradientHeight: CGFloat = 172
        /// Soft tint strip height at top of Profile.
        static let subtleHeaderGradientHeight: CGFloat = 48
        /// Events header wash behind hero + campus bar.
        static let eventsHeaderGradientHeight: CGFloat = 168
    }

    // MARK: - Surfaces (readability + cohesion)

    /// Card hairlines tuned per color scheme for clearer dark-mode separation.
    static let cardHairline = Color(
        UIColor { trait in
            UIColor.label.withAlphaComponent(trait.userInterfaceStyle == .dark ? 0.22 : 0.085)
        }
    )

    /// Soft accent washes for pills, banners, and chips on grouped backgrounds.
    enum AccentFillStrength {
        /// Large surfaces (event cards, gradient whispers).
        case whisper
        /// Demo banner, campus capsule, skill chips.
        case subtle
        /// Category badges, metadata pills, icon chips.
        case standard
        /// Avatar plates and emphasis.
        case bold

        fileprivate var opacity: CGFloat {
            switch self {
            case .whisper: return 0.05
            case .subtle: return 0.13
            case .standard: return 0.18
            case .bold: return 0.22
            }
        }
    }

    static func accentFill(_ accent: Color, strength: AccentFillStrength = .standard) -> Color {
        Color(
            UIColor { trait in
                let alpha = strength.opacity
                let adjusted = trait.userInterfaceStyle == .dark ? min(alpha * 1.25, 0.34) : alpha
                return UIColor(accent).withAlphaComponent(adjusted)
            }
        )
    }

    /// Maroon outline on auth/input cards — slightly stronger in dark mode.
    static let brandChromeOutline = Color(
        UIColor { trait in
            UIColor(brandMaroon).withAlphaComponent(trait.userInterfaceStyle == .dark ? 0.34 : 0.18)
        }
    )

    /// Text and icons on solid maroon fills (bubbles, badges, toolbar buttons).
    static let textOnBrand = Color.white

    /// Top-of-screen tint used behind nav + hero clusters (Discover, Events, Profile).
    static func headerWashAccent(_ accent: Color) -> Color {
        Color(
            UIColor { trait in
                let a: CGFloat = trait.userInterfaceStyle == .dark ? 0.20 : 0.10
                return UIColor(accent).withAlphaComponent(a)
            }
        )
    }

    /// Thin vertical rules between stat cells / compact columns.
    static let softStructuralDivider = Color(
        UIColor { trait in
            UIColor.label.withAlphaComponent(trait.userInterfaceStyle == .dark ? 0.22 : 0.10)
        }
    )

    /// Black-based shadows read correctly in light and dark (avoid `primary` tint, which inverts).
    static let elevatedSurfaceShadow = Color(
        UIColor { trait in
            trait.userInterfaceStyle == .dark
                ? UIColor.black.withAlphaComponent(0.50)
                : UIColor.black.withAlphaComponent(0.12)
        }
    )

    static let compactLiftShadow = Color(
        UIColor { trait in
            trait.userInterfaceStyle == .dark
                ? UIColor.black.withAlphaComponent(0.40)
                : UIColor.black.withAlphaComponent(0.09)
        }
    )

    /// Accent frame on horizontal profile rails.
    static func railCardOutline(_ accent: Color) -> Color {
        accent.opacity(0.4)
    }

    static let brandMaroon = Color(hex: "#6D0020")
    static let brandGray = Color(hex: "#C2C2C2")
    static let brandBlack = Color(hex: "#000000")
    static let brandWhite = Color(hex: "#FFFFFF")

    static let jobsColor = brandMaroon
    /// Distinct from maroon — slate-indigo for completed projects.
    static let projectsColor = Color(hex: "#2E3F66")
    /// Darker teal for readability on light backgrounds.
    static let teammatesColor = Color(hex: "#1F5959")
    /// Burnt amber for warmth + contrast.
    static let meetupsColor = Color(hex: "#8A4A12")

    /// Deadline urgency on Discover rows and highlights.
    static let urgent = Color(.systemRed)
    static let soon = Color(.systemOrange)

    static let brandHeroGradient = LinearGradient(
        colors: [brandMaroon, Color(hex: "#471018")],
        startPoint: .topLeading,
        endPoint: .bottomTrailing
    )

    static func categoryColor(for segment: DiscoverSegment) -> Color {
        switch segment {
        case .jobs: jobsColor
        case .projects: projectsColor
        case .teammates: teammatesColor
        case .meetups: meetupsColor
        }
    }

    private static func categoryGradientDeep(for segment: DiscoverSegment) -> Color {
        switch segment {
        case .jobs: Color(hex: "#4A0014")
        case .projects: Color(hex: "#1E2E52")
        case .teammates: Color(hex: "#143F3F")
        case .meetups: Color(hex: "#5C340C")
        }
    }

    static func categoryGradient(for segment: DiscoverSegment) -> LinearGradient {
        let base = categoryColor(for: segment)
        let deep = categoryGradientDeep(for: segment)
        return LinearGradient(colors: [base, deep], startPoint: .topLeading, endPoint: .bottomTrailing)
    }

    static let displayTitle = Font.system(size: 30, weight: .bold, design: .rounded)
    static let sectionTitle = Font.system(size: 22, weight: .semibold, design: .rounded)
    static let eyebrow = Font.system(size: 12, weight: .semibold, design: .rounded)

    /// Detail screens (project photo strip, conditional BrandHero heights).
    enum DetailHero {
        static let projectPhotoHeight: CGFloat = 220
        static let brandHeroWhenProjectImagePresent: CGFloat = 160
        static let brandHeroWhenNoProjectImage: CGFloat = 260
        static let brandHeroSlotHeight: CGFloat = 112
    }

    /// Pill text truncation helper (~22 chars max per plan).
    static func truncatedPillText(_ raw: String, maxChars: Int = 22) -> String {
        guard raw.count > maxChars else { return raw }
        let idx = raw.index(raw.startIndex, offsetBy: maxChars - 1)
        return String(raw[..<idx]) + "…"
    }
}

private extension Color {
    init(hex: String) {
        let sanitized = hex.trimmingCharacters(in: CharacterSet.alphanumerics.inverted)
        var int: UInt64 = 0
        Scanner(string: sanitized).scanHexInt64(&int)
        let a, r, g, b: UInt64
        switch sanitized.count {
        case 8:
            (a, r, g, b) = (int >> 24, int >> 16 & 0xff, int >> 8 & 0xff, int & 0xff)
        case 6:
            (a, r, g, b) = (255, int >> 16, int >> 8 & 0xff, int & 0xff)
        default:
            (a, r, g, b) = (255, 109, 0, 32)
        }
        self.init(.sRGB, red: Double(r) / 255, green: Double(g) / 255, blue: Double(b) / 255, opacity: Double(a) / 255)
    }
}
