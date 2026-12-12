import SwiftUI

/// iOS 27 "Clear" app icons. A dark glass tile that takes its colour from the
/// wallpaper, a fine bright edge, and a white glyph with a soft metal sheen.
/// This is the all-clear look of the real system, so the Home Screen reads as
/// one sheet of glass instead of a wall of flat colour plates.
struct NewOSAppIcon: View {
    let app: NewOSAppID
    var size: CGFloat = 60

    private var radius: CGFloat { size * 0.232 }

    var body: some View {
        ZStack {
            // The glass. The dark material keeps the tile a little darker
            // than the wallpaper, as in the clear icon mode of iOS 27.
            RoundedRectangle(cornerRadius: radius, style: .continuous)
                .fill(.ultraThinMaterial)
                .environment(\.colorScheme, .dark)

            RoundedRectangle(cornerRadius: radius, style: .continuous)
                .fill(Color.black.opacity(0.16))

            // A cool reflection from the blue wallpaper, stronger at the top.
            RoundedRectangle(cornerRadius: radius, style: .continuous)
                .fill(
                    LinearGradient(
                        stops: [
                            .init(color: Color(red: 0.78, green: 0.93, blue: 1.00).opacity(0.16), location: 0.00),
                            .init(color: Color(red: 0.52, green: 0.80, blue: 1.00).opacity(0.05), location: 0.46),
                            .init(color: Color.black.opacity(0.08), location: 1.00)
                        ],
                        startPoint: .top,
                        endPoint: .bottom
                    )
                )

            // The inner top highlight. iOS 27 uses a vertical light angle, so
            // the brightest edge sits on the top rim and fades down.
            LinearGradient(
                colors: [Color.white.opacity(0.26), Color.white.opacity(0.0)],
                startPoint: .top,
                endPoint: .bottom
            )
            .frame(height: size * 0.30)
            .offset(y: -size * 0.35)
            .allowsHitTesting(false)

            glyph
        }
        .frame(width: size, height: size)
        .clipShape(RoundedRectangle(cornerRadius: radius, style: .continuous))
        .overlay(rim)
        .shadow(color: Color.black.opacity(0.16),
                radius: size * 0.045,
                x: 0,
                y: size * 0.018)
    }

    private var glyphSize: CGFloat {
        app.glassGlyph.size * size / 100
    }

    @ViewBuilder
    private var glyph: some View {
        if app == .calendar {
            ClearCalendarGlyph(size: size)
        } else if app == .clock {
            ClearClockGlyph(size: size)
        } else if app != .none {
            Image(systemName: app.glassGlyph.symbol)
                .font(.system(size: glyphSize, weight: .semibold))
                .foregroundStyle(
                    LinearGradient(
                        colors: [Color.white,
                                 Color(red: 0.90, green: 0.93, blue: 0.97),
                                 Color(red: 0.74, green: 0.78, blue: 0.84)],
                        startPoint: .top,
                        endPoint: .bottom
                    )
                )
                .shadow(color: Color.black.opacity(0.55),
                        radius: max(0.6, size * 0.014),
                        x: 0,
                        y: max(0.8, size * 0.012))
        }
    }

    private var rim: some View {
        ZStack {
            // The darker outer edge that iOS 27 adds for depth.
            RoundedRectangle(cornerRadius: radius, style: .continuous)
                .strokeBorder(Color.black.opacity(0.34),
                              lineWidth: max(0.8, size * 0.014))

            // The bright refraction edge, strongest on the top-left.
            RoundedRectangle(cornerRadius: radius, style: .continuous)
                .strokeBorder(
                    LinearGradient(
                        stops: [
                            .init(color: Color.white.opacity(0.72), location: 0.00),
                            .init(color: Color.white.opacity(0.28), location: 0.26),
                            .init(color: Color.white.opacity(0.08), location: 0.62),
                            .init(color: Color.white.opacity(0.30), location: 1.00)
                        ],
                        startPoint: .topLeading,
                        endPoint: .bottomTrailing
                    ),
                    lineWidth: max(0.7, size * 0.010)
                )
        }
        .allowsHitTesting(false)
    }
}

// MARK: - Live glyphs

/// The clear Calendar icon: the weekday and the real date in white on the
/// glass tile. The clear style drops the red banner and the white page.
private struct ClearCalendarGlyph: View {
    let size: CGFloat

