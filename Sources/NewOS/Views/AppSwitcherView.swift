import SwiftUI

/// The iOS 27 app switcher. Swipe up from the bottom edge and hold to open it.
/// Cards are nearly full screen, with a live-looking miniature of each app.
/// Swipe a card up to close that app.
struct AppSwitcherView: View {
    @EnvironmentObject private var os: NewOSState

    @State private var dragUp: CGFloat = 0

    private var cards: [NewOSAppID] { os.recents }

    var body: some View {
        GeometryReader { geo in
            let height = min(max(geo.size.height * 0.68, 420), 620)
            let width = height * 0.462

            ZStack {
                MeshWallpaperView(style: os.wallpaperStyle, animationEnabled: false)
                    .blur(radius: 26)
                    .overlay(Color.black.opacity(0.55))
                    .ignoresSafeArea()
                    .onTapGesture { os.setAppSwitcher(false) }

                VStack(spacing: 0) {
                    Spacer(minLength: 0)

                    ScrollView(.horizontal, showsIndicators: false) {
                        HStack(spacing: 18) {
                            SwitcherCardFrame(size: CGSize(width: width, height: height),
                                              onTap: { os.goHome() },
                                              onClose: nil) {
                                SwitcherHomePreview(style: os.wallpaperStyle)
                            }

                            ForEach(cards) { app in
                                SwitcherCardFrame(size: CGSize(width: width, height: height),
                                                  onTap: { os.open(app) },
                                                  onClose: {
                                    withAnimation(NewOSTheme.panel) {
                                        os.closeRecent(app)
                                    }
                                }) {
                                    SwitcherPreview(app: app)
                                }
                            }
                        }
                        .padding(.horizontal, 42)
                        .padding(.vertical, 8)
                    }
                    .frame(height: height + 16)

                    Spacer(minLength: 0)
                }
                .offset(y: dragUp)
            }
            .contentShape(Rectangle())
            .gesture(
                DragGesture(minimumDistance: 24)
                    .onChanged { value in
                        guard abs(value.translation.height) > abs(value.translation.width) else { return }
                        dragUp = min(0, value.translation.height)
                    }
                    .onEnded { value in
                        let swipeUp = value.translation.height < -70 ||
                            value.predictedEndTranslation.height < -150
                        withAnimation(NewOSTheme.panel) {
                            dragUp = 0
                            if swipeUp { os.setAppSwitcher(false) }
                        }
                    }
            )
        }
    }
}

// MARK: - Card frame

private struct SwitcherCardFrame<Content: View>: View {
    let size: CGSize
    let onTap: () -> Void
    let onClose: (() -> Void)?
    let content: Content

    @State private var drag: CGFloat = 0

    init(size: CGSize,
         onTap: @escaping () -> Void,
         onClose: (() -> Void)? = nil,
         @ViewBuilder content: () -> Content) {
        self.size = size
        self.onTap = onTap
        self.onClose = onClose
        self.content = content()
    }

    var body: some View {
        Button(action: onTap) {
            content
                .frame(width: size.width, height: size.height)
                .clipShape(RoundedRectangle(cornerRadius: 44, style: .continuous))
                .overlay(
                    RoundedRectangle(cornerRadius: 44, style: .continuous)
                        .strokeBorder(Color.white.opacity(0.12), lineWidth: 0.7)
                )
                .shadow(color: Color.black.opacity(0.50), radius: 30, x: 0, y: 16)
        }
        .buttonStyle(.plain)
        .offset(y: drag)
        .scaleEffect(1 + min(0, drag) / size.height * 0.06, anchor: .bottom)
        .gesture(
            DragGesture(minimumDistance: 20)
                .onChanged { value in
                    guard onClose != nil, value.translation.height < 0 else { return }
                    drag = value.translation.height
                }
                .onEnded { value in
                    guard onClose != nil else { return }
                    if value.translation.height < -80 ||
                        value.predictedEndTranslation.height < -180 {
                        onClose?()
                    } else {
                        withAnimation(NewOSTheme.springy) { drag = 0 }
                    }
                }
        )
    }
}

// MARK: - Home card

private struct SwitcherHomePreview: View {
    let style: WallpaperStyle

    /// A full-size Home page, drawn once and scaled to the card. That keeps
    /// widgets, icons and the dock in the same proportions as the real screen.
    private let designSize = CGSize(width: 402, height: 874)

