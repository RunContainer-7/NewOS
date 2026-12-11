import SwiftUI

/// iOS 26/27 style app icons: a squircle, layered colour, a glass edge and a
/// soft drop shadow. Everything is drawn in code so it stays sharp at any size.
struct NewOSAppIcon: View {
    let app: NewOSAppID
    var size: CGFloat = 60

    private var radius: CGFloat { size * 0.2237 }

    var body: some View {
        ZStack {
            art
                .frame(width: 100, height: 100)
                .scaleEffect(size / 100)
                .frame(width: size, height: size)
                .clipShape(RoundedRectangle(cornerRadius: radius, style: .continuous))
                .overlay(
                    RoundedRectangle(cornerRadius: radius, style: .continuous)
                        .strokeBorder(
                            LinearGradient(
                                colors: [Color.white.opacity(0.45), Color.white.opacity(0.06), Color.white.opacity(0.22)],
                                startPoint: .topLeading,
                                endPoint: .bottomTrailing
                            ),
                            lineWidth: max(0.6, size * 0.012)
                        )
                )
                .overlay(
                    RoundedRectangle(cornerRadius: radius, style: .continuous)
                        .fill(
                            LinearGradient(
                                colors: [Color.white.opacity(0.20), Color.white.opacity(0.0)],
                                startPoint: .top,
                                endPoint: .center
                            )
                        )
                        .blendMode(.plusLighter)
                        .allowsHitTesting(false)
                )
                .overlay(
                    // iOS 27 highlights sit at the top and the bottom edge.
                    RoundedRectangle(cornerRadius: radius, style: .continuous)
                        .strokeBorder(
                            LinearGradient(
                                stops: [
                                    .init(color: Color.white.opacity(0.0), location: 0.0),
                                    .init(color: Color.white.opacity(0.0), location: 0.52),
                                    .init(color: Color.white.opacity(0.34), location: 0.86),
                                    .init(color: Color.white.opacity(0.0), location: 1.0)
                                ],
                                startPoint: .top,
                                endPoint: .bottom
                            ),
                            lineWidth: max(0.8, size * 0.018)
                        )
                        .allowsHitTesting(false)
                )
                .shadow(color: Color.black.opacity(0.30), radius: size * 0.10, x: 0, y: size * 0.045)
        }
        .frame(width: size, height: size)
    }

    @ViewBuilder
    private var art: some View {
        switch app {
        case .phone: PhoneIconArt()
        case .messages: MessagesIconArt()
        case .mail: MailIconArt()
        case .facetime: FaceTimeIconArt()
        case .appleIntelligence: IntelligenceIconArt()
        case .safari: SafariIconArt()
        case .photos: PhotosIconArt()
        case .camera: CameraIconArt()
        case .settings: SettingsIconArt()
        case .notes: NotesIconArt()
        case .calculator: CalculatorIconArt()
        case .terminal: TerminalIconArt()
        case .contacts: ContactsIconArt()
        case .calendar: CalendarIconArt()
        case .music: MusicIconArt()
        case .shortcuts: ShortcutsIconArt()
        case .clock: ClockIconArt()
        case .reminders: RemindersIconArt()
        case .voiceMemos: VoiceMemosIconArt()
        case .files: FilesIconArt()
        case .maps: MapsIconArt()
        case .weather: WeatherIconArt()
        case .health: HealthIconArt()
        case .compass: CompassIconArt()
        case .stocks: StocksIconArt()
        case .none: Color.clear
        }
    }
}

// MARK: - Phone

private struct PhoneIconArt: View {
    var body: some View {
        ZStack {
            LinearGradient(colors: [Color(red: 0.38, green: 0.88, blue: 0.36),
                                    Color(red: 0.08, green: 0.62, blue: 0.20)],
                           startPoint: .top, endPoint: .bottom)

            Image(systemName: "phone.fill")
                .font(.system(size: 52, weight: .medium))
                .foregroundColor(.white)
                .shadow(color: Color.black.opacity(0.16), radius: 1.5, y: 1)
        }
    }
}

// MARK: - Messages

