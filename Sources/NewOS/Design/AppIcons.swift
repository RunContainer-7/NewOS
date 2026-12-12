import SwiftUI

/// iOS 27 "Clear" app icons: a frosted glass tile that picks up the wallpaper,
/// a bright edge and a white glyph. This is the clear icon mode of the real
/// system, so the Home Screen stays light instead of a wall of flat colour.
struct NewOSAppIcon: View {
    let app: NewOSAppID
    var size: CGFloat = 60

    private var radius: CGFloat { size * 0.232 }

    var body: some View {
        ZStack {
            RoundedRectangle(cornerRadius: radius, style: .continuous)
                .fill(.ultraThinMaterial)
                .environment(\.colorScheme, .light)

            RoundedRectangle(cornerRadius: radius, style: .continuous)
                .fill(
                    LinearGradient(
                        colors: [Color(red: 0.80, green: 0.94, blue: 1.00).opacity(0.30),
                                 Color(red: 0.55, green: 0.80, blue: 1.00).opacity(0.15),
                                 Color(red: 0.20, green: 0.52, blue: 0.90).opacity(0.10)],
                        startPoint: .topLeading,
                        endPoint: .bottomTrailing
                    )
                )

            RoundedRectangle(cornerRadius: radius, style: .continuous)
                .fill(
                    LinearGradient(colors: [Color.white.opacity(0.22), Color.white.opacity(0.02)],
                                   startPoint: .top,
                                   endPoint: .center)
                )

            if app != .none {
                Image(systemName: app.glassSymbol)
                    .font(.system(size: glyphSize, weight: .regular))
                    .foregroundColor(Color.white.opacity(0.97))
                    .shadow(color: Color.black.opacity(0.30),
                            radius: max(0.8, size * 0.030),
                            x: 0,
                            y: max(0.6, size * 0.020))
            }
        }
        .frame(width: size, height: size)
        .clipShape(RoundedRectangle(cornerRadius: radius, style: .continuous))
        .overlay(rim)
        .overlay(bottomShade)
        .shadow(color: Color.black.opacity(0.16),
                radius: size * 0.055,
                x: 0,
                y: size * 0.022)
    }

    private var glyphSize: CGFloat {
        app.glassSymbolSize * size / 100
    }

    private var rim: some View {
        RoundedRectangle(cornerRadius: radius, style: .continuous)
            .strokeBorder(
                LinearGradient(
                    stops: [
                        .init(color: Color.white.opacity(0.85), location: 0.00),
                        .init(color: Color.white.opacity(0.20), location: 0.35),
                        .init(color: Color.white.opacity(0.10), location: 0.70),
                        .init(color: Color.white.opacity(0.45), location: 1.00)
                    ],
                    startPoint: .topLeading,
                    endPoint: .bottomTrailing
                ),
                lineWidth: max(0.7, size * 0.012)
            )
            .allowsHitTesting(false)
    }

    private var bottomShade: some View {
        RoundedRectangle(cornerRadius: radius, style: .continuous)
            .fill(
                LinearGradient(
                    stops: [
                        .init(color: Color.clear, location: 0.60),
                        .init(color: Color.black.opacity(0.10), location: 1.00)
                    ],
                    startPoint: .top,
                    endPoint: .bottom
                )
            )
            .allowsHitTesting(false)
    }
}

// MARK: - Glyphs

private extension NewOSAppID {
    /// The white glyph inside the glass tile. Line symbols stay line symbols so
    /// the set reads like the real clear icons, not like a row of solid plates.
    var glassSymbol: String {
        switch self {
        case .none: return "questionmark"
        case .phone: return "phone.fill"
        case .messages: return "message.fill"
        case .mail: return "envelope"
        case .facetime: return "video.fill"
        case .appleIntelligence: return "sparkles"
        case .settings: return "gearshape.fill"
        case .safari: return "safari"
        case .calculator: return "plus.forwardslash.minus"
        case .notes: return "note.text"
        case .terminal: return "chevron.left.forwardslash.chevron.right"
        case .camera: return "camera.fill"
        case .photos: return "camera.macro"
        case .contacts: return "person.crop.circle"
        case .calendar: return "calendar"
        case .music: return "music.note"
        case .shortcuts: return "square.stack.3d.up.fill"
        case .clock: return "clock.fill"
        case .reminders: return "list.bullet"
        case .voiceMemos: return "waveform"
        case .files: return "folder.fill"
        case .maps: return "map.fill"
        case .weather: return "cloud.sun.fill"
        case .health: return "heart.fill"
        case .compass: return "location.north.line.fill"
        case .stocks: return "chart.line.uptrend.xyaxis"
        }
    }

    /// Glyph size in the 100 pt design space.
    var glassSymbolSize: CGFloat {
        switch self {
        case .phone, .messages, .facetime, .mail, .music: return 46
        case .photos, .settings, .camera, .health, .safari: return 52
        case .terminal, .calculator, .weather, .stocks: return 46
        case .clock, .compass, .reminders, .voiceMemos: return 50
        default: return 48
        }
    }
}