    var body: some View {
        GeometryReader { geo in
            let scale = geo.size.width / designSize.width

            ZStack {
                MeshWallpaperView(style: style, animationEnabled: false)

                VStack(spacing: 0) {
                    statusBar

                    VStack(spacing: 14) {
                        HStack(spacing: 14) {
                            weatherWidget
                            calendarWidget
                        }
                        .frame(height: 158)

                        LazyVGrid(
                            columns: Array(repeating: GridItem(.flexible(), spacing: 12), count: 4),
                            spacing: 18
                        ) {
                            ForEach(NewOSAppID.library.prefix(20)) { app in
                                VStack(spacing: 4) {
                                    NewOSAppIcon(app: app, size: 60)
                                    Text(app.shortTitle)
                                        .font(.system(size: 11, weight: .regular))
                                        .foregroundColor(.white.opacity(0.9))
                                        .lineLimit(1)
                                        .minimumScaleFactor(0.7)
                                }
                            }
                        }

                        Spacer(minLength: 0)

                        HStack(spacing: 24) {
                            ForEach(NewOSAppID.defaultDock) { app in
                                NewOSAppIcon(app: app, size: 60)
                            }
                        }
                        .padding(.horizontal, 20)
                        .frame(height: 82)
                        .background(Capsule().fill(Color.white.opacity(0.14)))
                        .overlay(Capsule().strokeBorder(Color.white.opacity(0.10), lineWidth: 0.8))

                        HStack(spacing: 5) {
                            Image(systemName: "magnifyingglass")
                                .font(.system(size: 10, weight: .semibold))
                            Text("Search")
                                .font(.system(size: 12, weight: .medium))
                        }
                        .foregroundColor(.white.opacity(0.85))
                        .padding(.horizontal, 14)
                        .frame(height: 34)
                        .background(Capsule().fill(Color.white.opacity(0.18)))

                        HStack(spacing: 6) {
                            ForEach(0..<3, id: \.self) { index in
                                Circle()
                                    .fill(Color.white.opacity(index == 0 ? 0.9 : 0.35))
                                    .frame(width: 6, height: 6)
                            }
                        }
                        .padding(.top, 2)
                    }
                    .padding(.horizontal, 24)
                    .padding(.top, 8)
                    .padding(.bottom, 12)
                }
                .frame(width: designSize.width, height: designSize.height)

                VStack {
                    Spacer(minLength: 0)
                    Capsule()
                        .fill(Color.white.opacity(0.9))
                        .frame(width: 140, height: 5)
                        .padding(.bottom, 8)
                }
                .frame(width: designSize.width, height: designSize.height)
            }
            .frame(width: designSize.width, height: designSize.height)
            .scaleEffect(scale, anchor: .topLeading)
            .frame(width: geo.size.width, height: geo.size.height, alignment: .topLeading)
        }
    }

    private var statusBar: some View {
        HStack {
            Text("9:41")
                .font(.system(size: 15, weight: .semibold))
            Spacer(minLength: 0)
            HStack(spacing: 6) {
                Image(systemName: "cellularbars")
                    .font(.system(size: 11, weight: .semibold))
                Image(systemName: "wifi")
                    .font(.system(size: 12, weight: .semibold))
                Image(systemName: "battery.100")
                    .font(.system(size: 14, weight: .regular))
            }
        }
        .foregroundColor(.white)
        .padding(.horizontal, 24)
        .frame(height: 54)
        .background(
            Capsule()
                .fill(Color.black)
                .frame(width: 118, height: 34)
                .offset(y: -2)
        )
    }

    private var weatherWidget: some View {
        ZStack(alignment: .topLeading) {
            LinearGradient(colors: [Color(red: 0.34, green: 0.46, blue: 0.82),
                                    Color(red: 0.34, green: 0.27, blue: 0.62)],
                           startPoint: .topLeading,
                           endPoint: .bottomTrailing)

            VStack(alignment: .leading, spacing: 0) {
                HStack(spacing: 0) {
                    Text("Cupertino")
                        .font(.system(size: 11, weight: .semibold))
                    Spacer(minLength: 0)
                    Image(systemName: "moon.stars.fill")
                        .font(.system(size: 12))
                }
                Spacer(minLength: 0)
                Text("5°")
                    .font(.system(size: 44, weight: .regular))
                Text("Clear")
                    .font(.system(size: 13, weight: .medium))
                    .opacity(0.85)
                Spacer(minLength: 0)
                Text("H:14°  L:4°")
                    .font(.system(size: 10, weight: .medium))
                    .opacity(0.70)
            }
            .foregroundColor(.white)
            .padding(14)
        }
        .clipShape(RoundedRectangle(cornerRadius: 22, style: .continuous))
        .overlay(
            RoundedRectangle(cornerRadius: 22, style: .continuous)
                .strokeBorder(Color.white.opacity(0.16), lineWidth: 0.8)
        )
    }