private struct MessagesIconArt: View {
    var body: some View {
        ZStack {
            LinearGradient(colors: [Color(red: 0.40, green: 0.92, blue: 0.40),
                                    Color(red: 0.10, green: 0.66, blue: 0.22)],
                           startPoint: .top, endPoint: .bottom)

            Image(systemName: "bubble.left.and.bubble.right.fill")
                .font(.system(size: 44, weight: .regular))
                .foregroundColor(.white)
                .shadow(color: Color.black.opacity(0.16), radius: 1.5, y: 1)
        }
    }
}

// MARK: - Mail

private struct MailIconArt: View {
    var body: some View {
        ZStack {
            LinearGradient(colors: [Color(red: 0.34, green: 0.68, blue: 1.00),
                                    Color(red: 0.04, green: 0.34, blue: 0.92)],
                           startPoint: .top, endPoint: .bottom)

            Image(systemName: "envelope.fill")
                .font(.system(size: 46, weight: .regular))
                .foregroundColor(.white)
                .shadow(color: Color.black.opacity(0.14), radius: 1.5, y: 1)
        }
    }
}

// MARK: - FaceTime

private struct FaceTimeIconArt: View {
    var body: some View {
        ZStack {
            LinearGradient(colors: [Color(red: 0.36, green: 0.88, blue: 0.42),
                                    Color(red: 0.06, green: 0.60, blue: 0.26)],
                           startPoint: .top, endPoint: .bottom)

            Image(systemName: "video.fill")
                .font(.system(size: 46, weight: .regular))
                .foregroundColor(.white)
                .shadow(color: Color.black.opacity(0.16), radius: 1.5, y: 1)
        }
    }
}

// MARK: - Apple Intelligence

private struct IntelligenceIconArt: View {
    var body: some View {
        ZStack {
            LinearGradient(colors: [Color(white: 0.12), Color(white: 0.01)],
                           startPoint: .top, endPoint: .bottom)

            Circle()
                .fill(NewOSTheme.siriGradient)
                .frame(width: 74, height: 74)
                .blur(radius: 8)
                .opacity(0.85)

            Circle()
                .fill(NewOSTheme.siriGradient)
                .frame(width: 58, height: 58)

            Circle()
                .fill(Color(white: 0.05))
                .frame(width: 44, height: 44)

            Image(systemName: "sparkles")
                .font(.system(size: 26, weight: .semibold))
                .foregroundColor(.white)
                .shadow(color: Color.black.opacity(0.3), radius: 2, y: 1)
        }
    }
}

// MARK: - Safari

private struct SafariIconArt: View {
    var body: some View {
        ZStack {
            LinearGradient(colors: [Color(white: 0.99), Color(red: 0.89, green: 0.93, blue: 0.97)],
                           startPoint: .top, endPoint: .bottom)

            ForEach(0..<60, id: \.self) { index in
                Capsule()
                    .fill(Color(red: 0.47, green: 0.55, blue: 0.66).opacity(index % 5 == 0 ? 0.95 : 0.40))
                    .frame(width: 0.9, height: index % 5 == 0 ? 4.5 : 2.2)
                    .offset(y: -38)
                    .rotationEffect(.degrees(Double(index) * 6))
            }

            Circle()
                .strokeBorder(Color(red: 0.44, green: 0.52, blue: 0.63), lineWidth: 2.4)
                .frame(width: 64, height: 64)

            ZStack {
                Capsule().fill(Color(red: 0.94, green: 0.22, blue: 0.18))
                    .frame(width: 5.5, height: 31).offset(y: -15.5)
                Capsule().fill(Color(white: 0.94))
                    .frame(width: 5.5, height: 31).offset(y: 15.5)
            }
            .rotationEffect(.degrees(45))

            Circle().fill(Color(white: 0.99)).frame(width: 8, height: 8)
            Circle().strokeBorder(Color(red: 0.65, green: 0.70, blue: 0.78), lineWidth: 1).frame(width: 8, height: 8)
        }
        .clipShape(Rectangle())
    }
}

// MARK: - Photos

