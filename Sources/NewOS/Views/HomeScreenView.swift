import SwiftUI
import UIKit

/// The NewOS Home Screen: status island, glass app grid, real app
/// launchers that use URL schemes, and the floating glass dock.
struct HomeScreenView: View {
    @EnvironmentObject private var os: NewOSState
    @Environment(\.glassDarkMode) private var darkMode

    @State private var isEditing = false
    @State private var missingApp: RealAppShortcut?

    private let columns = Array(repeating: GridItem(.flexible(), spacing: 12), count: 4)

    var body: some View {
        GeometryReader { geo in
            VStack(spacing: 0) {
                DynamicIslandView()
                    .padding(.top, max(46, geo.safeAreaInsets.top + 10))

                Spacer(minLength: 10)

                if isEditing {
                    HStack {
                        Text("Tap an icon to add it to the Dock")
                            .font(.system(size: 10, weight: .medium))
                            .foregroundColor(.white.opacity(0.75))
                        Spacer()
                        Button(action: {
                            withAnimation(NewOSTheme.springy) { isEditing = false }
                        }) {
                            Text("Done")
                                .font(.system(size: 11, weight: .semibold))
                                .foregroundColor(.white)
                                .padding(.horizontal, 12)
                                .padding(.vertical, 6)
                                .liquidGlass(cornerRadius: 14, interactive: false)
                        }
                        .buttonStyle(PlainButtonStyle())
                    }
                    .padding(.horizontal, 4)
                    .padding(.bottom, 8)
                    .transition(.opacity)
                }

                appGrid

                realAppRow
                    .padding(.top, 18)

                Spacer(minLength: 12)

                dock
            }
            .padding(.horizontal, 18)
            .padding(.bottom, 26)
            .frame(maxWidth: .infinity, maxHeight: .infinity)
        }
        .alert("\(missingApp?.name ?? "App") is not installed",
               isPresented: Binding(
                   get: { missingApp != nil },
                   set: { isPresented in if !isPresented { missingApp = nil } }
               ),
               presenting: missingApp) { shortcut in
            Button("OK", role: .cancel) { missingApp = nil }
        } message: { shortcut in
            Text("NewOS asked the system to open \(shortcut.scheme), but no app answered. Install the app, then try again.")
        }
    }

    // MARK: App grid

    private var appGrid: some View {
        LazyVGrid(columns: columns, spacing: 16) {
            ForEach(NewOSAppID.library) { app in
                AppIconView(app: app,
                            isEditing: isEditing,
                            isInDock: os.dockApps.contains(app)) {
                    if isEditing {
                        if os.dockApps.contains(app) {
                            os.removeFromDock(app)
                        } else {
                            os.addToDock(app)
                        }
                    } else {
                        os.open(app)
                    }
                }
            }
        }
        .padding(.vertical, 4)
        .onLongPressGesture(minimumDuration: 0.45) {
            withAnimation(NewOSTheme.springy) {
                isEditing = true
            }
            Haptics.impact(.medium, enabled: os.hapticsEnabled)
        }
    }

    // MARK: Real app launchers

    private var realAppRow: some View {
        VStack(spacing: 8) {
            HStack {
                Text("Real apps")
                    .font(.system(size: 10, weight: .semibold))
                    .foregroundColor(.white.opacity(0.7))
                Spacer()
                Text("URL schemes")
                    .font(.system(size: 9, weight: .regular))
                    .foregroundColor(.white.opacity(0.45))
            }
            .padding(.horizontal, 4)

            ScrollView(.horizontal, showsIndicators: false) {
                HStack(spacing: 9) {
                    ForEach(RealAppShortcut.all) { shortcut in
                        Button(action: { launch(shortcut) }) {
                            HStack(spacing: 6) {
                                Image(systemName: shortcut.symbolName)
                                    .font(.system(size: 12, weight: .semibold))
                                Text(shortcut.name)
                                    .font(.system(size: 12, weight: .semibold))
                            }
                            .foregroundColor(.white)
                            .padding(.horizontal, 13)
                            .padding(.vertical, 9)
                            .liquidGlass(cornerRadius: 19,
                                         tint: shortcut.color,
                                         tintOpacity: 0.28,
                                         borderWidth: 1.0)
                        }
                        .buttonStyle(PlainButtonStyle())
                    }
                }
                .padding(.vertical, 4)
                .padding(.horizontal, 2)
            }
        }
    }

