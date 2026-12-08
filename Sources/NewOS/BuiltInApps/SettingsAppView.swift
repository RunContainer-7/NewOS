import SwiftUI

/// Settings: wallpapers, glass intensity, glass mode, clock weight and
/// the "About NewOS" information.
struct SettingsAppView: View {
    @EnvironmentObject private var os: NewOSState
    @Environment(\.glassDarkMode) private var darkMode

    private let clockWeights = ["Ultra Light", "Light", "Regular", "Semibold", "Heavy"]

    var body: some View {
        AppScaffold(title: "Settings", subtitle: "iOS 27.0 — Running on Legacy Hardware") {
            ScrollView(.vertical, showsIndicators: false) {
                VStack(spacing: 14) {
                    wallpaperSection
                    glassSection
                    clockSection
                    systemSection
                    aboutSection
                    footer
                }
                .padding(.horizontal, 18)
                .padding(.vertical, 6)
            }
        }
    }

    // MARK: Wallpaper

    private var wallpaperSection: some View {
        VStack(alignment: .leading, spacing: 10) {
            SectionLabel(text: "Wallpaper")

            HStack(spacing: 10) {
                ForEach(WallpaperStyle.all) { style in
                    Button(action: { os.setWallpaper(style.id) }) {
                        VStack(spacing: 6) {
                            WallpaperThumbnail(style: style)
                                .frame(height: 132)
                                .overlay(
                                    RoundedRectangle(cornerRadius: 16, style: .continuous)
                                        .strokeBorder(Color.white.opacity(os.wallpaperIndex == style.id ? 0.95 : 0.22),
                                                      lineWidth: os.wallpaperIndex == style.id ? 2.2 : 1)
                                )
                                .overlay(
                                    VStack {
                                        HStack {
                                            Spacer()
                                            if os.wallpaperIndex == style.id {
                                                Image(systemName: "checkmark.circle.fill")
                                                    .font(.system(size: 15))
                                                    .foregroundColor(.white)
                                                    .padding(6)
                                            }
                                        }
                                        Spacer()
                                    }
                                )

                            Text(style.name)
                                .font(.system(size: 10, weight: .medium))
                                .foregroundColor(NewOSTheme.secondary(darkMode))
                                .lineLimit(1)
                        }
                    }
                    .buttonStyle(IconButtonStyle())
                }
            }
            .padding(14)
            .liquidGlass(cornerRadius: 26, fillOpacity: 0.10, interactive: false)
        }
    }

    // MARK: Glass

    private var glassSection: some View {
        VStack(alignment: .leading, spacing: 10) {
            SectionLabel(text: "Liquid Glass")

            VStack(spacing: 16) {
                GlassSlider(title: "Glass intensity",
                            symbolName: "sparkles",
                            value: $os.glassIntensity,
                            range: 0.5...1.5,
                            readout: String(format: "%.2fx", os.glassIntensity))

                GlassDivider()

                HStack {
                    VStack(alignment: .leading, spacing: 2) {
                        Text("Dark glass")
                            .font(.system(size: 13, weight: .semibold))
                            .foregroundColor(NewOSTheme.primary(darkMode))
                        Text(os.isDarkMode ? "Ultra thin dark material" : "Ultra thin light material")
                            .font(.system(size: 10, weight: .regular))
                            .foregroundColor(NewOSTheme.secondary(darkMode))
                    }
                    Spacer()
                    Toggle("", isOn: $os.isDarkMode)
                        .labelsHidden()
                        .toggleStyle(SwitchToggleStyle())
                        .tint(Color(red: 0.62, green: 0.52, blue: 1.0))
                }

                GlassDivider()

                HStack {
                    VStack(alignment: .leading, spacing: 2) {
                        Text("Haptic feedback")
                            .font(.system(size: 13, weight: .semibold))
                            .foregroundColor(NewOSTheme.primary(darkMode))
                        Text("Feel the glass respond")
                            .font(.system(size: 10, weight: .regular))
                            .foregroundColor(NewOSTheme.secondary(darkMode))
                    }
                    Spacer()
                    Toggle("", isOn: $os.hapticsEnabled)
                        .labelsHidden()
                        .toggleStyle(SwitchToggleStyle())
                        .tint(Color(red: 0.42, green: 0.72, blue: 1.0))
                }

                GlassDivider()

                HStack(spacing: 10) {
                    GlassTextButton(title: "Reset glass", symbolName: "arrow.counterclockwise") {
                        os.setGlassIntensity(1.0)
                    }
                    GlassTextButton(title: "Next wallpaper", symbolName: "photo.on.rectangle") {
                        os.nextWallpaper()
                    }
                    Spacer()
                }
            }
            .padding(16)
            .liquidGlass(cornerRadius: 26, fillOpacity: 0.10, interactive: false)
        }
    }

