import SwiftUI
import UIKit

// MARK: - Theme

/// Shared spacing, motion and corner values so every surface feels the same.
enum NewOSTheme {
    /// Interactive spring used by the glass, per the NewOS design spec.
    static let springy = Animation.spring(response: 0.36, dampingFraction: 0.72)
    /// A slower spring for panels that slide in.
    static let panel = Animation.spring(response: 0.46, dampingFraction: 0.82)
    /// App zoom-in.
    static let appOpen = Animation.spring(response: 0.42, dampingFraction: 0.78)
    /// App zoom-out.
    static let appClose = Animation.spring(response: 0.34, dampingFraction: 0.86)
    /// Jiggle for the Home Screen edit mode.
    static let jiggle = Animation.easeInOut(duration: 0.13).repeatForever(autoreverses: true)
    /// Slow wallpaper drift.
    static let wallpaper = Animation.easeInOut(duration: 18).repeatForever(autoreverses: true)

    static let cardRadius: CGFloat = 26
    static let smallRadius: CGFloat = 18
    static let iconRadius: CGFloat = 20

    /// Text and glyph colours that adapt to the glass mode.
    static func primary(_ dark: Bool) -> Color {
        dark ? Color.white.opacity(0.96) : Color.black.opacity(0.88)
    }

    static func secondary(_ dark: Bool) -> Color {
        dark ? Color.white.opacity(0.66) : Color.black.opacity(0.55)
    }

    static let accentGradient = LinearGradient(
        colors: [Color(red: 0.52, green: 0.78, blue: 1.00), Color(red: 0.76, green: 0.52, blue: 1.00)],
        startPoint: .topLeading,
        endPoint: .bottomTrailing
    )

    static let siriGradient = AngularGradient(
        gradient: Gradient(colors: [
            Color(red: 0.35, green: 0.62, blue: 1.00),
            Color(red: 0.72, green: 0.38, blue: 1.00),
            Color(red: 1.00, green: 0.42, blue: 0.72),
            Color(red: 1.00, green: 0.72, blue: 0.32),
            Color(red: 0.42, green: 0.95, blue: 0.72),
            Color(red: 0.35, green: 0.62, blue: 1.00)
        ]),
        center: .center
    )
}

// MARK: - Haptics

/// Small wrapper so the simulated OS can switch feedback off in Settings.
enum Haptics {
    static func impact(_ style: UIImpactFeedbackGenerator.FeedbackStyle, enabled: Bool) {
        guard enabled else { return }
        let generator = UIImpactFeedbackGenerator(style: style)
        generator.prepare()
        generator.impactOccurred()
    }

    static func selection(enabled: Bool) {
        guard enabled else { return }
        let generator = UISelectionFeedbackGenerator()
        generator.prepare()
        generator.selectionChanged()
    }

    static func notify(_ type: UINotificationFeedbackGenerator.FeedbackType, enabled: Bool) {
        guard enabled else { return }
        let generator = UINotificationFeedbackGenerator()
        generator.prepare()
        generator.notificationOccurred(type)
    }
}

// MARK: - Small shared helpers

extension View {
    /// Adds a soft drop shadow that suits the glass style.
    func softShadow(opacity: Double = 0.28, radius: CGFloat = 18, y: CGFloat = 10) -> some View {
        shadow(color: Color.black.opacity(opacity), radius: radius, x: 0, y: y)
    }
}
