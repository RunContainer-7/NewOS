import SwiftUI

/// iOS 27 "Clear" app icons: a frosted glass tile that picks up the wallpaper,
/// a bright edge and a large white glyph. This is the clear icon mode of the
/// real system, so the Home Screen reads as one sheet of light, not a wall of
/// flat colour plates.
struct NewOSAppIcon: View {
    let app: NewOSAppID
    var size: CGFloat = 60

    private var radius: CGFloat { size * 0.232 }

    var body: some View {
        ZStack {
            // Frost: a dark blur of the wallpaper plus a small white lift, so
            // the tile reads as grey glass over a bright wallpaper, the way
            // the clear icon mode does.
            RoundedRectangle(cornerRadius: radius, style: .continuous)
                .fill(.ultraThinMaterial)
                .environment(\.colorScheme, .dark)

            RoundedRectangle(cornerRadius: radius, style: .continuous)
                .fill(
                    LinearGradient(
                        stops: [
                            .init(color: Color.white.opacity(0.20), location: 0.00),
                            .init(color: Color.white.opacity(0.12), location: 0.55),
                            .init(color: Color.white.opacity(0.06), location: 1.00)
                        ],
                        startPoint: .top,
                        endPoint: .bottom
                    )
                )

            RoundedRectangle(cornerRadius: radius, style: .continuous)
                .fill(
                    LinearGradient(
                        colors: [Color(red: 0.86, green: 0.97, blue: 1.00).opacity(0.08),
                                 Color(red: 0.56, green: 0.86, blue: 1.00).opacity(0.05)],
                        startPoint: .topLeading,
                        endPoint: .bottomTrailing
                    )
                )

            if app != .none {
                Image(systemName: app.glassGlyph.symbol)
                    .font(.system(size: glyphSize, weight: .medium))
                    .foregroundColor(.white)
                    .shadow(color: Color.black.opacity(0.50),
                            radius: max(0.6, size * 0.012),
                            x: 0,
                            y: max(0.7, size * 0.010))
            }
        }
        .frame(width: size, height: size)
        .clipShape(RoundedRectangle(cornerRadius: radius, style: .continuous))
        .overlay(rim)
        .shadow(color: Color.black.opacity(0.09),
                radius: size * 0.035,
                x: 0,
                y: size * 0.014)
    }

    private var glyphSize: CGFloat {
        app.glassGlyph.size * size / 100
    }

    private var rim: some View {
        RoundedRectangle(cornerRadius: radius, style: .continuous)
            .strokeBorder(
                LinearGradient(
                    stops: [
                        .init(color: Color.white.opacity(0.60), location: 0.00),
                        .init(color: Color.white.opacity(0.28), location: 0.30),
                        .init(color: Color.white.opacity(0.16), location: 0.70),
                        .init(color: Color.white.opacity(0.42), location: 1.00)
                    ],
                    startPoint: .topLeading,
                    endPoint: .bottomTrailing
                ),
                lineWidth: max(0.8, size * 0.013)
            )
            .allowsHitTesting(false)
    }
}

// MARK: - Glyphs

private extension NewOSAppID {
    /// The white glyph and its size in the 100 pt design space. The glyph fills
    /// about two thirds of the tile, as in the clear icon reference.
    var glassGlyph: (symbol: String, size: CGFloat) {
        switch self {
        case .none: return ("questionmark", 56)
        case .phone: return ("phone.fill", 58)
        case .messages: return ("message.fill", 58)
        case .mail: return ("envelope", 58)
        case .facetime: return ("video.fill", 58)
        case .appleIntelligence: return ("sparkles", 64)
        case .settings: return ("gearshape.fill", 66)
        case .safari: return ("safari", 68)
        case .calculator: return ("plus.forwardslash.minus", 62)
        case .notes: return ("note.text", 62)
        case .terminal: return ("chevron.left.forwardslash.chevron.right", 58)
        case .camera: return ("camera.fill", 60)
        case .photos: return ("camera.macro", 64)
        case .contacts: return ("person.crop.circle", 64)
        case .calendar: return ("calendar", 62)
        case .music: return ("music.note", 58)
        case .shortcuts: return ("square.on.square", 60)
        case .clock: return ("clock.fill", 66)
        case .reminders: return ("list.bullet", 64)
        case .voiceMemos: return ("waveform", 62)
        case .files: return ("folder.fill", 62)
        case .maps: return ("map.fill", 58)
        case .weather: return ("cloud.sun.fill", 62)
        case .health: return ("heart.fill", 64)
        case .compass: return ("location.north.line.fill", 62)
        case .stocks: return ("chart.line.uptrend.xyaxis", 60)
        }
    }
}