    // MARK: Clock

    private var clockSection: some View {
        VStack(alignment: .leading, spacing: 10) {
            SectionLabel(text: "Lock Screen Clock")

            VStack(spacing: 10) {
                Text("22:41")
                    .font(.system(size: 46, weight: os.clockWeight, design: .rounded))
                    .foregroundColor(NewOSTheme.primary(darkMode))
                    .frame(maxWidth: .infinity, alignment: .leading)

                ScrollView(.horizontal, showsIndicators: false) {
                    HStack(spacing: 8) {
                        ForEach(0..<clockWeights.count, id: \.self) { index in
                            Button(action: {
                                os.clockWeightIndex = index
                                Haptics.selection(enabled: os.hapticsEnabled)
                            }) {
                                Text(clockWeights[index])
                                    .font(.system(size: 11, weight: .semibold))
                                    .foregroundColor(os.clockWeightIndex == index ? .white : NewOSTheme.secondary(darkMode))
                                    .padding(.horizontal, 12)
                                    .padding(.vertical, 8)
                                    .liquidGlass(cornerRadius: 14,
                                                 tint: Color(red: 0.55, green: 0.65, blue: 1.0),
                                                 tintOpacity: os.clockWeightIndex == index ? 0.55 : 0,
                                                 interactive: false)
                            }
                            .buttonStyle(IconButtonStyle())
                        }
                    }
                    .padding(.vertical, 2)
                }
            }
            .padding(16)
            .liquidGlass(cornerRadius: 26, fillOpacity: 0.10, interactive: false)
        }
    }

    // MARK: System

    private var systemSection: some View {
        VStack(alignment: .leading, spacing: 10) {
            SectionLabel(text: "System")

            VStack(spacing: 12) {
                GlassPillToggle(symbolName: "wifi",
                                title: "Wi-Fi",
                                subtitle: os.wifiEnabled ? "NewOS Network" : "Off",
                                isOn: os.wifiEnabled,
                                activeColor: Color(red: 0.28, green: 0.60, blue: 1.0),
                                action: { os.toggleWiFi() })

                GlassPillToggle(symbolName: "dot.radiowaves.left.and.right",
                                title: "Bluetooth",
                                subtitle: os.bluetoothEnabled ? "Glass Buds" : "Off",
                                isOn: os.bluetoothEnabled,
                                activeColor: Color(red: 0.28, green: 0.60, blue: 1.0),
                                action: { os.toggleBluetooth() })

                HStack(spacing: 10) {
                    GlassTextButton(title: "Lock NewOS", symbolName: "lock.fill") {
                        os.lock()
                    }
                    GlassTextButton(title: "Open Siri", symbolName: "sparkles") {
                        os.activateSiri()
                    }
                    Spacer()
                }
            }
            .padding(14)
            .liquidGlass(cornerRadius: 26, fillOpacity: 0.10, interactive: false)
        }
    }

    // MARK: About