    private var calendarWidget: some View {
        VStack(alignment: .leading, spacing: 0) {
            Text(weekday)
                .font(.system(size: 10, weight: .bold))
                .foregroundColor(Color(red: 0.94, green: 0.26, blue: 0.24))
            Text(dayNumber)
                .font(.system(size: 42, weight: .light))
                .foregroundColor(.black)
            Spacer(minLength: 0)
            Text("No Events Today")
                .font(.system(size: 9, weight: .medium))
                .foregroundColor(.black.opacity(0.45))
        }
        .padding(14)
        .frame(maxWidth: .infinity, maxHeight: .infinity, alignment: .topLeading)
        .background(Color.white)
        .clipShape(RoundedRectangle(cornerRadius: 22, style: .continuous))
    }

    private var weekday: String {
        let formatter = DateFormatter()
        formatter.dateFormat = "EEE"
        return formatter.string(from: Date()).uppercased()
    }

    private var dayNumber: String {
        "\(Calendar.current.component(.day, from: Date()))"
    }
}

// MARK: - App preview

private struct SwitcherPreview: View {
    let app: NewOSAppID

    var body: some View {
        ZStack(alignment: .top) {
            background

            content
                .padding(.horizontal, 14)
                .padding(.top, 32)
                .padding(.bottom, 22)

            VStack(spacing: 0) {
                MiniStatusBar()
                Spacer(minLength: 0)
                MiniHomeIndicator()
            }
            .padding(.horizontal, 14)
            .padding(.top, 13)
            .padding(.bottom, 8)
        }
    }

    @ViewBuilder
    private var background: some View {
        switch app {
        case .weather:
            LinearGradient(colors: [Color(red: 0.18, green: 0.46, blue: 0.86),
                                    Color(red: 0.03, green: 0.14, blue: 0.36)],
                           startPoint: .top, endPoint: .bottom)
        case .music:
            LinearGradient(colors: [Color(red: 0.56, green: 0.08, blue: 0.26),
                                    Color(red: 0.10, green: 0.02, blue: 0.08)],
                           startPoint: .topLeading, endPoint: .bottomTrailing)
        case .maps:
            MiniMapCanvas()
        case .photos:
            Color.black
        case .safari:
            Color(white: 0.10)
        default:
            Color(red: 0.06, green: 0.06, blue: 0.07)
        }
    }

    @ViewBuilder
    private var content: some View {
        switch app {
        case .settings:
            MiniSettingsView()
        case .messages:
            MiniMessagesView()
        case .phone, .facetime:
            MiniPhoneView(app: app)
        case .mail:
            MiniMailView()
        case .weather:
            MiniWeatherView()
        case .photos:
            MiniPhotosView()
        case .maps:
            MiniMapsView()
        case .calendar:
            MiniCalendarView()
        case .music:
            MiniMusicView()
        case .calculator:
            MiniCalculatorView()
        case .notes:
            MiniNotesView()
        case .safari:
            MiniSafariView()
        case .appleIntelligence:
            MiniIntelligenceView()
        default:
            MiniGenericView(app: app)
        }
    }
}

// MARK: - Shared miniature chrome

private struct MiniStatusBar: View {
    var body: some View {
        HStack(spacing: 0) {
            Text(TimeFormat.clock(Date()))
                .font(.system(size: 8, weight: .semibold))

            Spacer(minLength: 0)

            HStack(spacing: 4) {
                HStack(alignment: .bottom, spacing: 1) {
                    ForEach(0..<4, id: \.self) { index in
                        Capsule()
                            .fill(Color.white.opacity(index == 3 ? 0.45 : 0.9))
                            .frame(width: 1.5, height: CGFloat(2 + index))
                    }
                }
                .frame(height: 5)

                Image(systemName: "wifi")
                    .font(.system(size: 7, weight: .semibold))

                RoundedRectangle(cornerRadius: 2, style: .continuous)
                    .strokeBorder(Color.white.opacity(0.45), lineWidth: 0.6)
                    .frame(width: 14, height: 7)
                    .overlay(
                        RoundedRectangle(cornerRadius: 1.2, style: .continuous)
                            .fill(Color.white.opacity(0.9))
                            .frame(width: 10, height: 4.4)
                            .padding(.leading, 1.2),
                        alignment: .leading
                    )
            }
        }
        .foregroundColor(.white)
        .padding(.horizontal, 2)
    }
}

private struct MiniHomeIndicator: View {
    var body: some View {
        Capsule()
            .fill(Color.white.opacity(0.72))
            .frame(width: 62, height: 2.5)
            .frame(maxWidth: .infinity)
    }
}

private struct MiniBar: View {
    var width: CGFloat
    var height: CGFloat = 3.5
    var opacity: Double = 0.22

    var body: some View {
        Capsule()
            .fill(Color.white.opacity(opacity))
            .frame(width: width, height: height)
    }
}

private struct MiniSettingsRow: View {
    let symbol: String
    let color: Color
    let title: String