private struct PhotosIconArt: View {
    private let colors: [Color] = [
        Color(red: 0.99, green: 0.80, blue: 0.20),
        Color(red: 0.99, green: 0.62, blue: 0.16),
        Color(red: 0.95, green: 0.27, blue: 0.20),
        Color(red: 0.94, green: 0.26, blue: 0.52),
        Color(red: 0.62, green: 0.30, blue: 0.88),
        Color(red: 0.24, green: 0.52, blue: 0.96),
        Color(red: 0.16, green: 0.76, blue: 0.78),
        Color(red: 0.36, green: 0.80, blue: 0.34)
    ]

    var body: some View {
        ZStack {
            Color.white
            ForEach(0..<8, id: \.self) { index in
                Ellipse()
                    .fill(colors[index])
                    .frame(width: 27, height: 44)
                    .offset(y: -20)
                    .rotationEffect(.degrees(Double(index) * 45))
                    .blendMode(.multiply)
            }
            Circle().fill(Color.white).frame(width: 13, height: 13)
        }
    }
}

// MARK: - Camera

private struct CameraIconArt: View {
    var body: some View {
        ZStack {
            LinearGradient(colors: [Color(white: 0.40), Color(white: 0.20)],
                           startPoint: .top, endPoint: .bottom)

            RoundedRectangle(cornerRadius: 9, style: .continuous)
                .fill(LinearGradient(colors: [Color(white: 0.30), Color(white: 0.12)],
                                     startPoint: .top, endPoint: .bottom))
                .frame(width: 60, height: 60)

            Circle()
                .fill(LinearGradient(colors: [Color(red: 0.35, green: 0.55, blue: 0.85),
                                              Color(red: 0.05, green: 0.09, blue: 0.22)],
                                     startPoint: .topLeading, endPoint: .bottomTrailing))
                .frame(width: 46, height: 46)

            Circle().fill(Color.black.opacity(0.65)).frame(width: 28, height: 28)
            Circle().fill(Color.white.opacity(0.55)).frame(width: 5, height: 5).offset(x: -9, y: -10).blur(radius: 1)
            Circle().fill(Color(white: 0.88)).frame(width: 6, height: 6).offset(x: 27, y: -25)
        }
    }
}

// MARK: - Settings

private struct SettingsIconArt: View {
    var body: some View {
        ZStack {
            LinearGradient(colors: [Color(white: 0.72), Color(white: 0.48)],
                           startPoint: .top, endPoint: .bottom)

            Image(systemName: "gearshape.fill")
                .font(.system(size: 58, weight: .regular))
                .foregroundStyle(
                    LinearGradient(colors: [Color(white: 0.96), Color(white: 0.74)],
                                   startPoint: .top, endPoint: .bottom)
                )
                .shadow(color: Color.black.opacity(0.18), radius: 1, y: 1)

            Circle()
                .fill(Color(white: 0.55))
                .frame(width: 20, height: 20)
                .offset(y: -2)
        }
    }
}

// MARK: - Notes

private struct NotesIconArt: View {
    var body: some View {
        VStack(spacing: 0) {
            Rectangle().fill(Color(red: 0.99, green: 0.84, blue: 0.24)).frame(height: 27)
            ZStack(alignment: .top) {
                Color.white
                VStack(spacing: 5) {
                    ForEach(0..<4, id: \.self) { _ in
                        Rectangle().fill(Color(white: 0.83)).frame(height: 2)
                    }
                }
                .padding(.horizontal, 15)
                .padding(.top, 10)
            }
        }
    }
}

// MARK: - Calculator

private struct CalculatorIconArt: View {
    var body: some View {
        ZStack {
            Color.black

            RoundedRectangle(cornerRadius: 4, style: .continuous)
                .fill(Color(white: 0.28))
                .frame(width: 62, height: 20)
                .offset(y: -28)

            VStack(spacing: 4) {
                ForEach(0..<4, id: \.self) { row in
                    HStack(spacing: 4) {
                        ForEach(0..<4, id: \.self) { column in
                            RoundedRectangle(cornerRadius: 2.5, style: .continuous)
                                .fill(column == 3 && row > 0
                                      ? Color(red: 1.0, green: 0.62, blue: 0.15)
                                      : (row == 0 ? Color(white: 0.72) : Color(white: 0.38)))
                                .frame(width: 13, height: 10)
                        }
                    }
                }
            }
            .offset(y: 16)
        }
    }
}

