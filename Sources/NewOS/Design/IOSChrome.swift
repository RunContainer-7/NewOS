import SwiftUI

// MARK: - Status bar

/// The status bar that iOS draws: the time on the left, radio and battery on the right.
struct IOSStatusBar: View {
    @EnvironmentObject private var os: NewOSState
    @EnvironmentObject private var clock: ClockState
    @ObservedObject private var network = NetworkInfo.shared
    var tint: Color = .white
    /// The Lock Screen has no time in the status bar; the big clock owns it.
    var showTime: Bool = true

    private var timeText: String {
        TimeFormat.clock(clock.now)
    }

    /// The simulator reports 0% battery, which draws an empty icon. Keep the
    /// icon readable there. A real phone always uses its own reading.
    private var batteryIconLevel: Double {
        #if targetEnvironment(simulator)
        if !os.hasBatteryReading || os.batteryLevel < 0.06 { return 0.72 }
        #endif
        return os.hasBatteryReading ? os.batteryLevel : 0
    }

    var body: some View {
        HStack(spacing: 0) {
            if showTime {
                Text(timeText)
                    .font(.system(size: 16, weight: .semibold))
                    .kerning(0.1)
            }

            Spacer(minLength: 0)

            HStack(spacing: 6) {
                CellularBars(color: tint)
                    .opacity(CellularInfo.hasService ? 1 : 0)
                if !CellularInfo.technology.isEmpty {
                    Text(CellularInfo.technology)
                        .font(.system(size: 12, weight: .semibold))
                }
                // iOS does not report the Wi-Fi power state. Show the glyph
                // when the path uses Wi-Fi, or when it is online and not on
                // cellular. That matches a phone on Wi-Fi or Ethernet.
                if network.isWiFi || (network.isOnline && !network.isCellular) {
                    Image(systemName: "wifi")
                        .font(.system(size: 15, weight: .semibold))
                }
                BatteryGlyph(level: batteryIconLevel,
                             charging: DeviceInfo.isCharging,
                             tint: tint)
            }
        }
        .foregroundColor(tint)
        .shadow(color: .black.opacity(0.25), radius: 3, y: 1)
        .padding(.horizontal, 34)
        .frame(height: 28)
        .padding(.top, 6)
        .allowsHitTesting(false)
    }
}

private struct CellularBars: View {
    let color: Color

    var body: some View {
        HStack(alignment: .bottom, spacing: 2) {
            ForEach(0..<4, id: \.self) { index in
                Capsule()
                    .fill(color.opacity(index == 3 ? 0.45 : 1))
                    .frame(width: 3, height: CGFloat(4 + index * 2))
            }
        }
        .frame(height: 11)
    }
}

private struct BatteryGlyph: View {
    let level: Double
    let charging: Bool
    let tint: Color

    var body: some View {
        HStack(spacing: 1.5) {
            ZStack(alignment: .leading) {
                RoundedRectangle(cornerRadius: 4, style: .continuous)
                    .strokeBorder(tint.opacity(0.38), lineWidth: 1)
                    .frame(width: 25, height: 13)

                RoundedRectangle(cornerRadius: 2.2, style: .continuous)
                    .fill(charging ? Color.green : tint.opacity(0.95))
                    .frame(width: max(3, CGFloat(min(1, max(0, level))) * 21), height: 9)
                    .padding(.leading, 2)
            }
            Capsule()
                .fill(tint.opacity(0.38))
                .frame(width: 1.5, height: 4)
        }
        .frame(height: 14)
    }
}

// MARK: - Home indicator

struct IOSHomeIndicator: View {
    var tint: Color = .white

    var body: some View {
        Capsule()
            .fill(tint.opacity(0.92))
            .frame(width: 134, height: 5)
            .padding(.bottom, 8)
            .allowsHitTesting(false)
    }
}

// MARK: - Search pill

/// The small glass "Search" pill that sits above the dock on the Home
/// Screen. It is dark glass with white ink, like the clear icon mode.
struct IOSSearchPill: View {
    var action: () -> Void

    var body: some View {
        Button(action: action) {
            HStack(spacing: 5) {
                Image(systemName: "magnifyingglass")
                    .font(.system(size: 13, weight: .semibold))
                Text("Search")
                    .font(.system(size: 15, weight: .medium))
            }
            .foregroundColor(.white.opacity(0.95))
            .padding(.horizontal, 12)
            .frame(height: 34)
            .background(
                Capsule()
                    .fill(.ultraThinMaterial)
                    .environment(\.colorScheme, .dark)
            )
            .overlay(
                Capsule()
                    .fill(Color.white.opacity(0.04))
                    .allowsHitTesting(false)
            )
            .overlay(
                Capsule()
                    .strokeBorder(Color.white.opacity(0.16), lineWidth: 0.7)
                    .allowsHitTesting(false)
            )
            .shadow(color: .black.opacity(0.22), radius: 8, y: 3)
        }
        .buttonStyle(.plain)
    }
}

// MARK: - Dynamic Island

/// The black island at the top of the screen, with live music and the timer.
struct IOSDynamicIsland: View {
    @EnvironmentObject private var os: NewOSState
    @EnvironmentObject private var music: MusicStore

    private var isActive: Bool {
        music.hasItem || os.timerIsRunning
    }