    private func launch(_ shortcut: RealAppShortcut) {
        guard let url = URL(string: shortcut.scheme) else { return }
        if UIApplication.shared.canOpenURL(url) {
            UIApplication.shared.open(url, options: [:], completionHandler: nil)
            Haptics.impact(.light, enabled: os.hapticsEnabled)
        } else {
            missingApp = shortcut
        }
    }

    // MARK: Dock

    private var dock: some View {
        HStack(spacing: 18) {
            ForEach(os.dockApps) { app in
                Button(action: {
                    if isEditing {
                        os.removeFromDock(app)
                    } else {
                        os.open(app)
                    }
                }) {
                    ZStack {
                        RoundedRectangle(cornerRadius: 16, style: .continuous)
                            .fill(LinearGradient(colors: app.gradient,
                                                 startPoint: .topLeading,
                                                 endPoint: .bottomTrailing))
                        Image(systemName: app.symbolName)
                            .font(.system(size: 22, weight: .semibold))
                            .foregroundColor(.white)
                        if isEditing {
                            VStack {
                                HStack {
                                    Spacer()
                                    Image(systemName: "minus.circle.fill")
                                        .font(.system(size: 14))
                                        .foregroundColor(.white)
                                        .background(Circle().fill(Color.black.opacity(0.5)))
                                }
                                Spacer()
                            }
                        }
                    }
                    .frame(width: 50, height: 50)
                    .liquidGlass(cornerRadius: 16,
                                 tint: app.accentColor,
                                 tintOpacity: 0.18,
                                 interactive: false)
                }
                .buttonStyle(IconButtonStyle())
            }

            Button(action: { os.activateSiri() }) {
                AIOrbView(size: 46, isActive: os.isSiriActive)
            }
            .buttonStyle(IconButtonStyle())
        }
        .padding(.horizontal, 16)
        .padding(.vertical, 11)
        .liquidGlass(cornerRadius: 32, fillOpacity: 0.20, interactive: false)
    }
}

// MARK: - App icon

struct AppIconView: View {
    let app: NewOSAppID
    var isEditing: Bool
    var isInDock: Bool
    var action: () -> Void

    @State private var wobble = false

    var body: some View {
        Button(action: action) {
            VStack(spacing: 6) {
                ZStack {
                    RoundedRectangle(cornerRadius: 19, style: .continuous)
                        .fill(
                            LinearGradient(colors: app.gradient,
                                           startPoint: .topLeading,
                                           endPoint: .bottomTrailing)
                        )

                    Image(systemName: app.symbolName)
                        .font(.system(size: 26, weight: .semibold))
                        .foregroundColor(.white)
                        .shadow(color: Color.black.opacity(0.28), radius: 3, y: 1)

                    if isEditing {
                        VStack {
                            HStack {
                                Spacer()
                                Image(systemName: isInDock ? "checkmark.circle.fill" : "plus.circle.fill")
                                    .font(.system(size: 15))
                                    .foregroundColor(.white)
                                    .background(Circle().fill(Color.black.opacity(0.45)))
                            }
                            Spacer()
                        }
                        .padding(5)
                    }
                }
                .frame(width: 62, height: 62)
                .liquidGlass(cornerRadius: 19,
                             tint: app.accentColor,
                             tintOpacity: 0.20,
                             interactive: false)

                Text(app.title)
                    .font(.system(size: 10, weight: .medium))
                    .foregroundColor(.white.opacity(0.92))
                    .lineLimit(1)
                    .shadow(color: Color.black.opacity(0.35), radius: 4, y: 1)
            }
            .frame(maxWidth: .infinity)
            .rotationEffect(.degrees(isEditing ? (wobble ? 1.4 : -1.4) : 0))
        }
        .buttonStyle(IconButtonStyle())
        .onChange(of: isEditing) { editing in
            if editing {
                withAnimation(NewOSTheme.jiggle) {
                    wobble = true
                }
            } else {
                withAnimation(.easeOut(duration: 0.16)) {
                    wobble = false
                }
            }
        }
    }
}