// MARK: - Terminal

private struct TerminalIconArt: View {
    var body: some View {
        ZStack {
            LinearGradient(colors: [Color(white: 0.14), Color(white: 0.04)],
                           startPoint: .top, endPoint: .bottom)

            Text(">_")
                .font(.system(size: 34, weight: .bold, design: .monospaced))
                .foregroundColor(Color(red: 0.36, green: 1.0, blue: 0.60))
                .shadow(color: Color(red: 0.20, green: 0.9, blue: 0.45).opacity(0.55), radius: 4)
        }
    }
}

// MARK: - Contacts

private struct ContactsIconArt: View {
    var body: some View {
        ZStack {
            LinearGradient(colors: [Color(white: 0.98), Color(white: 0.90)],
                           startPoint: .top, endPoint: .bottom)

            Image(systemName: "person.fill")
                .font(.system(size: 54, weight: .regular))
                .foregroundStyle(
                    LinearGradient(colors: [Color(white: 0.62), Color(white: 0.44)],
                                   startPoint: .top, endPoint: .bottom)
                )
                .offset(y: 4)
        }
    }
}

// MARK: - Calendar

private struct CalendarIconArt: View {
    private static let weekdayFormatter: DateFormatter = {
        let formatter = DateFormatter()
        formatter.dateFormat = "EEE"
        return formatter
    }()

    private static let dayFormatter: DateFormatter = {
        let formatter = DateFormatter()
        formatter.dateFormat = "d"
        return formatter
    }()

    var body: some View {
        let now = Date()
        VStack(spacing: 0) {
            Text(Self.weekdayFormatter.string(from: now).uppercased())
                .font(.system(size: 13, weight: .semibold))
                .foregroundColor(.white)
                .frame(maxWidth: .infinity)
                .frame(height: 26)
                .background(Color(red: 0.96, green: 0.25, blue: 0.21))

            ZStack {
                Color.white
                Text(Self.dayFormatter.string(from: now))
                    .font(.system(size: 48, weight: .light, design: .rounded))
                    .foregroundColor(Color(white: 0.08))
            }
        }
    }
}

// MARK: - Music

private struct MusicIconArt: View {
    var body: some View {
        ZStack {
            LinearGradient(colors: [Color(red: 0.99, green: 0.31, blue: 0.42),
                                    Color(red: 0.93, green: 0.12, blue: 0.36)],
                           startPoint: .top, endPoint: .bottom)

            Image(systemName: "music.note")
                .font(.system(size: 50, weight: .medium))
                .foregroundColor(.white)
                .shadow(color: Color.black.opacity(0.16), radius: 1, y: 1)
        }
    }
}

// MARK: - Shortcuts

private struct ShortcutsIconArt: View {
    var body: some View {
        ZStack {
            LinearGradient(colors: [Color(red: 0.38, green: 0.55, blue: 1.0),
                                    Color(red: 0.55, green: 0.32, blue: 0.96)],
                           startPoint: .topLeading, endPoint: .bottomTrailing)

            RoundedRectangle(cornerRadius: 11, style: .continuous)
                .strokeBorder(Color.white.opacity(0.95), lineWidth: 5)
                .frame(width: 38, height: 38)
                .offset(x: -7, y: -7)

            RoundedRectangle(cornerRadius: 11, style: .continuous)
                .fill(Color.white.opacity(0.92))
                .frame(width: 38, height: 38)
                .offset(x: 7, y: 7)
        }
    }
}

// MARK: - Clock

