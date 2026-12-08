import SwiftUI

/// The NewOS Control Center. Swipe down from the top-right corner to open it.
/// The brightness slider dims the whole screen through the root overlay.
struct ControlCenterView: View {
    @EnvironmentObject private var os: NewOSState
    @Environment(\.glassDarkMode) private var darkMode

    private let toggleColumns = [
        GridItem(.flexible(), spacing: 8),
        GridItem(.flexible(), spacing: 8)
    ]

    var body: some View {
        GeometryReader { geo in
            ZStack(alignment: .top) {
                Color.black.opacity(0.30)
                    .ignoresSafeArea()
                    .contentShape(Rectangle())
                    .onTapGesture { os.setControlCenter(false) }

                VStack(spacing: 12) {
                    grabber

                    HStack(alignment: .top, spacing: 12) {
                        connectivityCard
                        slidersCard
                    }

                    nowPlayingCard

                    HStack(spacing: 10) {
                        GlassTextButton(title: "Lock", symbolName: "lock.fill") {
                            os.lock()
                        }
                        GlassTextButton(title: "Siri", symbolName: "sparkles") {
                            os.activateSiri()
                        }
                        GlassTextButton(title: "Home", symbolName: "house.fill") {
                            os.goHome()
                        }
                        Spacer()
                    }

                    Spacer(minLength: 0)
                }
                .padding(.horizontal, 16)
                .padding(.top, max(48, geo.safeAreaInsets.top + 10))
                .padding(.bottom, max(20, geo.safeAreaInsets.bottom))
            }
        }
    }

    // MARK: Header

    private var grabber: some View {
        VStack(spacing: 6) {
            Capsule()
                .fill(Color.white.opacity(0.55))
                .frame(width: 44, height: 5)

            Text("Control Center")
                .font(.system(size: 11, weight: .semibold))
                .foregroundColor(.white.opacity(0.75))
        }
        .frame(maxWidth: .infinity)
        .padding(.vertical, 6)
        .contentShape(Rectangle())
        .gesture(
            DragGesture()
                .onEnded { value in
                    if value.translation.height > 44 {
                        os.setControlCenter(false)
                    }
                }
        )
    }

    // MARK: Connectivity

    private var connectivityCard: some View {
        VStack(spacing: 10) {
            LazyVGrid(columns: toggleColumns, spacing: 10) {
                GlassCircleButton(symbolName: "wifi",
                                  size: 44,
                                  isOn: os.wifiEnabled,
                                  activeColor: Color(red: 0.28, green: 0.60, blue: 1.0),
                                  caption: "Wi-Fi",
                                  action: { os.toggleWiFi() })

                GlassCircleButton(symbolName: "dot.radiowaves.left.and.right",
                                  size: 44,
                                  isOn: os.bluetoothEnabled,
                                  activeColor: Color(red: 0.28, green: 0.60, blue: 1.0),
                                  caption: "Bluetooth",
                                  action: { os.toggleBluetooth() })

                GlassCircleButton(symbolName: "airplane",
                                  size: 44,
                                  isOn: os.airplaneMode,
                                  activeColor: Color(red: 1.0, green: 0.58, blue: 0.22),
                                  caption: "Airplane",
                                  action: { os.toggleAirplaneMode() })

                GlassCircleButton(symbolName: "moon.fill",
                                  size: 44,
                                  isOn: os.isDarkMode,
                                  activeColor: Color(red: 0.55, green: 0.42, blue: 1.0),
                                  caption: "Dark Mode",
                                  action: { os.toggleDarkMode() })
            }

            GlassPillToggle(symbolName: "airplayvideo",
                            title: "Mirroring",
                            subtitle: os.screenMirroring ? "NewOS Display" : "Off",
                            isOn: os.screenMirroring,
                            activeColor: Color(red: 0.42, green: 0.48, blue: 1.0),
                            action: { os.toggleScreenMirroring() })
        }
        .padding(12)
        .frame(maxWidth: .infinity)
        .liquidGlass(cornerRadius: 28, fillOpacity: 0.10)
    }

    // MARK: Brightness and volume

    private var slidersCard: some View {
        HStack(spacing: 12) {
            VerticalGlassSlider(symbolName: "sun.max.fill",
                                value: $os.brightness,
                                height: 168,
                                width: 62,
                                tint: Color(red: 1.0, green: 0.97, blue: 0.90))

            VerticalGlassSlider(symbolName: "speaker.wave.2.fill",
                                value: $os.volume,
                                height: 168,
                                width: 62,
                                tint: Color(red: 0.92, green: 0.95, blue: 1.0))
        }
        .padding(12)
        .liquidGlass(cornerRadius: 28, fillOpacity: 0.10)
    }

    // MARK: Now playing

    private var nowPlayingCard: some View {
        VStack(spacing: 10) {
            HStack(spacing: 12) {
                ZStack {
                    RoundedRectangle(cornerRadius: 12, style: .continuous)
                        .fill(
                            LinearGradient(colors: [Color(red: 0.35, green: 0.55, blue: 1.0),
                                                    Color(red: 0.66, green: 0.32, blue: 0.98)],
                                           startPoint: .topLeading,
                                           endPoint: .bottomTrailing)
                        )
                    Image(systemName: "music.note")
                        .font(.system(size: 17, weight: .semibold))
                        .foregroundColor(.white)
                }
                .frame(width: 46, height: 46)

                VStack(alignment: .leading, spacing: 3) {
                    Text(os.nowPlaying.track.title)
                        .font(.system(size: 13, weight: .semibold))
                        .foregroundColor(NewOSTheme.primary(darkMode))
                        .lineLimit(1)
                    Text(os.nowPlaying.track.artist)
                        .font(.system(size: 11, weight: .regular))
                        .foregroundColor(NewOSTheme.secondary(darkMode))
                        .lineLimit(1)
                }

                Spacer(minLength: 4)

                Button(action: { os.previousTrack() }) {
                    Image(systemName: "backward.fill")
                        .font(.system(size: 12, weight: .bold))
                        .foregroundColor(NewOSTheme.primary(darkMode))
                        .frame(width: 30, height: 30)
                }
                .buttonStyle(IconButtonStyle())

                Button(action: { os.togglePlayback() }) {
                    Image(systemName: os.nowPlaying.isPlaying ? "pause.fill" : "play.fill")
                        .font(.system(size: 14, weight: .bold))
                        .foregroundColor(NewOSTheme.primary(darkMode))
                        .frame(width: 34, height: 34)
                        .liquidGlass(cornerRadius: 17, interactive: false)
                }
                .buttonStyle(IconButtonStyle())

                Button(action: { os.nextTrack() }) {
                    Image(systemName: "forward.fill")
                        .font(.system(size: 12, weight: .bold))
                        .foregroundColor(NewOSTheme.primary(darkMode))
                        .frame(width: 30, height: 30)
                }
                .buttonStyle(IconButtonStyle())
            }

            HStack(spacing: 8) {
                Text(NewOSState.timeText(seconds: os.nowPlaying.progress * os.nowPlaying.track.duration))
                    .font(.system(size: 9, weight: .medium).monospacedDigit())
                    .foregroundColor(NewOSTheme.secondary(darkMode))
                GlassProgressBar(value: os.nowPlaying.progress)
                Text(NewOSState.timeText(seconds: os.nowPlaying.track.duration))
                    .font(.system(size: 9, weight: .medium).monospacedDigit())
                    .foregroundColor(NewOSTheme.secondary(darkMode))
            }
        }
        .padding(14)
        .liquidGlass(cornerRadius: 26, fillOpacity: 0.12)
    }
}