    var body: some View {
        HStack(spacing: 6) {
            Image(systemName: symbol)
                .font(.system(size: 6.5, weight: .semibold))
                .foregroundColor(.white)
                .frame(width: 15, height: 15)
                .background(
                    RoundedRectangle(cornerRadius: 3.5, style: .continuous)
                        .fill(color)
                )
            Text(title)
                .font(.system(size: 9.5))
                .foregroundColor(.white)
            Spacer(minLength: 0)
            Image(systemName: "chevron.right")
                .font(.system(size: 6, weight: .semibold))
                .foregroundColor(.white.opacity(0.35))
        }
        .padding(.horizontal, 7)
        .frame(height: 27)
    }
}

// MARK: - Settings

private struct MiniSettingsView: View {
    var body: some View {
        VStack(alignment: .leading, spacing: 7) {
            Text("Settings")
                .font(.system(size: 23, weight: .bold))

            HStack(spacing: 4) {
                Image(systemName: "magnifyingglass")
                    .font(.system(size: 8, weight: .semibold))
                Text("Search")
                    .font(.system(size: 9))
                Spacer(minLength: 0)
            }
            .foregroundColor(.white.opacity(0.45))
            .padding(.horizontal, 8)
            .frame(height: 21)
            .background(
                RoundedRectangle(cornerRadius: 7, style: .continuous)
                    .fill(Color.white.opacity(0.10))
            )

            HStack(spacing: 8) {
                Circle()
                    .fill(
                        LinearGradient(colors: [Color(red: 0.42, green: 0.38, blue: 0.95),
                                                Color(red: 0.63, green: 0.38, blue: 0.90)],
                                       startPoint: .topLeading, endPoint: .bottomTrailing)
                    )
                    .frame(width: 25, height: 25)
                    .overlay(
                        Text("i")
                            .font(.system(size: 12, weight: .semibold))
                            .foregroundColor(.white)
                    )

                VStack(alignment: .leading, spacing: 3) {
                    Text("iPhone")
                        .font(.system(size: 10.5, weight: .semibold))
                    MiniBar(width: 82, height: 3)
                }

                Spacer(minLength: 0)
            }
            .foregroundColor(.white)
            .padding(8)
            .background(
                RoundedRectangle(cornerRadius: 9, style: .continuous)
                    .fill(Color.white.opacity(0.06))
            )

            VStack(spacing: 0) {
                MiniSettingsRow(symbol: "photo.on.rectangle",
                                color: Color(red: 0.20, green: 0.52, blue: 0.98),
                                title: "Wallpaper")
                MiniSettingsRow(symbol: "sparkles",
                                color: Color(red: 0.62, green: 0.42, blue: 0.94),
                                title: "Glass depth")
                MiniSettingsRow(symbol: "circle.lefthalf.filled",
                                color: Color(red: 0.36, green: 0.46, blue: 0.86),
                                title: "Liquid Glass")
                MiniSettingsRow(symbol: "clock.fill",
                                color: Color(red: 0.98, green: 0.58, blue: 0.20),
                                title: "Compact lock clock")
            }
            .background(
                RoundedRectangle(cornerRadius: 9, style: .continuous)
                    .fill(Color.white.opacity(0.06))
            )

            Spacer(minLength: 0)
        }
        .foregroundColor(.white)
    }
}

// MARK: - Messages and phone

private struct MiniMessagesView: View {
    var body: some View {
        VStack(alignment: .leading, spacing: 9) {
            Text("Messages")
                .font(.system(size: 23, weight: .bold))

            ForEach(0..<4, id: \.self) { index in
                HStack(spacing: 7) {
                    Circle()
                        .fill(Color(white: 0.30))
                        .frame(width: 21, height: 21)
                        .overlay(
                            Image(systemName: "person.fill")
                                .font(.system(size: 9))
                                .foregroundColor(.white.opacity(0.6))
                        )

                    VStack(alignment: .leading, spacing: 3) {
                        MiniBar(width: CGFloat(70 + index * 9), opacity: 0.38)
                        MiniBar(width: CGFloat(92 - index * 6), height: 3, opacity: 0.16)
                    }

                    Spacer(minLength: 0)

                    Text("9:4\(index)")
                        .font(.system(size: 7))
                        .foregroundColor(.white.opacity(0.4))
                }
                .padding(.vertical, 1)
            }

            Spacer(minLength: 0)
        }
        .foregroundColor(.white)
    }
}

private struct MiniPhoneView: View {
    let app: NewOSAppID

