import SwiftUI

// MARK: - Brand Colors (adaptive light / dark)

extension Color {

    // ── Backgrounds ─────────────────────────────────────────────────────────

    /// Page background — off-white (light) / espresso black (dark)
    static let brewBackground = Color(UIColor { tc in
        tc.userInterfaceStyle == .dark
            ? UIColor(red: 0.10, green: 0.08, blue: 0.07, alpha: 1)
            : UIColor(red: 0.98, green: 0.96, blue: 0.93, alpha: 1)
    })

    /// Card / surface background — near-white (light) / dark roast (dark)
    static let brewCard = Color(UIColor { tc in
        tc.userInterfaceStyle == .dark
            ? UIColor(red: 0.17, green: 0.14, blue: 0.11, alpha: 1)
            : UIColor(red: 1.00, green: 0.99, blue: 0.97, alpha: 1)
    })

    /// Input field background — pure white (light) / slightly lighter dark (dark)
    static let brewInputBg = Color(UIColor { tc in
        tc.userInterfaceStyle == .dark
            ? UIColor(red: 0.20, green: 0.17, blue: 0.14, alpha: 1)
            : UIColor(red: 1.00, green: 1.00, blue: 1.00, alpha: 0.92)
    })

    // ── Accent ───────────────────────────────────────────────────────────────

    /// Primary brown accent — deep coffee (light) / golden coffee (dark)
    static let brewBrown = Color(UIColor { tc in
        tc.userInterfaceStyle == .dark
            ? UIColor(red: 0.82, green: 0.60, blue: 0.38, alpha: 1)
            : UIColor(red: 0.44, green: 0.31, blue: 0.22, alpha: 1)
    })

    /// Warm mid-tone tan
    static let brewTan = Color(UIColor { tc in
        tc.userInterfaceStyle == .dark
            ? UIColor(red: 0.56, green: 0.45, blue: 0.34, alpha: 1)
            : UIColor(red: 0.82, green: 0.68, blue: 0.52, alpha: 1)
    })

    // ── Text ─────────────────────────────────────────────────────────────────

    /// Primary text — near black (light) / warm cream (dark)
    static let brewText = Color(UIColor { tc in
        tc.userInterfaceStyle == .dark
            ? UIColor(red: 0.95, green: 0.92, blue: 0.88, alpha: 1)
            : UIColor(red: 0.18, green: 0.13, blue: 0.09, alpha: 1)
    })

    /// Secondary / caption text — mid-brown (light) / warm gray (dark)
    static let brewSecondary = Color(UIColor { tc in
        tc.userInterfaceStyle == .dark
            ? UIColor(red: 0.65, green: 0.59, blue: 0.53, alpha: 1)
            : UIColor(red: 0.52, green: 0.44, blue: 0.36, alpha: 1)
    })

    // ── Separator ────────────────────────────────────────────────────────────

    /// Subtle separator / divider
    static let brewSeparator = Color(UIColor { tc in
        tc.userInterfaceStyle == .dark
            ? UIColor(red: 0.28, green: 0.23, blue: 0.18, alpha: 1)
            : UIColor(red: 0.88, green: 0.82, blue: 0.74, alpha: 1)
    })
}

// MARK: - Typography helpers

extension Font {
    static let brewLargeTitle = Font.system(size: 34, weight: .bold,     design: .rounded)
    static let brewTitle      = Font.system(size: 24, weight: .semibold, design: .rounded)
    static let brewHeadline   = Font.system(size: 17, weight: .semibold, design: .rounded)
    static let brewBody       = Font.system(size: 16, weight: .regular,  design: .rounded)
    static let brewCaption    = Font.system(size: 13, weight: .regular,  design: .rounded)
    static let brewTimer      = Font.system(size: 60, weight: .light,    design: .monospaced)
}

// MARK: - Reusable Button Styles

struct BrewPrimaryButtonStyle: ButtonStyle {
    var isEnabled: Bool = true

    func makeBody(configuration: Configuration) -> some View {
        configuration.label
            .font(.brewHeadline)
            .foregroundColor(.white)
            .frame(maxWidth: .infinity)
            .padding(.vertical, 16)
            .background(
                RoundedRectangle(cornerRadius: 14, style: .continuous)
                    .fill(isEnabled ? Color.brewBrown : Color.brewSecondary.opacity(0.4))
            )
            .scaleEffect(configuration.isPressed ? 0.97 : 1.0)
            .animation(.spring(response: 0.2), value: configuration.isPressed)
    }
}

struct BrewSecondaryButtonStyle: ButtonStyle {
    func makeBody(configuration: Configuration) -> some View {
        configuration.label
            .font(.brewHeadline)
            .foregroundColor(.brewBrown)
            .frame(maxWidth: .infinity)
            .padding(.vertical, 16)
            .background(
                RoundedRectangle(cornerRadius: 14, style: .continuous)
                    .stroke(Color.brewBrown, lineWidth: 1.5)
            )
            .scaleEffect(configuration.isPressed ? 0.97 : 1.0)
            .animation(.spring(response: 0.2), value: configuration.isPressed)
    }
}
