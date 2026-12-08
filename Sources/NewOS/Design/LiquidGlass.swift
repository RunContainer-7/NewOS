import SwiftUI
import UIKit

// MARK: - Environment values

private struct GlassDarkModeKey: EnvironmentKey {
    static let defaultValue: Bool = true
}

private struct GlassIntensityKey: EnvironmentKey {
    static let defaultValue: Double = 1.0
}

extension EnvironmentValues {
    /// Dark glass (true) or light glass (false). Set once at the root.
    var glassDarkMode: Bool {
        get { self[GlassDarkModeKey.self] }
        set { self[GlassDarkModeKey.self] = newValue }
    }

    /// User controlled strength of the glass effect, 0.5 ... 1.5.
    var glassIntensity: Double {
        get { self[GlassIntensityKey.self] }
        set { self[GlassIntensityKey.self] = newValue }
    }
}

// MARK: - Layer 1: real blur

/// A `UIVisualEffectView` bridge. This is the only way to get a true
/// backdrop blur on iOS 15, and it matches the iOS 26 Liquid Glass look.
struct GlassBackground: UIViewRepresentable {
    var dark: Bool

    func makeUIView(context: Context) -> UIVisualEffectView {
        let view = UIVisualEffectView(effect: Self.blurEffect(dark: dark))
        view.isUserInteractionEnabled = false
        view.backgroundColor = .clear
        view.clipsToBounds = true
        return view
    }

    func updateUIView(_ uiView: UIVisualEffectView, context: Context) {
        uiView.effect = Self.blurEffect(dark: dark)
        uiView.isUserInteractionEnabled = false
    }

    static func blurEffect(dark: Bool) -> UIBlurEffect {
        let style: UIBlurEffect.Style = dark ? .systemUltraThinMaterialDark : .systemUltraThinMaterialLight
        return UIBlurEffect(style: style)
    }
}

// MARK: - The four glass layers

/// Backported Liquid Glass.
///
/// 1. A blurred, adaptive material backdrop.
/// 2. A top-down specular light sheen.
/// 3. A 1.2 pt angled refraction edge.
/// 4. Spring physics that scale and brighten the glass while it is pressed.
struct LiquidGlassModifier: ViewModifier {
    @Environment(\.glassDarkMode) private var darkMode
    @Environment(\.glassIntensity) private var environmentIntensity

    var cornerRadius: CGFloat = NewOSTheme.cardRadius
    /// Overrides the environment intensity for this one view.
    var intensity: Double? = nil
    var tint: Color = .clear
    var tintOpacity: Double = 0
    var interactive: Bool = true
    var borderWidth: CGFloat = 1.2
    var hasShadow: Bool = true
    /// Extra dark fill, useful for readable text over a busy wallpaper.
    var fillOpacity: Double = 0

    @State private var isPressed = false

    private var level: Double {
        max(0.4, min(1.8, intensity ?? environmentIntensity))
    }

    private var shape: RoundedRectangle {
        RoundedRectangle(cornerRadius: cornerRadius, style: .continuous)
    }

    func body(content: Content) -> some View {
        content
            .background(backdrop)
            .clipShape(shape)
            .overlay(edge)
            .overlay(pressHighlight)
            .shadow(color: Color.black.opacity(hasShadow ? 0.26 * level : 0),
                    radius: 22 * CGFloat(level),
                    x: 0,
                    y: 12 * CGFloat(level))
            .scaleEffect(isPressed ? 0.972 : 1)
            .brightness(isPressed ? 0.055 : 0)
            .animation(NewOSTheme.springy, value: isPressed)
            .simultaneousGesture(pressGesture, including: interactive ? .all : .none)
    }

    // Layer 1 + 2 live under the content.
    private var backdrop: some View {
        ZStack {
            GlassBackground(dark: darkMode)

            if fillOpacity > 0 {
                Color.black.opacity(darkMode ? fillOpacity : fillOpacity * 0.30)
            }

            if tintOpacity > 0 {
                tint.opacity(min(0.9, tintOpacity * level))
            }

            specularSheen
        }
    }

