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
            // Frost: a light blur of the wallpaper plus a white wash, so the
            // tile looks like glass and not like a painted button.
            RoundedRectangle(cornerRadius: radius, style: .continuous)
                .fill(.ultraThinMaterial)
                .environment(\.colorScheme, .light)

            RoundedRectangle(cornerRadius: radius, style: .continuous)
                .fill(
                    LinearGradient(
                        stops: [
                            .init(color: Color.white.opacity(0.42), location: 0.00),
                            .init(color: Color.white.opacity(0.24), location: 0.55),
                            .init(color: Color.white.opacity(0.14), location: 1.00)
                        ],
                        startPoint: .top,
                        endPoint: .bottom
                    )
                )

            RoundedRectangle(cornerRadius: radius, style: .continuous)
                .fill(
                    LinearGradient(
                        colors: [Color(red: 0.78, green: 0.94, blue: 1.00).opacity(0.22),
                                 Color(red: 0.30, green: 0.66, blue: 1.00).opacity(0.12)],
                        startPoint: .topLeading,
                        endPoint: .bottomTrailing
                    )
                )

            if app != .none {
                Image(systemName: app.glassGlyph.symbol)
                    .font(.system(size: glyphSize, weight: .medium))
                    .foregroundColor(.white)
                    .shadow(color: Color.black.opacity(0.32),
                            radius: max(0.8, size * 0.018),
                            x: 0,
                            y: max(0.7, size * 0.012))
            }
        }
        .frame(width: size, height: size)
        .clipShape(RoundedRectangle(cornerRadius: radius, style: .continuous))
        .overlay(rim)
        .shadow(color: Color.black.opacity(0.12),
                radius: size * 0.045,
                x: 0,
                y: size * 0.018)
    }

    private var glyphSize: CGFloat {
        app.glassGlyph.size * size / 100
    }

    private var rim: some View {
        RoundedRectangle(cornerRadius: radius, style: .continuous)
            .strokeBorder(
                LinearGradient(
                    stops: [
                        .init(color: Color.white.opacity(0.95), location: 0.00),
                        .init(color: Color.white.opacity(0.55), location: 0.30),
                        .init(color: Color.white.opacity(0.35), location: 0.70),
                        .init(color: Color.white.opacity(0.75), location: 1.00)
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
        case .compass: return ("location.north.circle.fill", 64)
        case .stocks: return ("chart.line.uptrend.xyaxis", 60)
        }
    }
}
