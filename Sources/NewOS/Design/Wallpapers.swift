import SwiftUI

// MARK: - Wallpaper model

/// One animated, multi-layered radial gradient wallpaper.
struct WallpaperStyle: Identifiable, Equatable {
    let id: Int
    let name: String
    /// Base gradient, top to bottom.
    let colors: [Color]
    /// Moving glow layers.
    let glowColors: [Color]
    /// Small accent used by widgets.
    let accent: Color

    static let defaultStyle = WallpaperStyle.all[0]

    static let all: [WallpaperStyle] = [
        WallpaperStyle(
            id: 3,
            name: "Sky Glass",
            colors: [
                Color(red: 0.16, green: 0.38, blue: 0.88),
                Color(red: 0.10, green: 0.64, blue: 0.76),
                Color(red: 0.03, green: 0.30, blue: 0.62)
            ],
            glowColors: [
                Color(red: 0.92, green: 1.00, blue: 1.00),
                Color(red: 0.32, green: 0.92, blue: 0.94),
                Color(red: 0.16, green: 0.50, blue: 1.00),
                Color(red: 0.62, green: 1.00, blue: 0.94)
            ],
            accent: Color(red: 0.48, green: 0.96, blue: 1.00)
        ),
        WallpaperStyle(
            id: 0,
            name: "Aurora Glass",
            colors: [
                Color(red: 0.23, green: 0.07, blue: 0.24),
                Color(red: 0.33, green: 0.11, blue: 0.42),
                Color(red: 0.04, green: 0.05, blue: 0.16)
            ],
            glowColors: [
                Color(red: 0.98, green: 0.34, blue: 0.62),
                Color(red: 0.56, green: 0.28, blue: 1.00),
                Color(red: 1.00, green: 0.42, blue: 0.30),
                Color(red: 0.22, green: 0.38, blue: 0.92)
            ],
            accent: Color(red: 0.82, green: 0.58, blue: 1.00)
        ),
        WallpaperStyle(
            id: 1,
            name: "Solar Dusk",
            colors: [
                Color(red: 0.16, green: 0.05, blue: 0.18),
                Color(red: 0.42, green: 0.10, blue: 0.26),
                Color(red: 0.12, green: 0.04, blue: 0.22)
            ],
            glowColors: [
                Color(red: 1.00, green: 0.42, blue: 0.28),
                Color(red: 1.00, green: 0.70, blue: 0.32),
                Color(red: 0.78, green: 0.24, blue: 0.66),
                Color(red: 0.36, green: 0.20, blue: 0.86)
            ],
            accent: Color(red: 1.00, green: 0.58, blue: 0.34)
        ),
        WallpaperStyle(
            id: 2,
            name: "Neon Lagoon",
            colors: [
                Color(red: 0.02, green: 0.13, blue: 0.16),
                Color(red: 0.03, green: 0.24, blue: 0.25),
                Color(red: 0.01, green: 0.10, blue: 0.18)
            ],
            glowColors: [
                Color(red: 0.20, green: 0.96, blue: 0.76),
                Color(red: 0.16, green: 0.66, blue: 1.00),
                Color(red: 0.94, green: 0.32, blue: 0.78),
                Color(red: 0.38, green: 1.00, blue: 0.52)
            ],
            accent: Color(red: 0.30, green: 1.00, blue: 0.78)
        )
    ]
}

// MARK: - Wallpaper view

/// A multi-layered radial gradient wallpaper with slow, breathing motion.
/// It is built from plain gradients so it runs on iOS 15 hardware.
struct MeshWallpaperView: View {
    let style: WallpaperStyle
    var animationEnabled: Bool = true

    @State private var drift: CGFloat = 0

    var body: some View {
        GeometryReader { geo in
            let size = geo.size
            let shortSide = min(size.width, size.height)
            let longSide = max(size.width, size.height)

            ZStack {
                // Layer 1: the base vertical gradient.
                LinearGradient(colors: style.colors, startPoint: .top, endPoint: .bottom)

                // Layer 2: big moving radial glows.
                glow(color: style.glowColors[0],
                     diameter: longSide * 1.05,
                     x: .init(x: -0.22 + drift * 0.16, y: -0.30 + drift * 0.10),
                     in: size)
                glow(color: style.glowColors[1],
                     diameter: longSide * 0.95,
                     x: .init(x: 0.30 - drift * 0.20, y: -0.10 - drift * 0.12),
                     in: size)
                glow(color: style.glowColors[2],
                     diameter: longSide * 0.85,
                     x: .init(x: -0.05 + drift * 0.22, y: 0.42 - drift * 0.14),
                     in: size)
                glow(color: style.glowColors[3],
                     diameter: longSide * 0.70,
                     x: .init(x: 0.34 - drift * 0.14, y: 0.36 + drift * 0.16),
                     in: size)

                // Layer 3: a bright soft core, like light behind glass.
                RadialGradient(
                    colors: [Color.white.opacity(0.24), Color.white.opacity(0.0)],
                    center: UnitPoint(x: 0.5 + drift * 0.06, y: 0.38),
                    startRadius: 0,
                    endRadius: shortSide * 0.78
                )
                .blendMode(.plusLighter)

                // Layer 4: depth vignette so the edges sink away.
                RadialGradient(
                    colors: [Color.clear, Color.black.opacity(0.38)],
                    center: .center,
                    startRadius: shortSide * 0.38,
                    endRadius: longSide * 0.80
                )
            }
            .frame(width: size.width, height: size.height)
            .clipped()
        }
        .ignoresSafeArea()
        .onAppear {
            guard animationEnabled else { return }
            withAnimation(NewOSTheme.wallpaper) {
                drift = 1
            }
        }
    }

    private func glow(color: Color, diameter: CGFloat, x: UnitPoint, in size: CGSize) -> some View {
        Circle()
            .fill(
                RadialGradient(
                    colors: [color.opacity(0.72), color.opacity(0.24), color.opacity(0.0)],
                    center: .center,
                    startRadius: 0,
                    endRadius: diameter * 0.5
                )
            )
            .frame(width: diameter, height: diameter)
            .blur(radius: 42)
            .blendMode(.screen)
            .position(x: x.x * size.width, y: x.y * size.height)
            .opacity(0.92)
    }
}