private struct ClockIconArt: View {
    var body: some View {
        ZStack {
            Color.white

            Circle()
                .strokeBorder(Color(white: 0.82), lineWidth: 2)
                .frame(width: 78, height: 78)

            ForEach(0..<12, id: \.self) { index in
                Capsule()
                    .fill(Color(white: 0.20))
                    .frame(width: index % 3 == 0 ? 2.6 : 1.4,
                           height: index % 3 == 0 ? 7 : 4)
                    .offset(y: -31)
                    .rotationEffect(.degrees(Double(index) * 30))
            }

            Capsule()
                .fill(Color(white: 0.10))
                .frame(width: 4, height: 24)
                .offset(y: -12)
                .rotationEffect(.degrees(40))

            Capsule()
                .fill(Color(white: 0.10))
                .frame(width: 3, height: 30)
                .offset(y: -15)
                .rotationEffect(.degrees(140))

            Capsule()
                .fill(Color(red: 1.0, green: 0.45, blue: 0.10))
                .frame(width: 1.8, height: 34)
                .offset(y: -17)
                .rotationEffect(.degrees(250))

            Circle().fill(Color(white: 0.10)).frame(width: 6, height: 6)
        }
    }
}

// MARK: - Reminders

private struct RemindersIconArt: View {
    private let dots: [Color] = [
        Color(red: 0.20, green: 0.52, blue: 1.00),
        Color(red: 0.96, green: 0.26, blue: 0.28),
        Color(red: 1.00, green: 0.62, blue: 0.16)
    ]

    var body: some View {
        ZStack {
            Color.white
            VStack(alignment: .leading, spacing: 13) {
                ForEach(0..<3, id: \.self) { index in
                    HStack(spacing: 9) {
                        Circle().fill(dots[index]).frame(width: 12, height: 12)
                        Capsule().fill(Color(white: 0.80)).frame(width: 38, height: 4)
                    }
                }
            }
            .offset(x: -4, y: 2)
        }
    }
}

// MARK: - Voice Memos

private struct VoiceMemosIconArt: View {
    private let heights: [CGFloat] = [18, 34, 50, 30, 62, 40, 24, 46, 20]

    var body: some View {
        ZStack {
            LinearGradient(colors: [Color(white: 0.14), Color.black],
                           startPoint: .top, endPoint: .bottom)

            HStack(spacing: 4) {
                ForEach(0..<heights.count, id: \.self) { index in
                    Capsule()
                        .fill(Color(red: 0.98, green: 0.24, blue: 0.32))
                        .frame(width: 4, height: heights[index])
                }
            }
        }
    }
}

// MARK: - Files

private struct FilesIconArt: View {
    var body: some View {
        ZStack {
            Color.white

            RoundedRectangle(cornerRadius: 7, style: .continuous)
                .fill(Color(red: 0.20, green: 0.52, blue: 0.98))
                .frame(width: 62, height: 46)
                .offset(y: 6)

            RoundedRectangle(cornerRadius: 5, style: .continuous)
                .fill(Color(red: 0.36, green: 0.66, blue: 1.00))
                .frame(width: 30, height: 12)
                .offset(x: -14, y: -22)

            RoundedRectangle(cornerRadius: 5, style: .continuous)
                .fill(Color.white.opacity(0.28))
                .frame(width: 52, height: 8)
                .offset(y: -4)
        }
    }
}

// MARK: - Weather

private struct WeatherIconArt: View {
    var body: some View {
        ZStack {
            LinearGradient(colors: [Color(red: 0.30, green: 0.66, blue: 1.00),
                                    Color(red: 0.06, green: 0.26, blue: 0.72)],
                           startPoint: .top, endPoint: .bottom)

            Circle()
                .fill(Color(red: 1.00, green: 0.82, blue: 0.30))
                .frame(width: 44, height: 44)
                .offset(x: -16, y: -18)

            Image(systemName: "cloud.fill")
                .font(.system(size: 52, weight: .regular))
                .foregroundColor(.white)
                .offset(x: 10, y: 14)
                .shadow(color: Color.black.opacity(0.12), radius: 2, y: 2)
        }
    }
}

// MARK: - Health