    private var specularSheen: some View {
        LinearGradient(
            stops: [
                .init(color: Color.white.opacity(0.28 * level), location: 0.0),
                .init(color: Color.white.opacity(0.10 * level), location: 0.30),
                .init(color: Color.white.opacity(0.0), location: 0.62)
            ],
            startPoint: .top,
            endPoint: .bottom
        )
        .blendMode(.plusLighter)
        .allowsHitTesting(false)
    }

    // Layer 3: the angled glass edge.
    private var edge: some View {
        shape.strokeBorder(
            LinearGradient(
                stops: [
                    .init(color: Color.white.opacity(min(1.0, 0.85 * level)), location: 0.0),
                    .init(color: Color.white.opacity(0.10), location: 0.5),
                    .init(color: Color.white.opacity(min(1.0, 0.40 * level)), location: 1.0)
                ],
                startPoint: .topLeading,
                endPoint: .bottomTrailing
            ),
            lineWidth: borderWidth
        )
        .allowsHitTesting(false)
    }

    // Layer 4: the brightening while pressed.
    private var pressHighlight: some View {
        shape
            .fill(Color.white.opacity(isPressed ? 0.10 : 0))
            .blendMode(.plusLighter)
            .allowsHitTesting(false)
    }

    private var pressGesture: some Gesture {
        DragGesture(minimumDistance: 0)
            .onChanged { _ in
                if !isPressed { isPressed = true }
            }
            .onEnded { _ in
                isPressed = false
            }
    }
}

// MARK: - Modifier sugar

extension View {
    /// Puts the backported Liquid Glass surface under this view.
    func liquidGlass(cornerRadius: CGFloat = NewOSTheme.cardRadius,
                     intensity: Double? = nil,
                     tint: Color = .clear,
                     tintOpacity: Double = 0,
                     fillOpacity: Double = 0,
                     interactive: Bool = true,
                     borderWidth: CGFloat = 1.2,
                     hasShadow: Bool = true) -> some View {
        modifier(LiquidGlassModifier(cornerRadius: cornerRadius,
                                     intensity: intensity,
                                     tint: tint,
                                     tintOpacity: tintOpacity,
                                     interactive: interactive,
                                     borderWidth: borderWidth,
                                     hasShadow: hasShadow,
                                     fillOpacity: fillOpacity))
    }
}

// MARK: - Card container

/// A padded glass card. Most NewOS surfaces are built from this.
struct LiquidGlassCard<Content: View>: View {
    var cornerRadius: CGFloat = NewOSTheme.cardRadius
    var intensity: Double? = nil
    var tint: Color = .clear
    var tintOpacity: Double = 0
    var interactive: Bool = true
    var padding: CGFloat = 16
    var fillOpacity: Double = 0
    let content: Content

    init(cornerRadius: CGFloat = NewOSTheme.cardRadius,
         intensity: Double? = nil,
         tint: Color = .clear,
         tintOpacity: Double = 0,
         interactive: Bool = true,
         padding: CGFloat = 16,
         fillOpacity: Double = 0,
         @ViewBuilder content: () -> Content) {
        self.cornerRadius = cornerRadius
        self.intensity = intensity
        self.tint = tint
        self.tintOpacity = tintOpacity
        self.interactive = interactive
        self.padding = padding
        self.fillOpacity = fillOpacity
        self.content = content()
    }

    var body: some View {
        content
            .padding(padding)
            .liquidGlass(cornerRadius: cornerRadius,
                         intensity: intensity,
                         tint: tint,
                         tintOpacity: tintOpacity,
                         fillOpacity: fillOpacity,
                         interactive: interactive)
    }
}

/// A very light glass row, used inside cards for secondary information.
struct GlassDivider: View {
    var body: some View {
        Rectangle()
            .fill(Color.white.opacity(0.14))
            .frame(height: 1)
            .allowsHitTesting(false)
    }
}