    var body: some View {
        VStack(alignment: .leading, spacing: 9) {
            Text(app == .facetime ? "FaceTime" : "Recents")
                .font(.system(size: 23, weight: .bold))

            HStack(spacing: 14) {
                ForEach(["clock.fill", "star.fill", "person.crop.circle"], id: \.self) { symbol in
                    VStack(spacing: 4) {
                        Image(systemName: symbol)
                            .font(.system(size: 10, weight: .semibold))
                        Circle()
                            .fill(Color.white.opacity(0.18))
                            .frame(width: 3, height: 3)
                            .opacity(symbol == "clock.fill" ? 1 : 0)
                    }
                }
                Spacer(minLength: 0)
            }
            .foregroundColor(.white.opacity(0.75))

            ForEach(0..<5, id: \.self) { index in
                HStack(spacing: 7) {
                    Image(systemName: "phone.arrow.up.right.fill")
                        .font(.system(size: 7))
                        .foregroundColor(.white)
                        .frame(width: 20, height: 20)
                        .background(Circle().fill(Color(red: 0.18, green: 0.72, blue: 0.28)))

                    VStack(alignment: .leading, spacing: 3) {
                        MiniBar(width: CGFloat(78 + index * 7), opacity: 0.38)
                        MiniBar(width: 54, height: 3, opacity: 0.16)
                    }

                    Spacer(minLength: 0)

                    Text("9:3\(index)")
                        .font(.system(size: 7))
                        .foregroundColor(.white.opacity(0.4))
                }
            }

            Spacer(minLength: 0)
        }
        .foregroundColor(.white)
    }
}

private struct MiniMailView: View {
    var body: some View {
        VStack(alignment: .leading, spacing: 9) {
            Text("Inbox")
                .font(.system(size: 23, weight: .bold))

            ForEach(0..<5, id: \.self) { index in
                HStack(spacing: 7) {
                    Circle()
                        .fill(Color(red: 0.20, green: 0.52, blue: 1.00))
                        .frame(width: 5, height: 5)
                        .opacity(index < 3 ? 1 : 0)

                    VStack(alignment: .leading, spacing: 3) {
                        MiniBar(width: CGFloat(58 + index * 6), opacity: 0.40)
                        MiniBar(width: CGFloat(96 - index * 7), height: 3, opacity: 0.16)
                    }

                    Spacer(minLength: 0)

                    Text("9:\(30 + index)")
                        .font(.system(size: 7))
                        .foregroundColor(.white.opacity(0.4))
                }
            }

            Spacer(minLength: 0)
        }
        .foregroundColor(.white)
    }
}

// MARK: - Weather

private struct MiniWeatherView: View {
    var body: some View {
        VStack(spacing: 0) {
            HStack {
                Text("Weather")
                    .font(.system(size: 22, weight: .bold))
                Spacer(minLength: 0)
                Image(systemName: "map")
                    .font(.system(size: 10, weight: .semibold))
            }

            Spacer(minLength: 6)

            Image(systemName: "cloud.sun.fill")
                .font(.system(size: 44, weight: .regular))

            Text("Local forecast")
                .font(.system(size: 9.5, weight: .medium))
                .opacity(0.75)
                .padding(.top, 4)

            Spacer(minLength: 8)

            HStack(spacing: 0) {
                ForEach(0..<4, id: \.self) { index in
                    VStack(spacing: 5) {
                        Text(index == 0 ? "Now" : "\(index + 12)PM")
                            .font(.system(size: 7.5, weight: .medium))
                            .opacity(0.7)
                        Image(systemName: index % 2 == 0 ? "cloud.sun.fill" : "cloud.fill")
                            .font(.system(size: 11))
                        Capsule()
                            .fill(Color.white.opacity(0.30))
                            .frame(width: 3, height: CGFloat(10 + index * 3))
                    }
                    .frame(maxWidth: .infinity)
                }
            }
            .padding(.vertical, 8)
            .background(
                RoundedRectangle(cornerRadius: 10, style: .continuous)
                    .fill(Color.white.opacity(0.12))
            )

            Spacer(minLength: 0)
        }
        .foregroundColor(.white)
        .padding(.top, 6)
    }
}

// MARK: - Photos

private struct MiniPhotosView: View {
    private let colors: [Color] = [
        Color(red: 0.96, green: 0.62, blue: 0.28),
        Color(red: 0.32, green: 0.62, blue: 0.90),
        Color(red: 0.72, green: 0.42, blue: 0.80),
        Color(red: 0.30, green: 0.70, blue: 0.52),
        Color(red: 0.90, green: 0.42, blue: 0.48),
        Color(red: 0.40, green: 0.54, blue: 0.92),
        Color(red: 0.92, green: 0.76, blue: 0.30),
        Color(red: 0.24, green: 0.62, blue: 0.66),
        Color(red: 0.80, green: 0.50, blue: 0.34)
    ]