private struct HealthIconArt: View {
    var body: some View {
        ZStack {
            LinearGradient(colors: [Color(white: 0.99), Color(red: 0.99, green: 0.88, blue: 0.92)],
                           startPoint: .top, endPoint: .bottom)

            Image(systemName: "heart.fill")
                .font(.system(size: 54, weight: .regular))
                .foregroundStyle(
                    LinearGradient(colors: [Color(red: 1.00, green: 0.36, blue: 0.48),
                                            Color(red: 0.92, green: 0.12, blue: 0.32)],
                                   startPoint: .top, endPoint: .bottom)
                )
        }
    }
}

// MARK: - Compass

private struct CompassIconArt: View {
    var body: some View {
        ZStack {
            LinearGradient(colors: [Color(white: 0.24), Color(white: 0.04)],
                           startPoint: .top, endPoint: .bottom)

            Circle()
                .strokeBorder(Color.white.opacity(0.28), lineWidth: 2)
                .frame(width: 70, height: 70)

            ForEach(0..<8, id: \.self) { index in
                Capsule()
                    .fill(Color.white.opacity(index % 2 == 0 ? 0.75 : 0.35))
                    .frame(width: 1.6, height: index % 2 == 0 ? 7 : 4)
                    .offset(y: -30)
                    .rotationEffect(.degrees(Double(index) * 45))
            }

            Capsule()
                .fill(Color(red: 0.94, green: 0.22, blue: 0.20))
                .frame(width: 6, height: 28)
                .offset(y: -14)
                .rotationEffect(.degrees(28))

            Capsule()
                .fill(Color.white)
                .frame(width: 6, height: 28)
                .offset(y: 14)
                .rotationEffect(.degrees(28))

            Circle().fill(Color.white).frame(width: 8, height: 8)
        }
    }
}

// MARK: - Stocks

private struct StocksIconArt: View {
    var body: some View {
        ZStack {
            LinearGradient(colors: [Color(white: 0.14), Color.black],
                           startPoint: .top, endPoint: .bottom)

            Path { path in
                path.move(to: CGPoint(x: 14, y: 72))
                path.addLine(to: CGPoint(x: 34, y: 52))
                path.addLine(to: CGPoint(x: 50, y: 60))
                path.addLine(to: CGPoint(x: 70, y: 32))
                path.addLine(to: CGPoint(x: 88, y: 40))
            }
            .stroke(Color(red: 0.30, green: 0.90, blue: 0.55),
                    style: StrokeStyle(lineWidth: 5, lineCap: .round, lineJoin: .round))

            Circle()
                .fill(Color(red: 0.30, green: 0.90, blue: 0.55))
                .frame(width: 8, height: 8)
                .offset(x: 38, y: -10)
        }
    }
}

// MARK: - Maps

private struct MapsIconArt: View {
    var body: some View {
        ZStack {
            LinearGradient(colors: [Color(red: 0.78, green: 0.90, blue: 0.72),
                                    Color(red: 0.62, green: 0.82, blue: 0.92)],
                           startPoint: .top, endPoint: .bottom)

            Path { path in
                path.move(to: CGPoint(x: 0, y: 72))
                path.addLine(to: CGPoint(x: 100, y: 30))
            }
            .stroke(Color.white.opacity(0.95), style: StrokeStyle(lineWidth: 9, lineCap: .round))

            Path { path in
                path.move(to: CGPoint(x: 28, y: 0))
                path.addLine(to: CGPoint(x: 62, y: 100))
            }
            .stroke(Color.white.opacity(0.85), style: StrokeStyle(lineWidth: 7, lineCap: .round))

            Path { path in
                path.move(to: CGPoint(x: 0, y: 26))
                path.addLine(to: CGPoint(x: 100, y: 58))
            }
            .stroke(Color(red: 0.98, green: 0.78, blue: 0.30), style: StrokeStyle(lineWidth: 5, lineCap: .round))

            Circle()
                .fill(Color(red: 0.16, green: 0.48, blue: 1.0))
                .frame(width: 16, height: 16)
                .overlay(Circle().strokeBorder(Color.white, lineWidth: 3))
                .offset(x: 12, y: 6)
        }
    }
}