    private var aboutSection: some View {
        VStack(alignment: .leading, spacing: 10) {
            SectionLabel(text: "About")

            VStack(alignment: .leading, spacing: 12) {
                HStack(spacing: 12) {
                    ZStack {
                        RoundedRectangle(cornerRadius: 14, style: .continuous)
                            .fill(NewOSTheme.accentGradient)
                        Image(systemName: "applelogo")
                            .font(.system(size: 22, weight: .semibold))
                            .foregroundColor(.white)
                    }
                    .frame(width: 50, height: 50)

                    VStack(alignment: .leading, spacing: 3) {
                        Text("NewOS \(SystemInfo.version)")
                            .font(.system(size: 15, weight: .bold))
                            .foregroundColor(NewOSTheme.primary(darkMode))
                        Text(SystemInfo.aboutLine)
                            .font(.system(size: 10, weight: .medium))
                            .foregroundColor(NewOSTheme.secondary(darkMode))
                    }
                    Spacer()
                }

                GlassDivider()

                infoRow("Version", "\(SystemInfo.version) (\(SystemInfo.build))")
                infoRow("Codename", SystemInfo.codename)
                infoRow("Chip", SystemInfo.chip)
                infoRow("Memory", SystemInfo.memory)
                infoRow("Host device", SystemInfo.deviceModel)
                infoRow("Real iOS", SystemInfo.realSystemVersion)
                infoRow("Display", SystemInfo.screenSize)
                infoRow("Uptime", SystemInfo.uptime)
                infoRow("Glass engine", "UIVisualEffectView + 4 layers")
            }
            .padding(16)
            .liquidGlass(cornerRadius: 26, fillOpacity: 0.10, interactive: false)
        }
    }

    private func infoRow(_ label: String, _ value: String) -> some View {
        HStack(alignment: .top, spacing: 12) {
            Text(label)
                .font(.system(size: 11, weight: .medium))
                .foregroundColor(NewOSTheme.secondary(darkMode))
                .frame(width: 96, alignment: .leading)
            Text(value)
                .font(.system(size: 11, weight: .semibold))
                .foregroundColor(NewOSTheme.primary(darkMode))
                .fixedSize(horizontal: false, vertical: true)
            Spacer(minLength: 0)
        }
    }

    private var footer: some View {
        Text("NewOS is a simulation. It uses only public iOS 15 APIs so it runs smoothly on older iPhones.")
            .font(.system(size: 10, weight: .regular))
            .foregroundColor(NewOSTheme.secondary(darkMode))
            .multilineTextAlignment(.center)
            .padding(.horizontal, 20)
            .padding(.top, 4)
            .padding(.bottom, 8)
    }
}

// MARK: - Wallpaper thumbnail

/// A cheap, static preview of a wallpaper. It avoids the full animated
/// view so the Settings list stays light on old devices.
struct WallpaperThumbnail: View {
    let style: WallpaperStyle

    var body: some View {
        GeometryReader { geo in
            ZStack {
                LinearGradient(colors: style.colors, startPoint: .top, endPoint: .bottom)

                Circle()
                    .fill(
                        RadialGradient(colors: [style.glowColors[0].opacity(0.85), style.glowColors[0].opacity(0)],
                                       center: .center,
                                       startRadius: 0,
                                       endRadius: geo.size.width * 0.7)
                    )
                    .frame(width: geo.size.width * 1.1, height: geo.size.width * 1.1)
                    .offset(x: -geo.size.width * 0.25, y: -geo.size.height * 0.28)

                Circle()
                    .fill(
                        RadialGradient(colors: [style.glowColors[2].opacity(0.8), style.glowColors[2].opacity(0)],
                                       center: .center,
                                       startRadius: 0,
                                       endRadius: geo.size.width * 0.65)
                    )
                    .frame(width: geo.size.width * 1.0, height: geo.size.width * 1.0)
                    .offset(x: geo.size.width * 0.3, y: geo.size.height * 0.3)

                RoundedRectangle(cornerRadius: 10, style: .continuous)
                    .fill(Color.white.opacity(0.22))
                    .frame(width: geo.size.width * 0.55, height: 5)
                    .offset(y: -geo.size.height * 0.28)
            }
            .clipShape(RoundedRectangle(cornerRadius: 16, style: .continuous))
        }
    }
}