    var body: some View {
        VStack(alignment: .leading, spacing: 8) {
            Text("Photos")
                .font(.system(size: 23, weight: .bold))
                .foregroundColor(.white)

            LazyVGrid(
                columns: Array(repeating: GridItem(.flexible(), spacing: 4), count: 3),
                spacing: 4
            ) {
                ForEach(0..<9, id: \.self) { index in
                    RoundedRectangle(cornerRadius: 4, style: .continuous)
                        .fill(
                            LinearGradient(
                                colors: [colors[index], colors[index].opacity(0.55)],
                                startPoint: .topLeading,
                                endPoint: .bottomTrailing
                            )
                        )
                        .frame(height: 62)
                }
            }

            Spacer(minLength: 0)

            HStack {
                ForEach(["photo", "square.grid.2x2", "magnifyingglass"], id: \.self) { symbol in
                    Image(systemName: symbol)
                        .font(.system(size: 10, weight: .medium))
                        .foregroundColor(.white.opacity(0.8))
                        .frame(maxWidth: .infinity)
                }
            }
            .padding(.vertical, 5)
        }
    }
}

// MARK: - Maps

private struct MiniMapCanvas: View {
    var body: some View {
        GeometryReader { geo in
            ZStack {
                LinearGradient(colors: [Color(red: 0.88, green: 0.90, blue: 0.80),
                                        Color(red: 0.80, green: 0.86, blue: 0.78)],
                               startPoint: .top, endPoint: .bottom)

                Path { path in
                    path.move(to: CGPoint(x: 0, y: geo.size.height * 0.32))
                    path.addLine(to: CGPoint(x: geo.size.width, y: geo.size.height * 0.48))
                }
                .stroke(Color.white.opacity(0.95), style: StrokeStyle(lineWidth: 7, lineCap: .round))

                Path { path in
                    path.move(to: CGPoint(x: geo.size.width * 0.30, y: 0))
                    path.addLine(to: CGPoint(x: geo.size.width * 0.58, y: geo.size.height))
                }
                .stroke(Color.white.opacity(0.90), style: StrokeStyle(lineWidth: 5, lineCap: .round))

                Path { path in
                    path.move(to: CGPoint(x: 0, y: geo.size.height * 0.72))
                    path.addLine(to: CGPoint(x: geo.size.width, y: geo.size.height * 0.60))
                }
                .stroke(Color(red: 0.98, green: 0.80, blue: 0.36), style: StrokeStyle(lineWidth: 3, lineCap: .round))

                Rectangle()
                    .fill(Color(red: 0.72, green: 0.82, blue: 0.66))
                    .frame(width: geo.size.width * 0.28, height: geo.size.width * 0.20)
                    .position(x: geo.size.width * 0.20, y: geo.size.height * 0.58)
            }
        }
    }
}

private struct MiniMapsView: View {
    var body: some View {
        VStack(spacing: 0) {
            HStack(spacing: 5) {
                Image(systemName: "magnifyingglass")
                    .font(.system(size: 8, weight: .semibold))
                Text("Search Maps")
                    .font(.system(size: 9))
                Spacer(minLength: 0)
            }
            .foregroundColor(.black.opacity(0.55))
            .padding(.horizontal, 10)
            .frame(height: 26)
            .background(Capsule().fill(Color.white.opacity(0.92)))

            Spacer(minLength: 0)

            HStack(spacing: 8) {
                VStack(alignment: .leading, spacing: 4) {
                    Text("Cupertino")
                        .font(.system(size: 10.5, weight: .semibold))
                    MiniBar(width: 88, height: 3, opacity: 0.30)
                }
                .foregroundColor(.black)

                Spacer(minLength: 0)

                Image(systemName: "location.fill")
                    .font(.system(size: 9))
                    .foregroundColor(.white)
                    .frame(width: 24, height: 24)
                    .background(Circle().fill(Color(red: 0.16, green: 0.48, blue: 1.0)))
            }
            .padding(9)
            .background(
                RoundedRectangle(cornerRadius: 11, style: .continuous)
                    .fill(Color.white.opacity(0.94))
            )
        }
        .padding(.top, 2)
    }
}

// MARK: - Calendar

private struct MiniCalendarView: View {
    private static let weekdays = ["S", "M", "T", "W", "T", "F", "S"]

    private var monthTitle: String {
        Date().formatted(.dateTime.month(.wide).year())
    }

    private var today: Int {
        Calendar.current.component(.day, from: Date())
    }

    private var cells: [Int?] {
        let calendar = Calendar.current
        guard let first = calendar.date(from: calendar.dateComponents([.year, .month], from: Date())),
              let range = calendar.range(of: .day, in: .month, for: first) else { return [] }
        let leading = calendar.component(.weekday, from: first) - 1
        var output: [Int?] = Array(repeating: nil, count: leading)
        output.append(contentsOf: range.map { Optional($0) })
        while output.count % 7 != 0 { output.append(nil) }
        return output
    }