    var body: some View {
        Group {
            if os.isIslandExpanded {
                expanded
            } else {
                compact
            }
        }
        .contentShape(Rectangle())
        .onTapGesture {
            withAnimation(NewOSTheme.springy) {
                os.isIslandExpanded.toggle()
            }
        }
        .onLongPressGesture(minimumDuration: 0.5) {
            os.activateSiri()
        }
        .animation(NewOSTheme.springy, value: os.isIslandExpanded)
        .animation(NewOSTheme.panel, value: music.hasItem)
        .animation(NewOSTheme.panel, value: os.timerIsRunning)
    }

    private var compact: some View {
        HStack(spacing: 0) {
            if music.hasItem, let artwork = music.artwork {
                Image(uiImage: artwork)
                    .resizable()
                    .scaledToFill()
                    .frame(width: 22, height: 22)
                    .clipShape(RoundedRectangle(cornerRadius: 6, style: .continuous))
                    .padding(.leading, 6)
            } else if os.timerIsRunning {
                Image(systemName: "timer")
                    .font(.system(size: 12, weight: .semibold))
                    .foregroundColor(.orange)
                    .padding(.leading, 12)
                Text(os.timerText)
                    .font(.system(size: 12, weight: .semibold, design: .rounded))
                    .foregroundColor(.orange)
                    .padding(.leading, 5)
            }

            Spacer(minLength: 0)

            if music.hasItem || os.timerIsRunning {
                Circle()
                    .fill(Color(white: 0.35))
                    .frame(width: 4, height: 4)
                    .blendMode(.destinationOver)
                    .padding(.trailing, 10)
                    .opacity(0)
            }

            Circle()
                .fill(Color(red: 0.09, green: 0.09, blue: 0.10))
                .frame(width: 18, height: 18)
                .overlay(
                    Circle()
                        .fill(Color(red: 0.16, green: 0.20, blue: 0.28))
                        .frame(width: 7, height: 7)
                        .offset(x: 1, y: -1)
                )
                .overlay(Circle().strokeBorder(Color.white.opacity(0.05), lineWidth: 0.5))
                .padding(.trailing, 10)
                .opacity(isActive ? 0 : 1)
        }
        .frame(width: isActive ? 210 : 126, height: 37)
        .background(Color.black)
        .clipShape(Capsule())
        .overlay(Capsule().strokeBorder(Color.white.opacity(0.04), lineWidth: 0.5))
        .shadow(color: .black.opacity(0.35), radius: 10, y: 4)
    }

    private var expanded: some View {
        VStack(spacing: 12) {
            if music.hasItem {
                HStack(spacing: 12) {
                    Group {
                        if let artwork = music.artwork {
                            Image(uiImage: artwork)
                                .resizable()
                                .scaledToFill()
                        } else {
                            RoundedRectangle(cornerRadius: 10, style: .continuous)
                                .fill(LinearGradient(colors: [Color(white: 0.32), Color(white: 0.18)],
                                                     startPoint: .top, endPoint: .bottom))
                                .overlay(Image(systemName: "music.note").foregroundColor(.white.opacity(0.7)))
                        }
                    }
                    .frame(width: 48, height: 48)
                    .clipShape(RoundedRectangle(cornerRadius: 10, style: .continuous))

                    VStack(alignment: .leading, spacing: 2) {
                        Text(music.title)
                            .font(.system(size: 14, weight: .semibold))
                            .foregroundColor(.white)
                            .lineLimit(1)
                        Text(music.artist)
                            .font(.system(size: 12))
                            .foregroundColor(Color.white.opacity(0.6))
                            .lineLimit(1)
                    }

                    Spacer(minLength: 0)

                    HStack(spacing: 18) {
                        Button(action: music.previous) {
                            Image(systemName: "backward.fill")
                                .font(.system(size: 17))
                                .foregroundColor(.white)
                        }
                        Button(action: music.playPause) {
                            Image(systemName: music.isPlaying ? "pause.fill" : "play.fill")
                                .font(.system(size: 19))
                                .foregroundColor(.white)
                        }
                        Button(action: music.next) {
                            Image(systemName: "forward.fill")
                                .font(.system(size: 17))
                                .foregroundColor(.white)
                        }
                    }
                }

                ProgressView(value: music.progress)
                    .progressViewStyle(LinearProgressViewStyle(tint: Color.white.opacity(0.55)))
                    .scaleEffect(x: 1, y: 0.6, anchor: .center)
            } else if os.timerIsRunning {
                HStack(spacing: 14) {
                    Image(systemName: "timer")
                        .font(.system(size: 24, weight: .medium))
                        .foregroundColor(.orange)
                    Text(os.timerText)
                        .font(.system(size: 30, weight: .semibold, design: .rounded))
                        .foregroundColor(.orange)
                    Spacer()
                    Button("Stop") { os.stopTimer() }
                        .font(.system(size: 13, weight: .semibold))
                        .foregroundColor(.orange)
                        .padding(.horizontal, 12)
                        .padding(.vertical, 6)
                        .background(Capsule().fill(Color.orange.opacity(0.18)))
                }
            } else {
                Text("No Live Activity")
                    .font(.system(size: 13, weight: .medium))
                    .foregroundColor(Color.white.opacity(0.45))
            }
        }
        .padding(.horizontal, 16)
        .padding(.vertical, 14)
        .frame(width: 372)
        .background(Color.black)
        .clipShape(RoundedRectangle(cornerRadius: 34, style: .continuous))
        .overlay(
            RoundedRectangle(cornerRadius: 34, style: .continuous)
                .strokeBorder(Color.white.opacity(0.06), lineWidth: 0.5)
        )
        .shadow(color: .black.opacity(0.45), radius: 22, y: 10)
    }
}