// MARK: - Button styles

struct IconButtonStyle: ButtonStyle {
    func makeBody(configuration: Configuration) -> some View {
        configuration.label
            .scaleEffect(configuration.isPressed ? 0.90 : 1)
            .brightness(configuration.isPressed ? 0.06 : 0)
            .animation(NewOSTheme.springy, value: configuration.isPressed)
    }
}

// MARK: - Dynamic Island

/// The pill at the top of the Home Screen. Tap it to see music,
/// the timer and the assistant status.
struct DynamicIslandView: View {
    @EnvironmentObject private var os: NewOSState

    var body: some View {
        Group {
            if os.isIslandExpanded {
                expandedIsland
            } else {
                collapsedIsland
            }
        }
        .animation(NewOSTheme.springy, value: os.isIslandExpanded)
    }

    private var collapsedIsland: some View {
        Button(action: { os.toggleIsland() }) {
            HStack(spacing: 9) {
                EqualizerBars(isActive: os.nowPlaying.isPlaying, color: .white)
                    .frame(width: 16)
                Text(os.statusSummary)
                    .font(.system(size: 11, weight: .semibold).monospacedDigit())
                    .foregroundColor(.white.opacity(0.92))
                    .lineLimit(1)
                Image(systemName: "chevron.down")
                    .font(.system(size: 9, weight: .bold))
                    .foregroundColor(.white.opacity(0.55))
            }
            .padding(.horizontal, 15)
            .padding(.vertical, 9)
            .frame(width: 168)
            .liquidGlass(cornerRadius: 19, fillOpacity: 0.62, interactive: false)
        }
        .buttonStyle(PlainButtonStyle())
    }

    private var expandedIsland: some View {
        VStack(spacing: 11) {
            Button(action: { os.toggleIsland() }) {
                HStack(spacing: 8) {
                    Text("NewOS")
                        .font(.system(size: 11, weight: .bold))
                    Text(os.isLocked ? "Locked" : "Home")
                        .font(.system(size: 9, weight: .medium))
                        .padding(.horizontal, 6)
                        .padding(.vertical, 2)
                        .background(Capsule().fill(Color.white.opacity(0.15)))
                    Spacer()
                    Image(systemName: "chevron.up")
                        .font(.system(size: 10, weight: .bold))
                }
                .foregroundColor(.white.opacity(0.9))
            }
            .buttonStyle(PlainButtonStyle())

            musicRow
            GlassProgressBar(value: os.nowPlaying.progress)
            timerRow
            aiRow
        }
        .padding(14)
        .frame(maxWidth: .infinity)
        .liquidGlass(cornerRadius: 32, fillOpacity: 0.58, interactive: false)
    }

    private var musicRow: some View {
        HStack(spacing: 10) {
            ZStack {
                RoundedRectangle(cornerRadius: 9, style: .continuous)
                    .fill(LinearGradient(colors: [Color(red: 0.35, green: 0.55, blue: 1.0),
                                                  Color(red: 0.65, green: 0.35, blue: 1.0)],
                                         startPoint: .topLeading,
                                         endPoint: .bottomTrailing))
                Image(systemName: "music.note")
                    .font(.system(size: 14, weight: .semibold))
                    .foregroundColor(.white)
            }
            .frame(width: 34, height: 34)

            VStack(alignment: .leading, spacing: 2) {
                Text(os.nowPlaying.track.title)
                    .font(.system(size: 12, weight: .semibold))
                    .foregroundColor(.white)
                    .lineLimit(1)
                Text(os.nowPlaying.track.artist)
                    .font(.system(size: 10, weight: .regular))
                    .foregroundColor(.white.opacity(0.6))
                    .lineLimit(1)
            }

            Spacer(minLength: 4)

            Button(action: { os.togglePlayback() }) {
                Image(systemName: os.nowPlaying.isPlaying ? "pause.fill" : "play.fill")
                    .font(.system(size: 13, weight: .bold))
                    .foregroundColor(.white)
                    .frame(width: 30, height: 30)
                    .liquidGlass(cornerRadius: 15, interactive: false)
            }
            .buttonStyle(IconButtonStyle())

            Button(action: { os.nextTrack() }) {
                Image(systemName: "forward.fill")
                    .font(.system(size: 12, weight: .bold))
                    .foregroundColor(.white)
                    .frame(width: 30, height: 30)
                    .liquidGlass(cornerRadius: 15, interactive: false)
            }
            .buttonStyle(IconButtonStyle())
        }
    }

