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
                    // Glass sheen across the top third.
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
                .shadow(color: Color.black.opacity(0.30), radius: size * 0.10, x: 0, y: size * 0.045)
        }
        .frame(width: size, height: size)
    }

    @ViewBuilder
    private var art: some View {
        switch app {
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
        case .none: Color.clear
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