    var body: some View {
        VStack(alignment: .leading, spacing: 7) {
            Text(monthTitle)
                .font(.system(size: 18, weight: .bold))
                .foregroundColor(.white)

            HStack(spacing: 0) {
                ForEach(Array(Self.weekdays.enumerated()), id: \.offset) { _, day in
                    Text(day)
                        .font(.system(size: 7, weight: .semibold))
                        .foregroundColor(.white.opacity(0.45))
                        .frame(maxWidth: .infinity)
                }
            }

            LazyVGrid(
                columns: Array(repeating: GridItem(.flexible(), spacing: 2), count: 7),
                spacing: 2
            ) {
                ForEach(Array(cells.enumerated()), id: \.offset) { _, day in
                    Group {
                        if let day = day {
                            Text("\(day)")
                                .font(.system(size: 8.5, weight: day == today ? .bold : .regular))
                                .foregroundColor(day == today ? .white : Color.white.opacity(0.85))
                                .frame(width: 22, height: 22)
                                .background(
                                    Circle()
                                        .fill(Color(red: 0.94, green: 0.24, blue: 0.22))
                                        .opacity(day == today ? 1 : 0)
                                )
                        } else {
                            Color.clear.frame(width: 22, height: 22)
                        }
                    }
                }
            }

            Spacer(minLength: 0)
        }
    }
}

// MARK: - Music

private struct MiniMusicView: View {
    var body: some View {
        VStack(spacing: 10) {
            HStack {
                Text("Music")
                    .font(.system(size: 21, weight: .bold))
                Spacer(minLength: 0)
            }

            Spacer(minLength: 4)

            RoundedRectangle(cornerRadius: 10, style: .continuous)
                .fill(
                    LinearGradient(colors: [Color(red: 1.00, green: 0.42, blue: 0.48),
                                            Color(red: 0.58, green: 0.06, blue: 0.24)],
                                   startPoint: .topLeading, endPoint: .bottomTrailing)
                )
                .frame(width: 104, height: 104)
                .overlay(
                    Image(systemName: "music.note")
                        .font(.system(size: 34, weight: .medium))
                        .foregroundColor(.white.opacity(0.9))
                )

            VStack(spacing: 4) {
                Text("Music")
                    .font(.system(size: 12, weight: .semibold))
                Text("Not Playing")
                    .font(.system(size: 8.5))
                    .opacity(0.55)
            }
            .foregroundColor(.white)

            HStack(spacing: 22) {
                Image(systemName: "backward.fill")
                Image(systemName: "pause.fill")
                    .font(.system(size: 18))
                Image(systemName: "forward.fill")
            }
            .font(.system(size: 12))
            .foregroundColor(.white.opacity(0.9))

            Spacer(minLength: 0)
        }
    }
}

// MARK: - Calculator

private struct MiniCalculatorView: View {
    private let keys = ["AC", "±", "%", "÷",
                        "7", "8", "9", "×",
                        "4", "5", "6", "−",
                        "1", "2", "3", "+",
                        "0", ".", "="]

    var body: some View {
        VStack(spacing: 6) {
            Spacer(minLength: 0)

            Text("0")
                .font(.system(size: 34, weight: .light))
                .foregroundColor(.white)
                .frame(maxWidth: .infinity, alignment: .trailing)

            LazyVGrid(
                columns: Array(repeating: GridItem(.flexible(), spacing: 6), count: 4),
                spacing: 6
            ) {
                ForEach(Array(keys.enumerated()), id: \.offset) { index, key in
                    Text(key)
                        .font(.system(size: 11, weight: .medium))
                        .foregroundColor(.white)
                        .frame(width: 38, height: 38)
                        .background(
                            Circle().fill(
                                index % 4 == 3
                                    ? Color(red: 1.00, green: 0.58, blue: 0.16)
                                    : (index == 0 ? Color(white: 0.62) : Color(white: 0.24))
                            )
                        )
                }

                Color.clear.frame(height: 38)
            }

            Spacer(minLength: 0)
        }
        .padding(.top, 24)
    }
}

// MARK: - Notes

private struct MiniNotesView: View {
    var body: some View {
        VStack(alignment: .leading, spacing: 9) {
            Text("Notes")
                .font(.system(size: 23, weight: .bold))

            Text("Today")
                .font(.system(size: 8, weight: .semibold))
                .foregroundColor(.white.opacity(0.45))

            ForEach(0..<4, id: \.self) { index in
                HStack(spacing: 7) {
                    Capsule()
                        .fill(Color(red: 1.00, green: 0.80, blue: 0.25))
                        .frame(width: 3, height: 24)
                    VStack(alignment: .leading, spacing: 4) {
                        MiniBar(width: CGFloat(96 + index * 8), opacity: 0.34)
                        MiniBar(width: CGFloat(120 - index * 12), height: 3, opacity: 0.14)
                    }
                }
                .padding(7)
                .frame(maxWidth: .infinity, alignment: .leading)
                .background(
                    RoundedRectangle(cornerRadius: 8, style: .continuous)
                        .fill(Color.white.opacity(0.07))
                )
            }

            Spacer(minLength: 0)
        }
        .foregroundColor(.white)
    }
}

