import SwiftUI

/// iOS 27 app icons: layered vector artwork on a continuous squircle, with a
/// metal rim, a specular highlight and a soft shadow. Every icon is drawn in a
/// 100 x 100 space, so it stays sharp at any size. Shapes and colours follow
/// the real iOS 26/27 icon set.
struct NewOSAppIcon: View {
    let app: NewOSAppID
    var size: CGFloat = 60

    private var radius: CGFloat { size * 0.228 }

    var body: some View {
        art
            .frame(width: 100, height: 100)
            .scaleEffect(size / 100)
            .frame(width: size, height: size)
            .clipShape(RoundedRectangle(cornerRadius: radius, style: .continuous))
            .overlay(rim)
            .overlay(topSheen)
            .overlay(bottomShade)
            .shadow(color: Color.black.opacity(0.22),
                    radius: size * 0.075,
                    x: 0,
                    y: size * 0.032)
    }

    // MARK: - Glass plate

    private var rim: some View {
        RoundedRectangle(cornerRadius: radius, style: .continuous)
            .strokeBorder(
                LinearGradient(
                    stops: [
                        .init(color: Color.white.opacity(0.62), location: 0.00),
                        .init(color: Color.white.opacity(0.10), location: 0.32),
                        .init(color: Color.white.opacity(0.02), location: 0.62),
                        .init(color: Color.white.opacity(0.28), location: 1.00)
                    ],
                    startPoint: .topLeading,
                    endPoint: .bottomTrailing
                ),
                lineWidth: max(0.7, size * 0.011)
            )
            .allowsHitTesting(false)
    }

    private var topSheen: some View {
        RoundedRectangle(cornerRadius: radius, style: .continuous)
            .fill(
                LinearGradient(
                    colors: [Color.white.opacity(0.13), Color.white.opacity(0.0)],
                    startPoint: .top,
                    endPoint: .center
                )
            )
            .allowsHitTesting(false)
    }