    private var timerRow: some View {
        HStack(spacing: 8) {
            Image(systemName: "timer")
                .font(.system(size: 12, weight: .semibold))
                .foregroundColor(Color(red: 1.0, green: 0.65, blue: 0.35))
            Text(os.timerIsRunning ? os.timerText : "No timer")
                .font(.system(size: 12, weight: .semibold).monospacedDigit())
                .foregroundColor(.white)
            Spacer()
            Button(action: { os.startTimer(minutes: 5) }) {
                Text("5 min")
                    .font(.system(size: 10, weight: .semibold))
                    .foregroundColor(.white)
                    .padding(.horizontal, 10)
                    .padding(.vertical, 5)
                    .liquidGlass(cornerRadius: 12, interactive: false)
            }
            .buttonStyle(IconButtonStyle())

            if os.timerIsRunning {
                Button(action: { os.stopTimer() }) {
                    Text("Stop")
                        .font(.system(size: 10, weight: .semibold))
                        .foregroundColor(.white.opacity(0.8))
                        .padding(.horizontal, 10)
                        .padding(.vertical, 5)
                        .liquidGlass(cornerRadius: 12, interactive: false)
                }
                .buttonStyle(IconButtonStyle())
            }
        }
    }

    private var aiRow: some View {
        Button(action: { os.activateSiri() }) {
            HStack(spacing: 9) {
                AIOrbView(size: 22, isActive: os.isSiriActive)
                VStack(alignment: .leading, spacing: 1) {
                    Text("NewOS Intelligence")
                        .font(.system(size: 11, weight: .semibold))
                        .foregroundColor(.white)
                    Text(os.assistantStatus)
                        .font(.system(size: 9, weight: .regular))
                        .foregroundColor(.white.opacity(0.6))
                        .lineLimit(1)
                }
                Spacer()
                Text("Ask")
                    .font(.system(size: 10, weight: .semibold))
                    .foregroundColor(.white.opacity(0.85))
            }
        }
        .buttonStyle(PlainButtonStyle())
    }
}

// MARK: - Real app shortcuts

struct RealAppShortcut: Identifiable {
    let id = UUID()
    let name: String
    let scheme: String
    let symbolName: String
    let color: Color

    static let all: [RealAppShortcut] = [
        RealAppShortcut(name: "YouTube", scheme: "youtube://", symbolName: "play.rectangle.fill",
                        color: Color(red: 1.0, green: 0.22, blue: 0.22)),
        RealAppShortcut(name: "X", scheme: "x://", symbolName: "bubble.left.fill",
                        color: Color(red: 0.35, green: 0.35, blue: 0.38)),
        RealAppShortcut(name: "Spotify", scheme: "spotify://", symbolName: "music.note",
                        color: Color(red: 0.24, green: 0.85, blue: 0.42)),
        RealAppShortcut(name: "Discord", scheme: "discord://", symbolName: "gamecontroller.fill",
                        color: Color(red: 0.42, green: 0.48, blue: 1.0))
    ]
}

// MARK: - Progress bar

/// A thin glass progress bar. Used by the island and Control Center.
struct GlassProgressBar: View {
    var value: Double
    var height: CGFloat = 4
    var tint: Color = .white

    var body: some View {
        GeometryReader { geo in
            ZStack(alignment: .leading) {
                Capsule()
                    .fill(Color.white.opacity(0.18))
                Capsule()
                    .fill(tint.opacity(0.95))
                    .frame(width: max(2, CGFloat(max(0, min(1, value))) * geo.size.width))
            }
        }
        .frame(height: height)
    }
}