// MARK: - Safari

private struct MiniSafariView: View {
    var body: some View {
        VStack(spacing: 9) {
            HStack(spacing: 5) {
                Image(systemName: "magnifyingglass")
                    .font(.system(size: 7, weight: .semibold))
                Text("Search or enter website")
                    .font(.system(size: 8))
                Spacer(minLength: 0)
            }
            .foregroundColor(.white.opacity(0.45))
            .padding(.horizontal, 9)
            .frame(height: 23)
            .background(
                RoundedRectangle(cornerRadius: 8, style: .continuous)
                    .fill(Color.white.opacity(0.10))
            )

            VStack(alignment: .leading, spacing: 7) {
                MiniBar(width: 130, height: 6, opacity: 0.30)
                MiniBar(width: 210, height: 3, opacity: 0.14)
                MiniBar(width: 190, height: 3, opacity: 0.14)
                MiniBar(width: 204, height: 3, opacity: 0.14)

                RoundedRectangle(cornerRadius: 7, style: .continuous)
                    .fill(
                        LinearGradient(colors: [Color(red: 0.22, green: 0.46, blue: 0.86),
                                                Color(red: 0.10, green: 0.22, blue: 0.48)],
                                       startPoint: .topLeading, endPoint: .bottomTrailing)
                    )
                    .frame(height: 96)
                    .padding(.vertical, 5)
            }
            .padding(10)
            .frame(maxWidth: .infinity, alignment: .leading)
            .background(
                RoundedRectangle(cornerRadius: 9, style: .continuous)
                    .fill(Color.white.opacity(0.06))
            )

            Spacer(minLength: 0)

            HStack {
                Image(systemName: "chevron.left")
                Spacer()
                Image(systemName: "chevron.right")
                Spacer()
                Image(systemName: "square.and.arrow.up")
                Spacer()
                Image(systemName: "book")
                Spacer()
                Image(systemName: "square.on.square")
            }
            .font(.system(size: 10, weight: .medium))
            .foregroundColor(Color(red: 0.35, green: 0.68, blue: 1.0))
            .padding(.horizontal, 8)
        }
    }
}

// MARK: - Apple Intelligence

private struct MiniIntelligenceView: View {
    var body: some View {
        VStack(spacing: 12) {
            Spacer(minLength: 10)

            Circle()
                .fill(NewOSTheme.siriGradient)
                .frame(width: 62, height: 62)
                .blur(radius: 1)

            Text("Apple Intelligence")
                .font(.system(size: 17, weight: .semibold))
                .foregroundColor(.white)

            Text("On device. Private by design.")
                .font(.system(size: 8.5))
                .foregroundColor(.white.opacity(0.55))

            HStack(spacing: 5) {
                Image(systemName: "sparkles")
                    .font(.system(size: 9))
                Text("Ask anything")
                    .font(.system(size: 9))
                Spacer(minLength: 0)
                Image(systemName: "arrow.up")
                    .font(.system(size: 8, weight: .bold))
            }
            .foregroundColor(.white.opacity(0.85))
            .padding(.horizontal, 10)
            .frame(height: 30)
            .background(
                RoundedRectangle(cornerRadius: 15, style: .continuous)
                    .fill(Color.white.opacity(0.12))
            )
            .padding(.top, 4)

            Spacer(minLength: 0)
        }
        .padding(.top, 12)
    }
}

// MARK: - Generic app

private struct MiniGenericView: View {
    let app: NewOSAppID

    var body: some View {
        VStack(alignment: .leading, spacing: 9) {
            HStack {
                Text(app.title)
                    .font(.system(size: 21, weight: .bold))
                    .lineLimit(1)
                    .minimumScaleFactor(0.7)
                Spacer(minLength: 0)
            }

            NewOSAppIcon(app: app, size: 40)

            ForEach(0..<3, id: \.self) { index in
                HStack(spacing: 7) {
                    RoundedRectangle(cornerRadius: 3, style: .continuous)
                        .fill(app.accentColor.opacity(0.55))
                        .frame(width: 20, height: 20)
                    VStack(alignment: .leading, spacing: 3) {
                        MiniBar(width: CGFloat(98 + index * 10), opacity: 0.32)
                        MiniBar(width: CGFloat(64 - index * 8), height: 3, opacity: 0.14)
                    }
                    Spacer(minLength: 0)
                }
                .padding(7)
                .background(
                    RoundedRectangle(cornerRadius: 8, style: .continuous)
                        .fill(Color.white.opacity(0.07))
                )
            }

            Spacer(minLength: 0)
        }
        .foregroundColor(.white)
    }
}