    private var bottomShade: some View {
        RoundedRectangle(cornerRadius: radius, style: .continuous)
            .fill(
                LinearGradient(
                    stops: [
                        .init(color: Color.clear, location: 0.56),
                        .init(color: Color.black.opacity(0.16), location: 1.00)
                    ],
                    startPoint: .top,
                    endPoint: .bottom
                )
            )
            .allowsHitTesting(false)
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

// MARK: - Shared styles

private let glyphWhite = LinearGradient(
    colors: [Color(white: 1.00), Color(white: 0.93)],
    startPoint: .top,
    endPoint: .bottom
)

// MARK: - Cloud shape

private struct CloudShape: Shape {
    func path(in rect: CGRect) -> Path {
        let w = rect.width
        let h = rect.height
        var p = Path()
        func box(_ x: CGFloat, _ y: CGFloat, _ bw: CGFloat, _ bh: CGFloat) -> CGRect {
            CGRect(x: rect.minX + x * w, y: rect.minY + y * h,
                   width: bw * w, height: bh * h)
        }
        p.addEllipse(in: box(0.00, 0.32, 0.42, 0.46))
        p.addEllipse(in: box(0.24, 0.02, 0.54, 0.62))
        p.addEllipse(in: box(0.56, 0.34, 0.42, 0.44))
        p.addRoundedRect(in: box(0.05, 0.56, 0.88, 0.38),
                         cornerSize: CGSize(width: 0.19 * h, height: 0.19 * h),
                         style: .continuous)
        return p
    }
}

// MARK: - Messages bubble shape

private struct MessageBubbleShape: Shape {
    func path(in rect: CGRect) -> Path {
        let w = rect.width
        let h = rect.height
        var p = Path()
        p.addRoundedRect(
            in: CGRect(x: rect.minX, y: rect.minY, width: w, height: h * 0.79),
            cornerSize: CGSize(width: h * 0.40, height: h * 0.40),
            style: .continuous
        )
        p.move(to: CGPoint(x: rect.minX + w * 0.31, y: rect.minY + h * 0.70))
        p.addCurve(to: CGPoint(x: rect.minX + w * 0.14, y: rect.minY + h * 1.00),
                   control1: CGPoint(x: rect.minX + w * 0.34, y: rect.minY + h * 0.86),
                   control2: CGPoint(x: rect.minX + w * 0.23, y: rect.minY + h * 0.97))
        p.addCurve(to: CGPoint(x: rect.minX + w * 0.46, y: rect.minY + h * 0.77),
                   control1: CGPoint(x: rect.minX + w * 0.26, y: rect.minY + h * 0.95),
                   control2: CGPoint(x: rect.minX + w * 0.37, y: rect.minY + h * 0.85))
        p.closeSubpath()
        return p
    }
}

// MARK: - Phone

private struct PhoneIconArt: View {
    var body: some View {
        ZStack {
            LinearGradient(colors: [Color(red: 0.40, green: 0.87, blue: 0.37),
                                    Color(red: 0.16, green: 0.71, blue: 0.22)],
                           startPoint: .topLeading, endPoint: .bottomTrailing)

            RadialGradient(colors: [Color.white.opacity(0.22), Color.white.opacity(0.0)],
                           center: UnitPoint(x: 0.28, y: 0.14),
                           startRadius: 0, endRadius: 66)

            Image(systemName: "phone.fill")
                .font(.system(size: 46, weight: .medium))
                .foregroundStyle(glyphWhite)
                .shadow(color: Color.black.opacity(0.16), radius: 2, y: 1.5)
        }
    }
}

// MARK: - Messages

private struct MessagesIconArt: View {
    var body: some View {
        ZStack {
            LinearGradient(colors: [Color(red: 0.37, green: 0.89, blue: 0.36),
                                    Color(red: 0.14, green: 0.76, blue: 0.18)],
                           startPoint: .topLeading, endPoint: .bottomTrailing)

            RadialGradient(colors: [Color.white.opacity(0.18), Color.white.opacity(0.0)],
                           center: UnitPoint(x: 0.30, y: 0.16),
                           startRadius: 0, endRadius: 62)

            MessageBubbleShape()
                .fill(glyphWhite)
                .frame(width: 72, height: 64)
                .offset(y: -1)
                .shadow(color: Color.black.opacity(0.14), radius: 2, y: 1.5)
        }
    }
}

// MARK: - Mail

private struct MailIconArt: View {
    var body: some View {
        ZStack {
            LinearGradient(colors: [Color(red: 0.35, green: 0.72, blue: 0.97),
                                    Color(red: 0.07, green: 0.46, blue: 0.91)],
                           startPoint: .topLeading, endPoint: .bottomTrailing)

            RadialGradient(colors: [Color.white.opacity(0.20), Color.white.opacity(0.0)],
                           center: UnitPoint(x: 0.32, y: 0.16),
                           startRadius: 0, endRadius: 60)

            // Envelope: a white frame with a pale blue glass body.
            Path { p in
                p.addRoundedRect(in: CGRect(x: 17, y: 29, width: 66, height: 43),
                                 cornerSize: CGSize(width: 7, height: 7),
                                 style: .continuous)
            }
            .fill(glyphWhite)
            .frame(width: 100, height: 100)
            .shadow(color: Color.black.opacity(0.14), radius: 2, y: 1.5)

            Path { p in
                p.addRoundedRect(in: CGRect(x: 21.5, y: 33.5, width: 57, height: 34),
                                 cornerSize: CGSize(width: 4, height: 4),
                                 style: .continuous)
            }
            .fill(LinearGradient(colors: [Color(red: 0.60, green: 0.82, blue: 0.97),
                                          Color(red: 0.42, green: 0.70, blue: 0.94)],
                                 startPoint: .top, endPoint: .bottom))
            .frame(width: 100, height: 100)

            Path { p in
                p.move(to: CGPoint(x: 21, y: 33.5))
                p.addLine(to: CGPoint(x: 50, y: 56))
                p.addLine(to: CGPoint(x: 79, y: 33.5))
            }
            .stroke(Color.white.opacity(0.96),
                    style: StrokeStyle(lineWidth: 2.6, lineCap: .round, lineJoin: .round))
            .frame(width: 100, height: 100)
        }
    }
}

// MARK: - FaceTime

private struct FaceTimeIconArt: View {
    var body: some View {
        ZStack {
            LinearGradient(colors: [Color(red: 0.33, green: 0.85, blue: 0.36),
                                    Color(red: 0.09, green: 0.64, blue: 0.20)],
                           startPoint: .topLeading, endPoint: .bottomTrailing)

            RadialGradient(colors: [Color.white.opacity(0.20), Color.white.opacity(0.0)],
                           center: UnitPoint(x: 0.30, y: 0.16),
                           startRadius: 0, endRadius: 60)

            Image(systemName: "video.fill")
                .font(.system(size: 40, weight: .regular))
                .foregroundStyle(glyphWhite)
                .offset(y: 1)
                .shadow(color: Color.black.opacity(0.16), radius: 2, y: 1.5)
        }
    }
}

// MARK: - Apple Intelligence

private struct IntelligenceIconArt: View {
    var body: some View {
        ZStack {
            LinearGradient(colors: [Color(white: 0.13), Color(white: 0.02)],
                           startPoint: .top, endPoint: .bottom)

            Circle()
                .fill(NewOSTheme.siriGradient)
                .frame(width: 76, height: 76)
                .blur(radius: 10)
                .opacity(0.90)

            Circle()
                .fill(NewOSTheme.siriGradient)
                .frame(width: 54, height: 54)

            Circle()
                .fill(
                    RadialGradient(colors: [Color(white: 0.10), Color(white: 0.01)],
                                   center: .center, startRadius: 2, endRadius: 26)
                )
                .frame(width: 44, height: 44)

            Image(systemName: "sparkles")
                .font(.system(size: 24, weight: .semibold))
                .foregroundStyle(glyphWhite)
                .shadow(color: Color.black.opacity(0.35), radius: 2, y: 1)
        }
    }
}

// MARK: - Safari

private struct SafariIconArt: View {
    var body: some View {
        ZStack {
            LinearGradient(colors: [Color(white: 0.99),
                                    Color(red: 0.86, green: 0.90, blue: 0.94)],
                           startPoint: .top, endPoint: .bottom)

            // The dial is a blue compass seen at a shallow angle.
            Ellipse()
                .fill(LinearGradient(colors: [Color(red: 0.47, green: 0.74, blue: 0.99),
                                              Color(red: 0.10, green: 0.42, blue: 0.90)],
                                     startPoint: .topLeading, endPoint: .bottomTrailing))
                .frame(width: 80, height: 66)
                .shadow(color: Color.black.opacity(0.18), radius: 3, y: 2)

            Ellipse()
                .strokeBorder(Color.white.opacity(0.55), lineWidth: 1.1)
                .frame(width: 80, height: 66)

            // Tick ring, squashed to match the dial.
            ZStack {
                ForEach(0..<60, id: \.self) { index in
                    Capsule()
                        .fill(Color.white.opacity(index % 5 == 0 ? 0.95 : 0.55))
                        .frame(width: index % 5 == 0 ? 1.5 : 0.8,
                               height: index % 5 == 0 ? 7.0 : 4.0)
                        .offset(y: -28.5)
                        .rotationEffect(.degrees(Double(index) * 6))
                }
            }
            .frame(width: 60, height: 60)
            .scaleEffect(x: 1.20, y: 0.98)

            // Needle: red to the north-east, white to the south-west.
            ZStack {
                Capsule()
                    .fill(glyphWhite)
                    .frame(width: 6.5, height: 28)
                    .offset(y: 14)
                Capsule()
                    .fill(LinearGradient(colors: [Color(red: 1.00, green: 0.27, blue: 0.20),
                                                  Color(red: 0.86, green: 0.12, blue: 0.12)],
                                         startPoint: .top, endPoint: .bottom))
                    .frame(width: 6.5, height: 30)
                    .offset(y: -15)
            }
            .rotationEffect(.degrees(45))
            .shadow(color: Color.black.opacity(0.18), radius: 1.5, y: 1)

            Circle()
                .fill(Color.white)
                .frame(width: 7, height: 7)
                .shadow(color: Color.black.opacity(0.18), radius: 1, y: 0.5)
        }
    }
}

// MARK: - Photos

private struct PhotosIconArt: View {
    private let colors: [Color] = [
        Color(red: 0.96, green: 0.30, blue: 0.26),
        Color(red: 0.98, green: 0.56, blue: 0.22),
        Color(red: 0.99, green: 0.78, blue: 0.22),
        Color(red: 0.62, green: 0.80, blue: 0.30),
        Color(red: 0.30, green: 0.77, blue: 0.52),
        Color(red: 0.30, green: 0.66, blue: 0.92),
        Color(red: 0.44, green: 0.48, blue: 0.90),
        Color(red: 0.80, green: 0.42, blue: 0.88)
    ]

    var body: some View {
        ZStack {
            LinearGradient(colors: [Color(white: 0.99), Color(white: 0.94)],
                           startPoint: .top, endPoint: .bottom)

            ForEach(0..<8, id: \.self) { index in
                Ellipse()
                    .fill(colors[index].opacity(0.86))
                    .frame(width: 32, height: 50)
                    .offset(y: -18)
                    .rotationEffect(.degrees(Double(index) * 45))
                    .blendMode(.multiply)
            }

            RadialGradient(colors: [Color.white.opacity(0.30), Color.white.opacity(0.0)],
                           center: .center, startRadius: 4, endRadius: 40)

            Circle()
                .fill(Color.white)
                .frame(width: 11, height: 11)
        }
    }
}

// MARK: - Camera

private struct CameraIconArt: View {
    var body: some View {
        ZStack {
            LinearGradient(colors: [Color(white: 0.93), Color(white: 0.78)],
                           startPoint: .top, endPoint: .bottom)

            // One big lens, like the iPhone camera bump.
            Circle()
                .fill(LinearGradient(colors: [Color(white: 0.42), Color(white: 0.14)],
                                     startPoint: .topLeading, endPoint: .bottomTrailing))
                .frame(width: 70, height: 70)
                .shadow(color: Color.black.opacity(0.20), radius: 3, y: 2)

            Circle()
                .strokeBorder(Color(white: 0.26), lineWidth: 5)
                .frame(width: 64, height: 64)

            Circle()
                .fill(
                    RadialGradient(
                        colors: [Color(red: 0.10, green: 0.14, blue: 0.30),
                                 Color(red: 0.02, green: 0.03, blue: 0.08)],
                        center: UnitPoint(x: 0.36, y: 0.30),
                        startRadius: 2,
                        endRadius: 32
                    )
                )
                .frame(width: 54, height: 54)

            // Blue glass reflection at the bottom right.
            Ellipse()
                .fill(
                    LinearGradient(
                        colors: [Color(red: 0.30, green: 0.55, blue: 1.00).opacity(0.0),
                                 Color(red: 0.45, green: 0.72, blue: 1.00).opacity(0.75),
                                 Color(red: 0.20, green: 0.34, blue: 0.88).opacity(0.0)],
                        startPoint: .topLeading, endPoint: .bottomTrailing
                    )
                )
                .frame(width: 34, height: 22)
                .rotationEffect(.degrees(-32))
                .offset(x: 8, y: 12)
                .blur(radius: 1.2)

            // Specular highlight at the top left.
            Ellipse()
                .fill(Color.white.opacity(0.85))
                .frame(width: 13, height: 7)
                .rotationEffect(.degrees(-38))
                .offset(x: -10, y: -10)
                .blur(radius: 1)

            Circle()
                .strokeBorder(Color.white.opacity(0.16), lineWidth: 1)
                .frame(width: 54, height: 54)
        }
    }
}

// MARK: - Settings

private struct SettingsIconArt: View {
    var body: some View {
        ZStack {
            LinearGradient(colors: [Color(white: 0.72), Color(white: 0.50)],
                           startPoint: .top, endPoint: .bottom)

            RadialGradient(colors: [Color.white.opacity(0.20), Color.white.opacity(0.0)],
                           center: UnitPoint(x: 0.30, y: 0.14),
                           startRadius: 0, endRadius: 58)

            Image(systemName: "gearshape.fill")
                .font(.system(size: 62, weight: .regular))
                .foregroundStyle(
                    LinearGradient(colors: [Color(white: 0.97), Color(white: 0.72)],
                                   startPoint: .top, endPoint: .bottom)
                )
                .shadow(color: Color.black.opacity(0.20), radius: 2, y: 1.5)

            Circle()
                .fill(
                    RadialGradient(colors: [Color(white: 0.52), Color(white: 0.38)],
                                   center: .top, startRadius: 1, endRadius: 14)
                )
                .frame(width: 21, height: 21)
                .offset(y: -2)
        }
    }
}

// MARK: - Notes

private struct NotesIconArt: View {
    var body: some View {
        ZStack(alignment: .top) {
            LinearGradient(colors: [Color(white: 0.99), Color(white: 0.96)],
                           startPoint: .top, endPoint: .bottom)

            // Yellow header with a perforated lower edge.
            ZStack(alignment: .bottom) {
                LinearGradient(colors: [Color(red: 1.00, green: 0.85, blue: 0.33),
                                        Color(red: 1.00, green: 0.78, blue: 0.22)],
                               startPoint: .top, endPoint: .bottom)

                HStack(spacing: 4.2) {
                    ForEach(0..<20, id: \.self) { _ in
                        Circle()
                            .fill(Color(white: 0.62).opacity(0.45))
                            .frame(width: 1.6, height: 1.6)
                    }
                }
                .padding(.bottom, 2.5)
            }
            .frame(height: 29)

            VStack(spacing: 14) {
                ForEach(0..<3, id: \.self) { _ in
                    Rectangle()
                        .fill(Color(white: 0.84))
                        .frame(height: 1.6)
                }
            }
            .padding(.horizontal, 10)
            .padding(.top, 43)
        }
    }
}

// MARK: - Calculator

private struct CalculatorIconArt: View {
    var body: some View {
        ZStack {
            LinearGradient(colors: [Color(white: 0.86), Color(white: 0.72)],
                           startPoint: .top, endPoint: .bottom)

            RoundedRectangle(cornerRadius: 15, style: .continuous)
                .fill(LinearGradient(colors: [Color(white: 0.10), Color(white: 0.04)],
                                     startPoint: .top, endPoint: .bottom))
                .frame(width: 66, height: 74)
                .shadow(color: Color.black.opacity(0.22), radius: 3, y: 2)

            RoundedRectangle(cornerRadius: 3.5, style: .continuous)
                .fill(Color(white: 0.32))
                .frame(width: 50, height: 12)
                .offset(y: -28.5)

            VStack(spacing: 4) {
                ForEach(0..<4, id: \.self) { _ in
                    HStack(spacing: 4) {
                        ForEach(0..<3, id: \.self) { _ in
                            RoundedRectangle(cornerRadius: 2.6, style: .continuous)
                                .fill(Color(white: 0.87))
                                .frame(width: 12, height: 9)
                        }
                        RoundedRectangle(cornerRadius: 2.6, style: .continuous)
                            .fill(Color(red: 1.00, green: 0.62, blue: 0.12))
                            .frame(width: 12, height: 9)
                    }
                }
            }
            .offset(y: 11)
        }
    }
}

// MARK: - Terminal

private struct TerminalIconArt: View {
    var body: some View {
        ZStack {
            LinearGradient(colors: [Color(red: 0.09, green: 0.14, blue: 0.11),
                                    Color(red: 0.01, green: 0.03, blue: 0.02)],
                           startPoint: .top, endPoint: .bottom)

            Text(">_")
                .font(.system(size: 32, weight: .bold, design: .monospaced))
                .foregroundColor(Color(red: 0.36, green: 1.0, blue: 0.60))
                .shadow(color: Color(red: 0.20, green: 0.9, blue: 0.45).opacity(0.55), radius: 4)
        }
    }
}

// MARK: - Contacts

private struct ContactsIconArt: View {
    private let cardGrey = Color(red: 0.66, green: 0.65, blue: 0.60)

    var body: some View {
        ZStack {
            LinearGradient(colors: [Color(red: 0.89, green: 0.87, blue: 0.82),
                                    Color(red: 0.80, green: 0.78, blue: 0.72)],
                           startPoint: .top, endPoint: .bottom)

            Circle()
                .strokeBorder(cardGrey.opacity(0.85), lineWidth: 2.6)
                .frame(width: 76, height: 76)
                .offset(x: -3)

            Image(systemName: "person.fill")
                .font(.system(size: 50, weight: .regular))
                .foregroundColor(cardGrey)
                .offset(y: 6)
                .frame(width: 74, height: 74)
                .clipShape(Circle())
                .offset(x: -3)

            // The alphabetical index strip on the right edge.
            VStack(spacing: 0) {
                Rectangle().fill(Color.clear).frame(height: 30)
                Rectangle().fill(Color(red: 0.48, green: 0.75, blue: 0.93))
                Rectangle().fill(Color(red: 0.95, green: 0.62, blue: 0.22))
                Rectangle().fill(Color(red: 0.53, green: 0.82, blue: 0.34))
            }
            .frame(width: 15, height: 90)
            .clipShape(RoundedRectangle(cornerRadius: 7, style: .continuous))
            .offset(x: 43, y: 2)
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
        ZStack(alignment: .top) {
            Color.white

            VStack(spacing: 0) {
                Text(Self.weekdayFormatter.string(from: now).uppercased())
                    .font(.system(size: 10, weight: .semibold))
                    .kerning(0.4)
                    .foregroundColor(.white)
                    .frame(maxWidth: .infinity)
                    .frame(height: 27)
                    .background(
                        LinearGradient(colors: [Color(red: 1.00, green: 0.32, blue: 0.26),
                                                Color(red: 0.95, green: 0.20, blue: 0.17)],
                                       startPoint: .top, endPoint: .bottom)
                    )

                ZStack {
                    Color.white
                    Text(Self.dayFormatter.string(from: now))
                        .font(.system(size: 42, weight: .light, design: .rounded))
                        .foregroundColor(Color(white: 0.10))
                        .offset(y: -1)
                }
            }
        }
    }
}

// MARK: - Music

private struct MusicIconArt: View {
    var body: some View {
        ZStack {
            LinearGradient(colors: [Color(red: 0.98, green: 0.38, blue: 0.47),
                                    Color(red: 0.90, green: 0.14, blue: 0.28)],
                           startPoint: .top, endPoint: .bottom)

            // A beamed pair of eighth notes.
            ZStack {
                Capsule()
                    .fill(glyphWhite)
                    .frame(width: 4.6, height: 36)
                    .offset(x: -13, y: -6)
                Capsule()
                    .fill(glyphWhite)
                    .frame(width: 4.6, height: 30)
                    .offset(x: 14, y: -2)

                RoundedRectangle(cornerRadius: 1.5, style: .continuous)
                    .fill(glyphWhite)
                    .frame(width: 33, height: 7.5)
                    .rotationEffect(.degrees(-10))
                    .offset(y: -21)

                Ellipse()
                    .fill(glyphWhite)
                    .frame(width: 19, height: 13)
                    .rotationEffect(.degrees(-22))
                    .offset(x: -18, y: 15)
                Ellipse()
                    .fill(glyphWhite)
                    .frame(width: 19, height: 13)
                    .rotationEffect(.degrees(-22))
                    .offset(x: 9, y: 19)
            }
            .shadow(color: Color.black.opacity(0.14), radius: 2, y: 1.5)
        }
    }
}

// MARK: - Shortcuts

private struct ShortcutsIconArt: View {
    var body: some View {
        ZStack {
            LinearGradient(colors: [Color(red: 0.14, green: 0.12, blue: 0.27),
                                    Color(red: 0.08, green: 0.07, blue: 0.16)],
                           startPoint: .topLeading, endPoint: .bottomTrailing)

            // Back diamond: pink to violet glass.
            RoundedRectangle(cornerRadius: 10, style: .continuous)
                .fill(LinearGradient(colors: [Color(red: 1.00, green: 0.30, blue: 0.58),
                                              Color(red: 0.36, green: 0.22, blue: 0.96)],
                                     startPoint: .topLeading, endPoint: .bottomTrailing))
                .frame(width: 46, height: 46)
                .rotationEffect(.degrees(45))
                .offset(x: 13, y: -13)
                .shadow(color: Color(red: 0.55, green: 0.30, blue: 0.95).opacity(0.35),
                        radius: 5, y: 2)

            // Front diamond: warm to cool glass, slightly translucent.
            RoundedRectangle(cornerRadius: 10, style: .continuous)
                .fill(LinearGradient(colors: [Color(red: 1.00, green: 0.38, blue: 0.26),
                                              Color(red: 0.10, green: 0.78, blue: 0.95)],
                                     startPoint: .topTrailing, endPoint: .bottomLeading))
                .frame(width: 46, height: 46)
                .rotationEffect(.degrees(45))
                .offset(x: -11, y: 13)
                .opacity(0.96)
                .overlay(
                    RoundedRectangle(cornerRadius: 10, style: .continuous)
                        .strokeBorder(Color.white.opacity(0.26), lineWidth: 0.8)
                        .frame(width: 46, height: 46)
                        .rotationEffect(.degrees(45))
                        .offset(x: -11, y: 13)
                )
                .shadow(color: Color.black.opacity(0.25), radius: 4, y: 2)
        }
    }
}

// MARK: - Clock

private struct ClockIconArt: View {
    var body: some View {
        ZStack {
            LinearGradient(colors: [Color(white: 0.09), Color(white: 0.02)],
                           startPoint: .top, endPoint: .bottom)

            Circle()
                .strokeBorder(Color.white.opacity(0.85), lineWidth: 1.2)
                .frame(width: 84, height: 84)

            ForEach(1...12, id: \.self) { number in
                Text("\(number)")
                    .font(.system(size: 9.5, weight: .regular, design: .rounded))
                    .foregroundColor(Color.white)
                    .rotationEffect(.degrees(-Double(number) * 30))
                    .offset(y: -31)
                    .rotationEffect(.degrees(Double(number) * 30))
            }

            // Hour and minute hands are black with a thin white edge.
            Capsule()
                .fill(Color.black)
                .overlay(Capsule().strokeBorder(Color.white.opacity(0.85), lineWidth: 0.8))
                .frame(width: 3.4, height: 17)
                .offset(y: -8.5)
                .rotationEffect(.degrees(-60))

            Capsule()
                .fill(Color.black)
                .overlay(Capsule().strokeBorder(Color.white.opacity(0.85), lineWidth: 0.8))
                .frame(width: 3.0, height: 24)
                .offset(y: -12)
                .rotationEffect(.degrees(60))

            Capsule()
                .fill(Color(red: 1.00, green: 0.62, blue: 0.12))
                .frame(width: 1.5, height: 29)
                .offset(y: 14.5)
                .rotationEffect(.degrees(0))

            Circle()
                .fill(Color.white)
                .frame(width: 4.5, height: 4.5)
        }
    }
}

// MARK: - Reminders

private struct RemindersIconArt: View {
    private let rings: [Color] = [
        Color(red: 0.20, green: 0.52, blue: 1.00),
        Color(red: 0.97, green: 0.27, blue: 0.24),
        Color(red: 1.00, green: 0.62, blue: 0.10)
    ]

    var body: some View {
        ZStack {
            LinearGradient(colors: [Color(white: 0.99), Color(white: 0.95)],
                           startPoint: .top, endPoint: .bottom)

            VStack(alignment: .leading, spacing: 15) {
                ForEach(0..<3, id: \.self) { index in
                    HStack(spacing: 8) {
                        Circle()
                            .strokeBorder(rings[index], lineWidth: 3.4)
                            .frame(width: 16.5, height: 16.5)
                        Capsule()
                            .fill(Color(white: 0.78))
                            .frame(width: 51, height: 2.4)
                    }
                }
            }
            .offset(x: -6, y: 1)
        }
    }
}

// MARK: - Voice Memos

private struct VoiceMemosIconArt: View {
    private let heights: [CGFloat] = [14, 26, 40, 24, 54, 34, 18, 42, 16]

    var body: some View {
        ZStack {
            LinearGradient(colors: [Color(white: 0.13), Color(white: 0.01)],
                           startPoint: .top, endPoint: .bottom)

            HStack(spacing: 3.6) {
                ForEach(0..<heights.count, id: \.self) { index in
                    Capsule()
                        .fill(
                            LinearGradient(colors: [Color(red: 1.00, green: 0.32, blue: 0.38),
                                                    Color(red: 0.90, green: 0.12, blue: 0.24)],
                                           startPoint: .top, endPoint: .bottom)
                        )
                        .frame(width: 3.4, height: heights[index])
                }
            }
        }
    }
}

// MARK: - Files

private struct FilesIconArt: View {
    var body: some View {
        ZStack {
            LinearGradient(colors: [Color(white: 0.99), Color(white: 0.94)],
                           startPoint: .top, endPoint: .bottom)

            // Folder back and tab.
            Path { p in
                p.addRoundedRect(in: CGRect(x: 15, y: 27, width: 70, height: 47),
                                 cornerSize: CGSize(width: 8, height: 8),
                                 style: .continuous)
            }
            .fill(Color(red: 0.15, green: 0.45, blue: 0.93))
            .frame(width: 100, height: 100)

            Path { p in
                p.addRoundedRect(in: CGRect(x: 15, y: 21, width: 27, height: 14),
                                 cornerSize: CGSize(width: 5, height: 5),
                                 style: .continuous)
            }
            .fill(Color(red: 0.15, green: 0.45, blue: 0.93))
            .frame(width: 100, height: 100)

            // Folder front.
            Path { p in
                p.addRoundedRect(in: CGRect(x: 15, y: 42, width: 70, height: 33),
                                 cornerSize: CGSize(width: 8, height: 8),
                                 style: .continuous)
            }
            .fill(LinearGradient(colors: [Color(red: 0.44, green: 0.76, blue: 1.00),
                                          Color(red: 0.20, green: 0.56, blue: 0.97)],
                                 startPoint: .top, endPoint: .bottom))
            .frame(width: 100, height: 100)

            Path { p in
                p.move(to: CGPoint(x: 16, y: 43.5))
                p.addLine(to: CGPoint(x: 84, y: 43.5))
            }
            .stroke(Color.white.opacity(0.55), lineWidth: 1)
            .frame(width: 100, height: 100)
        }
    }
}

// MARK: - Maps

private struct MapsIconArt: View {
    private let park = Color(red: 0.56, green: 0.84, blue: 0.50)
    private let rose = Color(red: 0.92, green: 0.62, blue: 0.86)
    private let sand = Color(red: 0.96, green: 0.80, blue: 0.42)
    private let road = Color.white.opacity(0.95)
    private let highway = Color(red: 0.25, green: 0.50, blue: 0.95)

    var body: some View {
        ZStack {
            Color(red: 0.90, green: 0.89, blue: 0.85)

            RoundedRectangle(cornerRadius: 6, style: .continuous)
                .fill(park)
                .frame(width: 44, height: 34)
                .rotationEffect(.degrees(-10))
                .offset(x: -30, y: -36)

            RoundedRectangle(cornerRadius: 6, style: .continuous)
                .fill(park)
                .frame(width: 46, height: 30)
                .rotationEffect(.degrees(8))
                .offset(x: 28, y: -38)

            RoundedRectangle(cornerRadius: 6, style: .continuous)
                .fill(rose)
                .frame(width: 42, height: 38)
                .rotationEffect(.degrees(12))
                .offset(x: -32, y: 34)

            RoundedRectangle(cornerRadius: 6, style: .continuous)
                .fill(sand)
                .frame(width: 38, height: 26)
                .rotationEffect(.degrees(-8))
                .offset(x: 31, y: 40)

            // Streets.
            Capsule()
                .fill(road)
                .frame(width: 120, height: 9)
                .rotationEffect(.degrees(-14))
                .offset(x: 0, y: -8)

            Capsule()
                .fill(road)
                .frame(width: 120, height: 6)
                .rotationEffect(.degrees(24))
                .offset(x: 6, y: 18)

            // Blue highway that runs under the location marker.
            Rectangle()
                .fill(highway)
                .frame(width: 13, height: 56)
                .offset(x: -13, y: -22)

            // Grey sweeping road at the top right.
            Path { p in
                p.move(to: CGPoint(x: 58, y: 0))
                p.addCurve(to: CGPoint(x: 100, y: 20),
                           control1: CGPoint(x: 74, y: 4),
                           control2: CGPoint(x: 92, y: 6))
                p.addCurve(to: CGPoint(x: 78, y: 40),
                           control1: CGPoint(x: 96, y: 28),
                           control2: CGPoint(x: 88, y: 34))
            }
            .stroke(Color(white: 0.60), style: StrokeStyle(lineWidth: 6, lineCap: .round))
            .frame(width: 100, height: 100)

            // Location marker.
            Circle()
                .fill(Color.white)
                .frame(width: 38, height: 38)
                .shadow(color: Color.black.opacity(0.25), radius: 3, y: 2)
                .offset(x: -6, y: 1)

            Image(systemName: "location.north.fill")
                .font(.system(size: 21, weight: .bold))
                .foregroundColor(Color(red: 0.16, green: 0.46, blue: 0.95))
                .offset(x: -6, y: 1)
        }
    }
}

// MARK: - Weather

private struct WeatherIconArt: View {
    var body: some View {
        ZStack {
            LinearGradient(colors: [Color(red: 0.33, green: 0.65, blue: 0.95),
                                    Color(red: 0.12, green: 0.42, blue: 0.84)],
                           startPoint: .top, endPoint: .bottom)

            // Sun behind the cloud.
            Circle()
                .fill(LinearGradient(colors: [Color(red: 1.00, green: 0.88, blue: 0.44),
                                              Color(red: 1.00, green: 0.76, blue: 0.24)],
                                     startPoint: .top, endPoint: .bottom))
                .frame(width: 42, height: 42)
                .offset(x: 18, y: -19)
                .shadow(color: Color(red: 1.00, green: 0.80, blue: 0.30).opacity(0.55),
                        radius: 10)

            // Shade cloud, then the white cloud on top.
            CloudShape()
                .fill(Color(red: 0.55, green: 0.69, blue: 0.86).opacity(0.55))
                .frame(width: 80, height: 56)
                .offset(x: 2, y: 14)

            CloudShape()
                .fill(
                    LinearGradient(colors: [Color.white,
                                            Color(red: 0.86, green: 0.92, blue: 0.99)],
                                   startPoint: .top, endPoint: .bottom)
                )
                .frame(width: 78, height: 55)
                .offset(x: -2, y: 9)
                .shadow(color: Color.black.opacity(0.12), radius: 3, y: 2)
        }
    }
}

// MARK: - Health

private struct HealthIconArt: View {
    var body: some View {
        ZStack {
            LinearGradient(colors: [Color(white: 0.99),
                                    Color(red: 1.00, green: 0.91, blue: 0.93)],
                           startPoint: .top, endPoint: .bottom)

            Image(systemName: "heart.fill")
                .font(.system(size: 50, weight: .regular))
                .foregroundStyle(
                    LinearGradient(colors: [Color(red: 1.00, green: 0.42, blue: 0.51),
                                            Color(red: 0.93, green: 0.13, blue: 0.33)],
                                   startPoint: .top, endPoint: .bottom)
                )
                .shadow(color: Color(red: 0.90, green: 0.10, blue: 0.30).opacity(0.30),
                        radius: 3, y: 2)
        }
    }
}

// MARK: - Compass

private struct CompassIconArt: View {
    var body: some View {
        ZStack {
            LinearGradient(colors: [Color(white: 0.22), Color(white: 0.03)],
                           startPoint: .top, endPoint: .bottom)

            Circle()
                .strokeBorder(Color.white.opacity(0.55), lineWidth: 1.4)
                .frame(width: 74, height: 74)

            ForEach(0..<60, id: \.self) { index in
                Capsule()
                    .fill(Color.white.opacity(index % 5 == 0 ? 0.85 : 0.35))
                    .frame(width: index % 5 == 0 ? 1.3 : 0.7,
                           height: index % 5 == 0 ? 5 : 3)
                    .offset(y: -33)
                    .rotationEffect(.degrees(Double(index) * 6))
            }

            // Needle: red north, white south.
            Capsule()
                .fill(LinearGradient(colors: [Color(red: 0.98, green: 0.30, blue: 0.24),
                                              Color(red: 0.85, green: 0.13, blue: 0.12)],
                                     startPoint: .top, endPoint: .bottom))
                .frame(width: 5.5, height: 27)
                .offset(y: -13.5)
                .rotationEffect(.degrees(28))

            Capsule()
                .fill(glyphWhite)
                .frame(width: 5.5, height: 27)
                .offset(y: 13.5)
                .rotationEffect(.degrees(28))

            Circle()
                .fill(Color.white)
                .frame(width: 6, height: 6)
        }
    }
}

// MARK: - Stocks

private struct StocksIconArt: View {
    var body: some View {
        ZStack {
            LinearGradient(colors: [Color(white: 0.17), Color(white: 0.05)],
                           startPoint: .top, endPoint: .bottom)

            ForEach(0..<4, id: \.self) { index in
                Rectangle()
                    .fill(Color.white.opacity(0.10))
                    .frame(width: 0.8, height: 100)
                    .offset(x: CGFloat(index) * 22 - 33)
            }

            // Chart line, drawn with sharp corners like a real quote chart.
            Path { p in
                p.move(to: CGPoint(x: 3, y: 64))
                p.addLine(to: CGPoint(x: 18, y: 55))
                p.addLine(to: CGPoint(x: 26, y: 62))
                p.addLine(to: CGPoint(x: 38, y: 46))
                p.addLine(to: CGPoint(x: 48, y: 54))
                p.addLine(to: CGPoint(x: 58, y: 40))
                p.addLine(to: CGPoint(x: 68, y: 46))
                p.addLine(to: CGPoint(x: 78, y: 34))
                p.addLine(to: CGPoint(x: 90, y: 40))
                p.addLine(to: CGPoint(x: 97, y: 32))
            }
            .stroke(Color.white,
                    style: StrokeStyle(lineWidth: 2.4, lineCap: .round, lineJoin: .round))
            .frame(width: 100, height: 100)
            .shadow(color: Color.white.opacity(0.30), radius: 2)

            Rectangle()
                .fill(Color(red: 0.30, green: 0.62, blue: 1.00))
                .frame(width: 1.6, height: 100)
                .offset(x: 8)

            Circle()
                .fill(Color(red: 0.30, green: 0.62, blue: 1.00))
                .frame(width: 9, height: 9)
                .overlay(Circle().strokeBorder(Color(red: 0.16, green: 0.40, blue: 0.85), lineWidth: 1))
                .offset(x: 8, y: -10)
        }
    }
}
