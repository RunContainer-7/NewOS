import SwiftUI

/// iOS 27 "Clear" app icons: a frosted glass tile that picks up the wallpaper,
/// a bright edge and a large white glyph. This is the clear icon mode of the
/// real system, so the Home Screen reads as one sheet of glass, not a wall of
/// flat colour plates.
struct NewOSAppIcon: View {
    let app: NewOSAppID
    var size: CGFloat = 60

    private var radius: CGFloat { size * 0.232 }

    var body: some View {
        ZStack {
            // Frost: a dark blur of the wallpaper with a small white lift, so
            // the tile reads as grey glass over a bright wallpaper.
            RoundedRectangle(cornerRadius: radius, style: .continuous)
                .fill(.ultraThinMaterial)
                .environment(\.colorScheme, .dark)

            RoundedRectangle(cornerRadius: radius, style: .continuous)
                .fill(
                    LinearGradient(
                        stops: [
                            .init(color: Color.white.opacity(0.16), location: 0.00),
                            .init(color: Color.white.opacity(0.05), location: 0.55),
                            .init(color: Color.white.opacity(0.00), location: 1.00)
                        ],
                        startPoint: .top,
                        endPoint: .bottom
                    )
                )

            RoundedRectangle(cornerRadius: radius, style: .continuous)
                .fill(
                    LinearGradient(
                        colors: [Color(red: 0.86, green: 0.97, blue: 1.00).opacity(0.08),
                                 Color(red: 0.56, green: 0.86, blue: 1.00).opacity(0.04)],
                        startPoint: .topLeading,
                        endPoint: .bottomTrailing
                    )
                )

            // Inner top highlight: a soft band of light that fades down, so the
            // tile has a glass edge instead of a flat fill.
            LinearGradient(
                colors: [Color.white.opacity(0.30), Color.white.opacity(0.0)],
                startPoint: .top,
                endPoint: .bottom
            )
            .frame(height: size * 0.34)
            .offset(y: -size * 0.33)
            .allowsHitTesting(false)

            glyph
        }
        .frame(width: size, height: size)
        .clipShape(RoundedRectangle(cornerRadius: radius, style: .continuous))
        .overlay(rim)
        .shadow(color: Color.black.opacity(0.10),
                radius: size * 0.035,
                x: 0,
                y: size * 0.014)
    }

    private var glyphSize: CGFloat {
        app.glassGlyph.size * size / 100
    }

    @ViewBuilder
    private var glyph: some View {
        if app == .calendar {
            CalendarAppGlyph(size: size)
        } else if app == .clock {
            ClockAppGlyph(size: size)
        } else if app != .none {
            Image(systemName: app.glassGlyph.symbol)
                .font(.system(size: glyphSize, weight: .medium))
                .foregroundColor(.white)
                .shadow(color: Color.black.opacity(0.50),
                        radius: max(0.6, size * 0.012),
                        x: 0,
                        y: max(0.7, size * 0.010))
        }
    }

    private var rim: some View {
        RoundedRectangle(cornerRadius: radius, style: .continuous)
            .strokeBorder(
                LinearGradient(
                    stops: [
                        .init(color: Color.white.opacity(0.80), location: 0.00),
                        .init(color: Color.white.opacity(0.35), location: 0.30),
                        .init(color: Color.white.opacity(0.18), location: 0.70),
                        .init(color: Color.white.opacity(0.48), location: 1.00)
                    ],
                    startPoint: .topLeading,
                    endPoint: .bottomTrailing
                ),
                lineWidth: max(0.8, size * 0.014)
            )
            .allowsHitTesting(false)
    }
}

// MARK: - Live app glyphs

/// A white page with the weekday and today's date, like the iOS Calendar icon.
private struct CalendarAppGlyph: View {
    let size: CGFloat

    private var now: Date { Date() }

    var body: some View {
        VStack(spacing: 0) {
            Text(now.formatted(.dateTime.weekday(.abbreviated)).uppercased())
                .font(.system(size: size * 0.105, weight: .bold))
                .kerning(0.2)
                .foregroundColor(Color(red: 0.93, green: 0.22, blue: 0.18))
                .frame(maxWidth: .infinity)
                .padding(.top, size * 0.045)

            Text(now.formatted(.dateTime.day()))
                .font(.system(size: size * 0.29, weight: .medium))
                .foregroundColor(Color(red: 0.16, green: 0.18, blue: 0.22))
                .frame(maxWidth: .infinity, maxHeight: .infinity)
        }
        .frame(width: size * 0.64, height: size * 0.64)
        .background(Color(white: 0.98))
        .clipShape(RoundedRectangle(cornerRadius: size * 0.12, style: .continuous))
        .overlay(
            RoundedRectangle(cornerRadius: size * 0.12, style: .continuous)
                .strokeBorder(Color.black.opacity(0.08), lineWidth: 0.5)
        )
        .shadow(color: .black.opacity(0.25), radius: size * 0.02, y: size * 0.01)
    }
}

/// A white clock face with the real time, like the iOS Clock icon.
private struct ClockAppGlyph: View {
    let size: CGFloat

    var body: some View {
        TimelineView(.periodic(from: Date(), by: 60)) { context in
            let calendar = Calendar.current
            let minute = calendar.component(.minute, from: context.date)
            let hour = calendar.component(.hour, from: context.date)
            let minuteAngle = Double(minute) / 60 * 360
            let hourAngle = Double(hour % 12) / 12 * 360 + Double(minute) / 60 * 30
            let face = size * 0.64

            ZStack {
                Circle().fill(Color(white: 0.99))

                ForEach(0..<12, id: \.self) { index in
                    Capsule()
                        .fill(Color(white: 0.62))
                        .frame(width: size * 0.010, height: size * 0.030)
                        .offset(y: -face * 0.38)
                        .rotationEffect(.degrees(Double(index) * 30))
                }

                hand(angle: hourAngle, length: 0.15, width: size * 0.024)
                hand(angle: minuteAngle, length: 0.22, width: size * 0.016)

                Circle()
                    .fill(Color(red: 0.95, green: 0.42, blue: 0.22))
                    .frame(width: size * 0.030, height: size * 0.030)
            }
            .frame(width: face, height: face)
            .shadow(color: .black.opacity(0.25), radius: size * 0.02, y: size * 0.01)
        }
    }

    private func hand(angle: Double, length: CGFloat, width: CGFloat) -> some View {
        VStack(spacing: 0) {
            Spacer(minLength: 0)
            Capsule()
                .fill(Color(white: 0.20))
                .frame(width: width, height: size * length)
        }
        .rotationEffect(.degrees(angle + 180))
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