    private var now: Date { Date() }

    var body: some View {
        VStack(spacing: -size * 0.015) {
            Text(now.formatted(.dateTime.weekday(.abbreviated)).uppercased())
                .font(.system(size: size * 0.115, weight: .semibold))
                .kerning(0.4)
                .foregroundColor(Color.white.opacity(0.68))

            Text(now.formatted(.dateTime.day()))
                .font(.system(size: size * 0.31, weight: .semibold))
                .foregroundStyle(
                    LinearGradient(colors: [.white, Color(white: 0.74)],
                                   startPoint: .top, endPoint: .bottom)
                )
        }
        .shadow(color: .black.opacity(0.45), radius: size * 0.012, y: size * 0.010)
    }
}

/// The clear Clock icon: a white face with the real hands.
private struct ClearClockGlyph: View {
    let size: CGFloat

    var body: some View {
        TimelineView(.periodic(from: Date(), by: 60)) { context in
            let calendar = Calendar.current
            let minute = calendar.component(.minute, from: context.date)
            let hour = calendar.component(.hour, from: context.date)
            let minuteAngle = Double(minute) / 60 * 360
            let hourAngle = Double(hour % 12) / 12 * 360 + Double(minute) / 60 * 30
            let face = size * 0.66

            ZStack {
                Circle().fill(Color(white: 0.98))

                ForEach(0..<12, id: \.self) { index in
                    Capsule()
                        .fill(Color(white: 0.66))
                        .frame(width: size * 0.009, height: size * 0.027)
                        .offset(y: -face * 0.39)
                        .rotationEffect(.degrees(Double(index) * 30))
                }

                hourHand(angle: hourAngle, face: face)
                minuteHand(angle: minuteAngle, face: face)

                Circle()
                    .fill(Color(red: 0.96, green: 0.43, blue: 0.22))
                    .frame(width: size * 0.028, height: size * 0.028)
            }
            .frame(width: face, height: face)
            .overlay(Circle().strokeBorder(Color.black.opacity(0.10), lineWidth: 0.6))
            .shadow(color: .black.opacity(0.28), radius: size * 0.018, y: size * 0.010)
        }
    }

    private func hourHand(angle: Double, face: CGFloat) -> some View {
        VStack(spacing: 0) {
            Spacer(minLength: 0)
            Capsule()
                .fill(Color(white: 0.16))
                .frame(width: face * 0.055, height: face * 0.27)
        }
        .rotationEffect(.degrees(angle + 180))
    }

    private func minuteHand(angle: Double, face: CGFloat) -> some View {
        VStack(spacing: 0) {
            Spacer(minLength: 0)
            Capsule()
                .fill(Color(white: 0.16))
                .frame(width: face * 0.036, height: face * 0.40)
        }
        .rotationEffect(.degrees(angle + 180))
    }
}

// MARK: - Glyphs

private extension NewOSAppID {
    /// The white glyph and its size in the 100 pt design space.
    var glassGlyph: (symbol: String, size: CGFloat) {
        switch self {
        case .none: return ("questionmark", 56)
        case .phone: return ("phone.fill", 56)
        case .messages: return ("message.fill", 58)
        case .mail: return ("envelope", 57)
        case .facetime: return ("video.fill", 58)
        case .appleIntelligence: return ("sparkles", 62)
        case .settings: return ("gearshape.fill", 64)
        case .safari: return ("safari", 66)
        case .calculator: return ("plus.forwardslash.minus", 60)
        case .notes: return ("note.text", 60)
        case .terminal: return ("chevron.left.forwardslash.chevron.right", 56)
        case .camera: return ("camera.fill", 58)
        case .photos: return ("camera.macro", 62)
        case .contacts: return ("person.crop.circle", 62)
        case .calendar: return ("calendar", 60)
        case .music: return ("music.note", 56)
        case .shortcuts: return ("square.on.square", 58)
        case .clock: return ("clock.fill", 64)
        case .reminders: return ("list.bullet", 62)
        case .voiceMemos: return ("waveform", 60)
        case .files: return ("folder.fill", 60)
        case .maps: return ("map.fill", 56)
        case .weather: return ("cloud.sun.fill", 60)
        case .health: return ("heart.fill", 62)
        case .compass: return ("location.north.line.fill", 60)
        case .stocks: return ("chart.line.uptrend.xyaxis", 58)
        }
    }
}
