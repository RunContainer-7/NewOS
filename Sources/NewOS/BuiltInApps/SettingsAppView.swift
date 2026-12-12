import SwiftUI
import UIKit
import Photos
import AVFoundation
import Contacts
import EventKit
import MediaPlayer
import CoreLocation
import HealthKit

/// Settings, built like the iOS 27 app: a centred title, inset cards with a
/// 26 pt radius, 52 pt rows, real device and permission data, and the new
/// Appearance page with the Liquid Glass slider.
struct SettingsAppView: View {
    @EnvironmentObject private var os: NewOSState
    @ObservedObject private var network = NetworkInfo.shared

    @State private var page: SettingsPage = SettingsPage.smokeInitialPage
    @State private var search = ""
    @State private var showSearchMode = false
    @State private var showResetAlert = false
    @FocusState private var searchFocused: Bool
    @AppStorage("newos.appearance.automatic") private var automatic = false

    private let sideMargin: CGFloat = 20
    private let cardRadius: CGFloat = 26
    private let rowHeight: CGFloat = 52

    private var groupedColor: Color { Color(uiColor: .systemGroupedBackground) }
    private var cardColor: Color { Color(uiColor: .secondarySystemGroupedBackground) }
    private var separatorColor: Color { Color(uiColor: .separator) }

    var body: some View {
        ZStack {
            groupedColor.ignoresSafeArea()

            VStack(spacing: 0) {
                navigationBar

                ScrollView(.vertical, showsIndicators: false) {
                    VStack(alignment: .leading, spacing: 0) {
                        if page == .root {
                            rootContent
                        } else {
                            pageContent
                        }
                    }
                    .padding(.bottom, page == .root ? 92 : 48)
                }
                .id(page)
            }
        }
        .overlay(alignment: .bottom) {
            if page == .root {
                searchDock
            }
        }
        .overlay {
            if showSearchMode {
                searchModeView
            }
        }
        .alert(isPresented: $showResetAlert) {
            Alert(
                title: Text("Reset Glass?"),
                message: Text("This returns the Liquid Glass look and haptics to their defaults."),
                primaryButton: .destructive(Text("Reset")) {
                    os.setGlassIntensity(1.0)
                    os.setGlassTint(0.50)
                    os.hapticsEnabled = true
                },
                secondaryButton: .cancel()
            )
        }
    }

    // MARK: - Navigation

    private var navigationBar: some View {
        ZStack {
            Text(page.title)
                .font(.system(size: 17, weight: .semibold))
                .foregroundColor(.primary)

            HStack {
                if page != .root {
                    Button {
                        withAnimation(NewOSTheme.panel) { page = .root }
                    } label: {
                        Image(systemName: "chevron.left")
                            .font(.system(size: 15, weight: .semibold))
                            .foregroundColor(.primary)
                            .frame(width: 32, height: 32)
                            .background(Circle().fill(Color.primary.opacity(0.08)))
                    }
                    .buttonStyle(.plain)
                }
                Spacer(minLength: 0)
            }
            .padding(.horizontal, 16)
        }
        .frame(height: 44)
        .padding(.top, 52)
        .background(groupedColor)
    }

    // MARK: - Root

    @ViewBuilder
    private var rootContent: some View {
        if search.isEmpty {
            profileCard
            connectivityCard
            systemCard
            notificationsCard
            appsCard
            newOSCard
            footer
        } else {
            searchResults
        }
    }

    private var searchField: some View {
        HStack(spacing: 7) {
            Image(systemName: "magnifyingglass")
                .font(.system(size: 15, weight: .semibold))
                .foregroundColor(.secondary)
            TextField("Search", text: $search)
                .font(.system(size: 17))
                .focused($searchFocused)
                .textInputAutocapitalization(.never)
                .disableAutocorrection(true)
            if !search.isEmpty {
                Button {
                    search = ""
                } label: {
                    Image(systemName: "xmark.circle.fill")
                        .foregroundColor(Color(uiColor: .tertiaryLabel))
                }
                .buttonStyle(.plain)
            }
        }
        .padding(.horizontal, 11)
        .frame(height: 38)
        .background(
            RoundedRectangle(cornerRadius: 11, style: .continuous)
                .fill(Color(uiColor: .tertiarySystemFill))
        )
    }

    /// The floating search bar sits at the bottom of the root page, as in iOS 27.
    /// It opens a full search screen, so the keyboard can never cover the field.
    private var searchDock: some View {
        Button {
            withAnimation(NewOSTheme.panel) { showSearchMode = true }
        } label: {
            HStack(spacing: 7) {
                Image(systemName: "magnifyingglass")
                    .font(.system(size: 15, weight: .semibold))
                Text("Search")
                    .font(.system(size: 17))
                Spacer(minLength: 0)
            }
            .foregroundColor(.secondary)
            .padding(.horizontal, 11)
            .frame(height: 38)
            .background(
                RoundedRectangle(cornerRadius: 11, style: .continuous)
                    .fill(Color(uiColor: .tertiarySystemFill))
            )
            .padding(4)
            .background(
                RoundedRectangle(cornerRadius: 22, style: .continuous)
                    .fill(.ultraThinMaterial)
            )
            .overlay(
                RoundedRectangle(cornerRadius: 22, style: .continuous)
                    .strokeBorder(Color.primary.opacity(0.06), lineWidth: 0.5)
            )
            .shadow(color: .black.opacity(0.16), radius: 12, y: 4)
        }
        .buttonStyle(.plain)
        .padding(.horizontal, sideMargin)
        .padding(.bottom, 16)
    }

    private var searchModeView: some View {
        ZStack {
            groupedColor.ignoresSafeArea()

            VStack(spacing: 0) {
                HStack(spacing: 10) {
                    searchField
                    Button("Cancel") { closeSearch() }
                        .font(.system(size: 17))
                        .foregroundColor(Color(uiColor: .systemBlue))
                }
                .padding(.horizontal, sideMargin)
                .padding(.top, 60)
                .padding(.bottom, 10)

                ScrollView(.vertical, showsIndicators: false) {
                    if search.trimmingCharacters(in: .whitespaces).isEmpty {
                        Text("Search for a setting.")
                            .font(.system(size: 15))
                            .foregroundColor(.secondary)
                            .frame(maxWidth: .infinity, alignment: .leading)
                            .padding(.horizontal, sideMargin + 4)
                            .padding(.top, 24)
                    } else {
                        searchResults
                    }
                    Color.clear.frame(height: 40)
                }
                .id("settings-search")
            }
        }
        .transition(.opacity)
        .zIndex(8)
        .onAppear {
            DispatchQueue.main.asyncAfter(deadline: .now() + 0.2) {
                searchFocused = true
            }
        }
    }

    private func closeSearch() {
        searchFocused = false
        withAnimation(NewOSTheme.panel) {
            showSearchMode = false
            search = ""
        }
    }

    // MARK: - Profile

    private var profileCard: some View {
        Button {
            openSystemSettings()
        } label: {
            HStack(spacing: 14) {
                ZStack {
                    Circle()
                        .fill(
                            LinearGradient(
                                colors: [Color(red: 0.36, green: 0.52, blue: 0.98),
                                         Color(red: 0.60, green: 0.38, blue: 0.94)],
                                startPoint: .topLeading,
                                endPoint: .bottomTrailing
                            )
                        )
                    Text(initials)
                        .font(.system(size: 23, weight: .semibold))
                        .foregroundColor(.white)
                }
                .frame(width: 58, height: 58)

                VStack(alignment: .leading, spacing: 2) {
                    Text(DeviceInfo.deviceName)
                        .font(.system(size: 20, weight: .semibold))
                        .foregroundColor(.primary)
                        .lineLimit(1)
                    Text("Apple Account, iCloud, Media & Purchases")
                        .font(.system(size: 13))
                        .foregroundColor(.secondary)
                        .lineLimit(1)
                }

                Spacer(minLength: 0)

                Image(systemName: "chevron.right")
                    .font(.system(size: 13, weight: .semibold))
                    .foregroundColor(Color(uiColor: .tertiaryLabel))
            }
            .padding(14)
            .background(cardColor)
            .clipShape(RoundedRectangle(cornerRadius: cardRadius, style: .continuous))
            .padding(.horizontal, sideMargin)
            .padding(.top, 18)
        }
        .buttonStyle(.plain)
    }

    private var initials: String {
        let name = DeviceInfo.deviceName.trimmingCharacters(in: .whitespaces)
        guard let first = name.first else { return "A" }
        return String(first).uppercased()
    }

    // MARK: - Connectivity

    private var connectivityCard: some View {
        card {
            rowButton(icon: "airplane",
                      tint: Color(red: 1.00, green: 0.58, blue: 0.00),
                      title: "Airplane Mode") {
                openSystemSettings()
            }
            divider
            rowButton(icon: "wifi",
                      tint: Color(red: 0.00, green: 0.48, blue: 1.00),
                      title: "Wi-Fi",
                                             value: network.showsWiFi ? "On" : "Off") {
                openSystemSettings()
            }
            divider
            rowButton(customIcon: AnyView(bluetoothTile()),
                      title: "Bluetooth") {
                openSystemSettings()
            }
            divider
            rowButton(icon: "antenna.radiowaves.left.and.right",
                      tint: Color(red: 0.20, green: 0.78, blue: 0.35),
                      title: "Mobile Service",
                      value: CellularInfo.technology) {
                openSystemSettings()
            }
            divider
            rowButton(icon: "personalhotspot",
                      tint: Color(red: 0.20, green: 0.78, blue: 0.35),
                      title: "Personal Hotspot") {
                openSystemSettings()
            }
            divider
            rowButton(icon: "battery.100",
                      tint: Color(red: 0.20, green: 0.78, blue: 0.35),
                                                title: "Battery",
                          value: DeviceInfo.batteryText == "—" ? nil : DeviceInfo.batteryText) {
                openSystemSettings()
            }
        }
        .padding(.top, 24)
    }

    // MARK: - System

    private var systemCard: some View {
        card {
            rowButton(icon: "gearshape.fill",
                      tint: Color(red: 0.56, green: 0.56, blue: 0.58),
                      title: "General") {
                page = .general
            }
            divider
            rowButton(icon: "person.crop.circle",
                      tint: Color(red: 0.00, green: 0.48, blue: 1.00),
                      title: "Accessibility") {
                openSystemSettings()
            }
            if DeviceInfo.hasActionButton {
                divider
                rowButton(icon: "button.programmable",
                          tint: Color(red: 0.00, green: 0.48, blue: 1.00),
                          title: "Action Button") {
                    openSystemSettings()
                }
            }
            divider
            rowButton(icon: "circle.lefthalf.filled",
                      tint: Color(red: 0.22, green: 0.24, blue: 0.28),
                      title: "Appearance",
                      value: os.isDarkMode ? "Dark" : "Light") {
                page = .appearance
            }
            divider
            rowButton(icon: "camera.fill",
                      tint: Color(red: 0.62, green: 0.64, blue: 0.68),
                      title: "Camera") {
                openSystemSettings()
            }
            divider
            rowButton(icon: "switch.2",
                      tint: Color(red: 0.56, green: 0.56, blue: 0.58),
                      title: "Control Centre") {
                openSystemSettings()
            }
        }
    }

    // MARK: - Notifications

    private var notificationsCard: some View {
        card {
            rowButton(icon: "bell.badge.fill",
                      tint: Color(red: 1.00, green: 0.23, blue: 0.19),
                      title: "Notifications") {
                openSystemSettings()
            }
            divider
            rowButton(icon: "speaker.wave.2.fill",
                      tint: Color(red: 1.00, green: 0.18, blue: 0.33),
                      title: "Sounds & Haptics") {
                page = .sounds
            }
            divider
            rowButton(icon: "moon.fill",
                      tint: Color(red: 0.35, green: 0.34, blue: 0.84),
                      title: "Focus") {
                openSystemSettings()
            }
            divider
            rowButton(icon: "hourglass",
                      tint: Color(red: 0.35, green: 0.34, blue: 0.84),
                      title: "Screen Time") {
                openSystemSettings()
            }
        }
        .padding(.top, 24)
    }

    // MARK: - Apps

    private var appsCard: some View {
        card {
            rowButton(icon: "photo.on.rectangle",
                      tint: Color(red: 0.12, green: 0.68, blue: 0.90),
                      title: "Wallpaper",
                      value: os.wallpaperStyle.name) {
                page = .wallpaper
            }
            divider
            rowButton(icon: "sparkles",
                      tint: Color(red: 0.44, green: 0.36, blue: 0.94),
                      title: "Apple Intelligence & Siri",
                      value: os.appleIntelligence ? "Ready" : "Off") {
                page = .siri
            }
            divider
            rowButton(icon: "hand.raised.fill",
                      tint: Color(red: 0.00, green: 0.48, blue: 1.00),
                      title: "Privacy & Security") {
                page = .privacy
            }
            divider
            rowButton(icon: "faceid",
                      tint: Color(red: 0.20, green: 0.78, blue: 0.35),
                      title: "Face ID & Passcode") {
                openSystemSettings()
            }
        }
        .padding(.top, 24)
    }

    // MARK: - NewOS

    private var newOSCard: some View {
        VStack(alignment: .leading, spacing: 0) {
            sectionHeader("NewOS")

            card {
                rowButton(icon: "lock.fill",
                          tint: Color(red: 0.56, green: 0.56, blue: 0.58),
                          title: "Lock Screen") {
                    page = .lockScreen
                }
                divider
                rowButton(icon: "arrow.counterclockwise",
                          tint: Color(red: 0.56, green: 0.56, blue: 0.58),
                          title: "Reset Glass") {
                    showResetAlert = true
                }
            }

            Text("NewOS \\(SystemInfo.version) · A recreation of iOS 27. Not affiliated with Apple.")
                .font(.system(size: 12))
                .foregroundColor(.secondary)
                .padding(.horizontal, sideMargin + 4)
                .padding(.top, 8)
        }
    }

    private var footer: some View {
        VStack(spacing: 4) {
            Text("Runs on iOS 15.0 and later")
            Text("Real data stays on this phone")
        }
        .font(.system(size: 12))
        .foregroundColor(.secondary)
        .frame(maxWidth: .infinity)
        .multilineTextAlignment(.center)
        .padding(.horizontal, 24)
        .padding(.top, 28)
    }

    // MARK: - Search results

    private var searchResults: some View {
        VStack(alignment: .leading, spacing: 0) {
            sectionHeader("Results")

            card {
                if filteredEntries.isEmpty {
                    Text("No Results")
                        .font(.system(size: 17))
                        .foregroundColor(.secondary)
                        .frame(maxWidth: .infinity, alignment: .leading)
                        .padding(.horizontal, 16)
                        .frame(height: rowHeight)
                } else {
                    ForEach(Array(filteredEntries.enumerated()), id: \.element.id) { index, entry in
                        rowButton(icon: entry.symbol,
                                  tint: entry.tint,
                                  title: entry.title,
                                  chevron: true) {
                            open(entry.destination)
                        }
                        if index < filteredEntries.count - 1 {
                            divider
                        }
                    }
                }
            }
        }
        .padding(.top, 4)
    }

    private var filteredEntries: [SettingsSearchEntry] {
        let query = search.trimmingCharacters(in: .whitespaces)
        guard !query.isEmpty else { return [] }
        return SettingsSearchEntry.all.filter {
            $0.title.localizedCaseInsensitiveContains(query)
        }
    }

    private func open(_ destination: SettingsDestination) {
        switch destination {
        case .page(let target):
            page = target
            search = ""
        case .system:
            openSystemSettings()
        }
    }

    // MARK: - Appearance page

    @ViewBuilder
    private var pageContent: some View {
        switch page {
        case .root:
            EmptyView()
        case .appearance:
            appearancePage
        case .liquidGlass:
            liquidGlassPage
        case .wallpaper:
            wallpaperPage
        case .general:
            generalPage
        case .privacy:
            privacyPage
        case .sounds:
            soundsPage
        case .siri:
            siriPage
        case .lockScreen:
            lockScreenPage
        }
    }

    private var appearancePage: some View {
        VStack(alignment: .leading, spacing: 0) {
            sectionHeader("Appearance")

            card {
                HStack(spacing: 28) {
                    themeOption(title: "Light", dark: false)
                    themeOption(title: "Dark", dark: true)
                }
                .frame(maxWidth: .infinity)
                .padding(.vertical, 18)

                divider
                HStack(spacing: 12) {
                    symbolTile("circle.lefthalf.filled",
                               Color(red: 0.22, green: 0.24, blue: 0.28))
                    Text("Automatic")
                        .font(.system(size: 17))
                        .foregroundColor(.primary)
                    Spacer(minLength: 8)
                    Toggle("", isOn: $automatic)
                        .labelsHidden()
                        .tint(.green)
                }
                .padding(.horizontal, 16)
                .frame(minHeight: rowHeight)
                .onChange(of: automatic) { isOn in
                    if isOn { syncAutomaticTheme() }
                }
            }

            Text("Switches between Light and Dark with the time of day.")
                .font(.system(size: 12))
                .foregroundColor(.secondary)
                .padding(.horizontal, sideMargin + 4)
                .padding(.top, 7)

            sectionHeader("Liquid Glass")

            card {
                rowButton(icon: "circle.lefthalf.filled",
                          tint: Color(red: 0.12, green: 0.46, blue: 0.92),
                          title: "Liquid Glass",
                          value: glassLabel) {
                    page = .liquidGlass
                }
            }

            Text("Liquid Glass dynamically adapts to the content beneath.")
                .font(.system(size: 12))
                .foregroundColor(.secondary)
                .padding(.horizontal, sideMargin + 4)
                .padding(.top, 7)

            card {
                rowButton(icon: "textformat.size",
                          tint: Color(red: 0.00, green: 0.48, blue: 1.00),
                          title: "Text Size") {
                    openSystemSettings()
                }
                divider
                rowButton(icon: "bold",
                          tint: Color(red: 0.00, green: 0.48, blue: 1.00),
                          title: "Bold Text") {
                    openSystemSettings()
                }
                divider
                rowButton(icon: "arrow.up.left.and.arrow.down.right",
                          tint: Color(red: 0.00, green: 0.48, blue: 1.00),
                          title: "Display Zoom",
                          value: "Default") {
                    openSystemSettings()
                }
            }
            .padding(.top, 24)
        }
        .onAppear { syncAutomaticTheme() }
    }

    private func syncAutomaticTheme() {
        guard automatic else { return }
        let hour = Calendar.current.component(.hour, from: Date())
        withAnimation(NewOSTheme.panel) {
            os.isDarkMode = hour >= 19 || hour < 7
        }
    }

    private func themeOption(title: String, dark: Bool) -> some View {
        let selected = os.isDarkMode == dark

        return Button {
            withAnimation(NewOSTheme.panel) {
                os.isDarkMode = dark
            }
            Haptics.selection(enabled: os.hapticsEnabled)
        } label: {
            VStack(spacing: 9) {
                ZStack(alignment: .top) {
                    WallpaperThumbnail(style: os.wallpaperStyle)
                    Rectangle()
                        .fill(dark ? Color.black.opacity(0.44) : Color.white.opacity(0.55))

                    VStack(spacing: 3) {
                        Image(systemName: "lock.fill")
                            .font(.system(size: 7, weight: .semibold))
                            .opacity(0.75)
                        Text(TimeFormat.clock(Date()))
                            .font(.system(size: 22, weight: .regular, design: .rounded))
                        RoundedRectangle(cornerRadius: 5, style: .continuous)
                            .fill(Color.white.opacity(dark ? 0.16 : 0.42))
                            .frame(width: 64, height: 16)
                    }
                    .foregroundColor(.white)
                    .shadow(color: .black.opacity(dark ? 0.25 : 0.12), radius: 3, y: 1)
                    .padding(.top, 20)
                }
                .frame(width: 116, height: 196)
                .clipShape(RoundedRectangle(cornerRadius: 18, style: .continuous))
                .overlay(
                    RoundedRectangle(cornerRadius: 18, style: .continuous)
                        .strokeBorder(Color.white.opacity(dark ? 0.16 : 0.55),
                                      lineWidth: 0.6)
                )

                Text(title)
                    .font(.system(size: 15))
                    .foregroundColor(.primary)

                Group {
                    if selected {
                        Image(systemName: "checkmark.circle.fill")
                            .font(.system(size: 19))
                            .foregroundColor(Color(red: 0.00, green: 0.48, blue: 1.00))
                    } else {
                        Circle()
                            .strokeBorder(Color(uiColor: .tertiaryLabel), lineWidth: 1.5)
                            .frame(width: 19, height: 19)
                    }
                }
                .frame(height: 20)
            }
        }
        .buttonStyle(.plain)
    }

    private var glassLabel: String {
        if os.glassTint < 0.30 { return "More Clear" }
        if os.glassTint < 0.66 { return "Default" }
        return "More Tinted"
    }

    // MARK: - Liquid Glass page

    private var liquidGlassPage: some View {
        VStack(alignment: .leading, spacing: 0) {
            liquidGlassPreview
                .padding(.horizontal, sideMargin)
                .padding(.top, 8)

            HStack(spacing: 14) {
                Image(systemName: "square.dashed")
                    .font(.system(size: 18, weight: .medium))
                    .foregroundColor(.secondary)

                Slider(
                    value: Binding(get: { os.glassTint },
                                   set: { os.setGlassTint($0) }),
                    in: 0...1
                )
                .tint(Color(red: 0.00, green: 0.48, blue: 1.00))

                Image(systemName: "square.fill")
                    .font(.system(size: 18, weight: .medium))
                    .foregroundColor(.secondary)
            }
            .padding(.horizontal, sideMargin + 8)
            .padding(.top, 20)

            Text("Clear is more transparent and tinted increases opacity, adding contrast to content and controls.")
                .font(.system(size: 13))
                .foregroundColor(.secondary)
                .padding(.horizontal, sideMargin + 4)
                .padding(.top, 8)
        }
    }

    private var liquidGlassPreview: some View {
        ZStack(alignment: .bottomLeading) {
            WallpaperThumbnail(style: os.wallpaperStyle)
                .frame(height: 300)

            LinearGradient(
                colors: [Color.clear, Color.black.opacity(0.52)],
                startPoint: .center,
                endPoint: .bottom
            )

            VStack(alignment: .leading, spacing: 10) {
                HStack {
                    Image(systemName: "line.3.horizontal")
                        .font(.system(size: 13, weight: .semibold))
                        .foregroundColor(.white)
                        .frame(width: 34, height: 34)
                        .background(Circle().fill(.ultraThinMaterial))
                        .environment(\.colorScheme, .dark)
                    Spacer(minLength: 0)
                }

                HStack(spacing: 7) {
                    Image(systemName: "magnifyingglass")
                        .font(.system(size: 14, weight: .semibold))
                    Text("Search")
                        .font(.system(size: 15))
                }
                .foregroundColor(.white.opacity(0.85))
                .padding(.horizontal, 13)
                .frame(height: 38)
                .frame(maxWidth: .infinity, alignment: .leading)
                .background(Capsule().fill(.ultraThinMaterial))
                .environment(\.colorScheme, .dark)
                .overlay(Capsule().strokeBorder(Color.white.opacity(0.16), lineWidth: 0.6))

                Text("Liquid Glass")
                    .font(.system(size: 25, weight: .bold))
                    .foregroundColor(.white)
                    .shadow(color: .black.opacity(0.35), radius: 4, y: 1)
            }
            .padding(16)
        }
        .frame(height: 300)
        .clipShape(RoundedRectangle(cornerRadius: 30, style: .continuous))
    }

    // MARK: - Wallpaper page

    private var wallpaperPage: some View {
        VStack(alignment: .leading, spacing: 0) {
            WallpaperThumbnail(style: os.wallpaperStyle)
                .frame(height: 300)
                .overlay(
                    RoundedRectangle(cornerRadius: 20, style: .continuous)
                        .strokeBorder(Color.white.opacity(0.14), lineWidth: 0.6)
                )
                .padding(.horizontal, sideMargin)
                .padding(.top, 8)

            sectionHeader("Choose a Wallpaper")

            LazyVGrid(
                columns: [GridItem(.flexible(), spacing: 14),
                          GridItem(.flexible(), spacing: 14)],
                spacing: 16
            ) {
                ForEach(WallpaperStyle.all) { style in
                    Button {
                        os.setWallpaper(style.id)
                        Haptics.selection(enabled: os.hapticsEnabled)
                    } label: {
                        VStack(spacing: 7) {
                            WallpaperThumbnail(style: style)
                                .frame(height: 170)
                                .overlay(
                                    RoundedRectangle(cornerRadius: 20, style: .continuous)
                                        .strokeBorder(
                                            os.wallpaperStyle == style
                                                ? Color(red: 0.00, green: 0.48, blue: 1.00)
                                                : Color.primary.opacity(0.10),
                                            lineWidth: os.wallpaperStyle == style ? 2.5 : 0.8
                                        )
                                )
                                .overlay(alignment: .bottomTrailing) {
                                    if os.wallpaperStyle == style {
                                        ZStack {
                                            Circle()
                                                .fill(Color(red: 0.00, green: 0.48, blue: 1.00))
                                                .frame(width: 22, height: 22)
                                            Image(systemName: "checkmark")
                                                .font(.system(size: 11, weight: .bold))
                                                .foregroundColor(.white)
                                        }
                                        .padding(8)
                                    }
                                }

                            Text(style.name)
                                .font(.system(size: 14))
                                .foregroundColor(.primary)
                        }
                    }
                    .buttonStyle(.plain)
                }
            }
            .padding(.horizontal, sideMargin)

            Text("The wallpaper sits behind the clear icons and the glass.")
                .font(.system(size: 12))
                .foregroundColor(.secondary)
                .padding(.horizontal, sideMargin + 4)
                .padding(.top, 14)
        }
    }

    // MARK: - General page

    private var generalPage: some View {
        VStack(alignment: .leading, spacing: 0) {
            sectionHeader("About")

            card {
                infoRow("Name", DeviceInfo.deviceName)
                divider
                infoRow("NewOS Version", "\\(SystemInfo.version) (\\(SystemInfo.build))")
                divider
                infoRow("Model Name", DeviceInfo.machineName)
                divider
                infoRow("iOS Version", DeviceInfo.systemName)
                divider
                infoRow("Storage", "\\(DeviceInfo.storage.used) of \\(DeviceInfo.storage.total)")
                divider
                infoRow("Battery", DeviceInfo.batteryText + (DeviceInfo.isCharging ? " · Charging" : ""))
                divider
                infoRow("Display", DeviceInfo.screenSize)
            }

            sectionHeader("System")

            card {
                rowButton(icon: "arrow.counterclockwise",
                          tint: Color(red: 0.56, green: 0.56, blue: 0.58),
                          title: "Reset Glass") {
                    showResetAlert = true
                }
                divider
                rowButton(icon: "questionmark.circle",
                          tint: Color(red: 0.56, green: 0.56, blue: 0.58),
                          title: "About This Phone") {
                    openSystemSettings()
                }
            }

            Text("Version \\(SystemInfo.version) · Build \\(SystemInfo.build)")
                .font(.system(size: 12))
                .foregroundColor(.secondary)
                .padding(.horizontal, sideMargin + 4)
                .padding(.top, 8)
        }
    }

    // MARK: - Privacy page

    private var privacyPage: some View {
        VStack(alignment: .leading, spacing: 0) {
            sectionHeader("Privacy & Security")

            card {
                ForEach(Array(permissions.enumerated()), id: \.element.id) { index, row in
                    rowButton(icon: row.symbol,
                              tint: row.tint,
                              title: row.title,
                              value: row.state) {
                        openSystemSettings()
                    }
                    if index < permissions.count - 1 {
                        divider
                    }
                }
            }

            Text("NewOS uses the real permission state of this phone. iOS asks for access with its own alert.")
                .font(.system(size: 12))
                .foregroundColor(.secondary)
                .padding(.horizontal, sideMargin + 4)
                .padding(.top, 8)
        }
    }

    private struct PermissionRow: Identifiable {
        var id: String { title }
        let symbol: String
        let tint: Color
        let title: String
        let state: String
    }

    private var permissions: [PermissionRow] {
        [
            PermissionRow(symbol: "photo.on.rectangle",
                          tint: Color(red: 0.98, green: 0.72, blue: 0.20),
                          title: "Photos",
                          state: photosState),
            PermissionRow(symbol: "camera.fill",
                          tint: Color(red: 0.60, green: 0.62, blue: 0.66),
                          title: "Camera",
                          state: stateText(for: AVCaptureDevice.authorizationStatus(for: .video))),
            PermissionRow(symbol: "person.crop.circle.fill",
                          tint: Color(red: 0.36, green: 0.54, blue: 0.96),
                          title: "Contacts",
                          state: contactsState),
            PermissionRow(symbol: "calendar",
                          tint: Color(red: 0.94, green: 0.32, blue: 0.32),
                          title: "Calendar",
                          state: calendarState),
            PermissionRow(symbol: "music.note",
                          tint: Color(red: 0.94, green: 0.24, blue: 0.42),
                          title: "Media & Apple Music",
                          state: stateText(for: MPMediaLibrary.authorizationStatus())),
            PermissionRow(symbol: "list.bullet",
                          tint: Color(red: 0.30, green: 0.52, blue: 1.00),
                          title: "Reminders",
                          state: remindersState),
            PermissionRow(symbol: "mic.fill",
                          tint: Color(red: 0.99, green: 0.52, blue: 0.26),
                          title: "Microphone",
                          state: microphoneState),
            PermissionRow(symbol: "location.fill",
                          tint: Color(red: 0.20, green: 0.62, blue: 0.96),
                          title: "Location",
                          state: locationState),
            PermissionRow(symbol: "heart.fill",
                          tint: Color(red: 0.98, green: 0.24, blue: 0.42),
                          title: "Health",
                          state: HKHealthStore.isHealthDataAvailable() ? "Steps & Heart" : "Unavailable")
        ]
    }

    private var photosState: String {
        let status = PHPhotoLibrary.authorizationStatus(for: .readWrite)
        if status == .limited { return "Limited" }
        return stateText(for: status)
    }

    private var contactsState: String {
        if #available(iOS 18.0, *) {
            if CNContactStore.authorizationStatus(for: .contacts) == .limited { return "Limited" }
        }
        return stateText(for: CNContactStore.authorizationStatus(for: .contacts))
    }

    private var calendarState: String {
        let status = EKEventStore.authorizationStatus(for: .event)
        if #available(iOS 17.0, *) {
            if status == .writeOnly { return "Write Only" }
            if status == .fullAccess { return "Allowed" }
        }
        if status == .authorized { return "Allowed" }
        if status == .denied { return "Denied" }
        if status == .restricted { return "Restricted" }
        return "Not Asked"
    }

    private func stateText(for status: AVAuthorizationStatus) -> String {
        switch status {
        case .authorized: return "Allowed"
        case .denied: return "Denied"
        case .restricted: return "Restricted"
        default: return "Not Asked"
        }
    }

    private func stateText(for status: PHAuthorizationStatus) -> String {
        switch status {
        case .authorized: return "Allowed"
        case .limited: return "Limited"
        case .denied: return "Denied"
        case .restricted: return "Restricted"
        default: return "Not Asked"
        }
    }

    private func stateText(for status: CNAuthorizationStatus) -> String {
        switch status {
        case .authorized: return "Allowed"
        case .denied: return "Denied"
        case .restricted: return "Restricted"
        default: return "Not Asked"
        }
    }

    private func stateText(for status: MPMediaLibraryAuthorizationStatus) -> String {
        switch status {
        case .authorized: return "Allowed"
        case .denied: return "Denied"
        case .restricted: return "Restricted"
        default: return "Not Asked"
        }
    }

    private var remindersState: String {
        let status = EKEventStore.authorizationStatus(for: .reminder)
        if #available(iOS 17.0, *) {
            if status == .fullAccess { return "Allowed" }
        }
        if status == .authorized { return "Allowed" }
        if status == .denied { return "Denied" }
        if status == .restricted { return "Restricted" }
        return "Not Asked"
    }

    private var microphoneState: String {
        switch AVAudioSession.sharedInstance().recordPermission {
        case .granted: return "Allowed"
        case .denied: return "Denied"
        default: return "Not Asked"
        }
    }

    private var locationState: String {
        switch CLLocationManager().authorizationStatus {
        case .authorizedAlways, .authorizedWhenInUse: return "Allowed"
        case .denied: return "Denied"
        case .restricted: return "Restricted"
        default: return "Not Asked"
        }
    }

    // MARK: - Sounds page

    private var soundsPage: some View {
        VStack(alignment: .leading, spacing: 0) {
            sectionHeader("Sounds & Haptics")

            card {
                HStack(spacing: 12) {
                    symbolTile("hand.tap.fill",
                               Color(red: 1.00, green: 0.18, blue: 0.33))
                    Text("Haptic Feedback")
                        .font(.system(size: 17))
                        .foregroundColor(.primary)
                    Spacer(minLength: 8)
                    Toggle("", isOn: Binding(get: { os.hapticsEnabled },
                                             set: { os.hapticsEnabled = $0 }))
                        .labelsHidden()
                        .tint(.green)
                }
                .padding(.horizontal, 16)
                .frame(minHeight: rowHeight)

                divider

                rowButton(icon: "speaker.wave.2.fill",
                          tint: Color(red: 1.00, green: 0.18, blue: 0.33),
                          title: "Ringtone & Sounds") {
                    openSystemSettings()
                }
            }

            Text("Haptics gives a small tap when a control is pressed.")
                .font(.system(size: 12))
                .foregroundColor(.secondary)
                .padding(.horizontal, sideMargin + 4)
                .padding(.top, 8)
        }
    }

    // MARK: - Siri page

    private var siriPage: some View {
        VStack(alignment: .leading, spacing: 0) {
            sectionHeader("Apple Intelligence & Siri")

            card {
                HStack(spacing: 12) {
                    symbolTile("sparkles",
                               Color(red: 0.44, green: 0.36, blue: 0.94))
                    Text("Apple Intelligence")
                        .font(.system(size: 17))
                        .foregroundColor(.primary)
                    Spacer(minLength: 8)
                    Toggle("", isOn: Binding(get: { os.appleIntelligence },
                                             set: { os.appleIntelligence = $0 }))
                        .labelsHidden()
                        .tint(.green)
                }
                .padding(.horizontal, 16)
                .frame(minHeight: rowHeight)

                divider

                rowButton(icon: "waveform",
                          tint: Color(red: 0.30, green: 0.44, blue: 0.94),
                          title: "Siri",
                          value: os.appleIntelligence ? "Ready" : "Off") {
                    os.appleIntelligence = true
                    os.activateSiri()
                }
            }

            Text("Siri runs on this phone in this recreation. No audio leaves the device.")
                .font(.system(size: 12))
                .foregroundColor(.secondary)
                .padding(.horizontal, sideMargin + 4)
                .padding(.top, 8)
        }
    }

    // MARK: - Lock Screen page

    private var lockScreenPage: some View {
        VStack(alignment: .leading, spacing: 0) {
            sectionHeader("Lock Screen")

            card {
                HStack(spacing: 12) {
                    symbolTile("clock.fill",
                               Color(red: 0.98, green: 0.58, blue: 0.20))
                    Text("Compact Lock Clock")
                        .font(.system(size: 17))
                        .foregroundColor(.primary)
                    Spacer(minLength: 8)
                    Toggle("", isOn: Binding(get: { os.smallLockClock },
                                             set: { os.smallLockClock = $0 }))
                        .labelsHidden()
                        .tint(.green)
                }
                .padding(.horizontal, 16)
                .frame(minHeight: rowHeight)

                divider

                Menu {
                    ForEach(Array(clockWeights.enumerated()), id: \.offset) { index, weight in
                        Button(weight) {
                            os.clockWeightIndex = index
                            Haptics.selection(enabled: os.hapticsEnabled)
                        }
                    }
                } label: {
                    rowBody(icon: AnyView(symbolTile("clock.fill",
                                                     Color(red: 0.98, green: 0.58, blue: 0.20))),
                            title: "Clock Weight",
                            value: os.clockWeightName,
                            chevron: true)
                }
            }

            Text("A long press on the Lock Screen clock also changes the weight.")
                .font(.system(size: 12))
                .foregroundColor(.secondary)
                .padding(.horizontal, sideMargin + 4)
                .padding(.top, 8)
        }
    }

    private let clockWeights = ["Ultra Light", "Light", "Regular", "Semibold", "Heavy"]

    // MARK: - Building blocks

    private func sectionHeader(_ text: String) -> some View {
        Text(text)
            .font(.system(size: 13))
            .foregroundColor(.secondary)
            .padding(.horizontal, sideMargin + 4)
            .padding(.top, 24)
            .padding(.bottom, 7)
    }

    private func card<Content: View>(@ViewBuilder content: () -> Content) -> some View {
        VStack(spacing: 0) {
            content()
        }
        .background(cardColor)
        .clipShape(RoundedRectangle(cornerRadius: cardRadius, style: .continuous))
        .padding(.horizontal, sideMargin)
    }

    private var divider: some View {
        Rectangle()
            .fill(separatorColor)
            .frame(height: 0.5)
            .padding(.leading, 61)
    }

    private func symbolTile(_ icon: String, _ tint: Color) -> some View {
        Image(systemName: icon)
            .font(.system(size: 16, weight: .semibold))
            .foregroundColor(.white)
            .frame(width: 29, height: 29)
            .background(
                RoundedRectangle(cornerRadius: 7.5, style: .continuous)
                    .fill(tint)
            )
    }

    private func bluetoothTile() -> some View {
        ZStack {
            RoundedRectangle(cornerRadius: 7.5, style: .continuous)
                .fill(Color(red: 0.00, green: 0.48, blue: 1.00))
            BluetoothMark()
                .stroke(Color.white, style: StrokeStyle(lineWidth: 1.5, lineCap: .round, lineJoin: .round))
                .frame(width: 14, height: 19)
        }
        .frame(width: 29, height: 29)
    }

    private func rowBody(icon: AnyView,
                         title: String,
                         value: String? = nil,
                         chevron: Bool) -> some View {
        HStack(spacing: 12) {
            icon

            Text(title)
                .font(.system(size: 17))
                .foregroundColor(.primary)
                .lineLimit(1)

            Spacer(minLength: 8)

            if let value = value, !value.isEmpty {
                Text(value)
                    .font(.system(size: 17))
                    .foregroundColor(.secondary)
                    .lineLimit(1)
                    .minimumScaleFactor(0.8)
            }

            if chevron {
                Image(systemName: "chevron.right")
                    .font(.system(size: 13, weight: .semibold))
                    .foregroundColor(Color(uiColor: .tertiaryLabel))
            }
        }
        .padding(.horizontal, 16)
        .frame(minHeight: rowHeight)
        .contentShape(Rectangle())
    }

    private func rowButton(icon: String,
                           tint: Color,
                           title: String,
                           value: String? = nil,
                           chevron: Bool = true,
                           action: @escaping () -> Void) -> some View {
        Button(action: action) {
            rowBody(icon: AnyView(symbolTile(icon, tint)),
                    title: title,
                    value: value,
                    chevron: chevron)
        }
        .buttonStyle(.plain)
    }

    private func rowButton(customIcon: AnyView,
                           title: String,
                           value: String? = nil,
                           chevron: Bool = true,
                           action: @escaping () -> Void) -> some View {
        Button(action: action) {
            rowBody(icon: customIcon, title: title, value: value, chevron: chevron)
        }
        .buttonStyle(.plain)
    }

    private func infoRow(_ title: String, _ value: String) -> some View {
        HStack(spacing: 12) {
            Text(title)
                .font(.system(size: 17))
                .foregroundColor(.primary)
            Spacer(minLength: 8)
            Text(value)
                .font(.system(size: 17))
                .foregroundColor(.secondary)
                .lineLimit(1)
                .minimumScaleFactor(0.8)
        }
        .padding(.horizontal, 16)
        .frame(minHeight: rowHeight)
    }

    private func openSystemSettings() {
        guard let url = URL(string: UIApplication.openSettingsURLString) else { return }
        UIApplication.shared.open(url)
    }
}

// MARK: - Pages

private enum SettingsPage: Hashable {
    case root
    case appearance
    case liquidGlass
    case wallpaper
    case general
    case privacy
    case sounds
    case siri
    case lockScreen

    var title: String {
        switch self {
        case .root: return "Settings"
        case .appearance: return "Appearance"
        case .liquidGlass: return "Liquid Glass"
        case .wallpaper: return "Wallpaper"
        case .general: return "General"
        case .privacy: return "Privacy & Security"
        case .sounds: return "Sounds & Haptics"
        case .siri: return "Apple Intelligence & Siri"
        case .lockScreen: return "Lock Screen"
        }
    }

    /// Lets a smoke launch open one page for a screenshot.
    static var smokeInitialPage: SettingsPage {
        let arguments = ProcessInfo.processInfo.arguments
        guard let flag = arguments.firstIndex(of: "--smoke-step"),
              arguments.index(after: flag) < arguments.endIndex else { return .root }
        switch arguments[arguments.index(after: flag)] {
        case "appearance": return .appearance
        case "liquid": return .liquidGlass
        default: return .root
        }
    }
}

private enum SettingsDestination {
    case page(SettingsPage)
    case system
}

private struct SettingsSearchEntry: Identifiable {
    let id: String
    let title: String
    let symbol: String
    let tint: Color
    let destination: SettingsDestination

    static let all: [SettingsSearchEntry] = [
        SettingsSearchEntry(id: "appearance", title: "Appearance", symbol: "circle.lefthalf.filled",
                            tint: Color(red: 0.22, green: 0.24, blue: 0.28), destination: .page(.appearance)),
        SettingsSearchEntry(id: "liquidglass", title: "Liquid Glass", symbol: "circle.lefthalf.filled",
                            tint: Color(red: 0.12, green: 0.46, blue: 0.92), destination: .page(.liquidGlass)),
        SettingsSearchEntry(id: "wallpaper", title: "Wallpaper", symbol: "photo.on.rectangle",
                            tint: Color(red: 0.12, green: 0.68, blue: 0.90), destination: .page(.wallpaper)),
        SettingsSearchEntry(id: "general", title: "General", symbol: "gearshape.fill",
                            tint: Color(red: 0.56, green: 0.56, blue: 0.58), destination: .page(.general)),
        SettingsSearchEntry(id: "privacy", title: "Privacy & Security", symbol: "hand.raised.fill",
                            tint: Color(red: 0.00, green: 0.48, blue: 1.00), destination: .page(.privacy)),
        SettingsSearchEntry(id: "sounds", title: "Sounds & Haptics", symbol: "speaker.wave.2.fill",
                            tint: Color(red: 1.00, green: 0.18, blue: 0.33), destination: .page(.sounds)),
        SettingsSearchEntry(id: "siri", title: "Apple Intelligence & Siri", symbol: "sparkles",
                            tint: Color(red: 0.44, green: 0.36, blue: 0.94), destination: .page(.siri)),
        SettingsSearchEntry(id: "lockscreen", title: "Lock Screen", symbol: "lock.fill",
                            tint: Color(red: 0.56, green: 0.56, blue: 0.58), destination: .page(.lockScreen)),
        SettingsSearchEntry(id: "wifi", title: "Wi-Fi", symbol: "wifi",
                            tint: Color(red: 0.00, green: 0.48, blue: 1.00), destination: .system),
        SettingsSearchEntry(id: "bluetooth", title: "Bluetooth", symbol: "dot.radiowaves.left.and.right",
                            tint: Color(red: 0.00, green: 0.48, blue: 1.00), destination: .system),
        SettingsSearchEntry(id: "battery", title: "Battery", symbol: "battery.100",
                            tint: Color(red: 0.20, green: 0.78, blue: 0.35), destination: .system),
        SettingsSearchEntry(id: "notifications", title: "Notifications", symbol: "bell.badge.fill",
                            tint: Color(red: 1.00, green: 0.23, blue: 0.19), destination: .system),
        SettingsSearchEntry(id: "focus", title: "Focus", symbol: "moon.fill",
                            tint: Color(red: 0.35, green: 0.34, blue: 0.84), destination: .system),
        SettingsSearchEntry(id: "screentime", title: "Screen Time", symbol: "hourglass",
                            tint: Color(red: 0.35, green: 0.34, blue: 0.84), destination: .system),
        SettingsSearchEntry(id: "about", title: "About This Phone", symbol: "questionmark.circle",
                            tint: Color(red: 0.56, green: 0.56, blue: 0.58), destination: .system)
    ]
}

// MARK: - Bluetooth mark

/// SF Symbols has no Bluetooth mark on iOS 15, so draw the rune by hand.
private struct BluetoothMark: Shape {
    func path(in rect: CGRect) -> Path {
        let w = rect.width
        let h = rect.height
        var path = Path()
        path.move(to: CGPoint(x: rect.minX + w * 0.18, y: rect.minY + h * 0.26))
        path.addLine(to: CGPoint(x: rect.minX + w * 0.82, y: rect.minY + h * 0.68))
        path.addLine(to: CGPoint(x: rect.minX + w * 0.50, y: rect.minY + h * 0.94))
        path.addLine(to: CGPoint(x: rect.minX + w * 0.50, y: rect.minY + h * 0.06))
        path.addLine(to: CGPoint(x: rect.minX + w * 0.82, y: rect.minY + h * 0.32))
        path.addLine(to: CGPoint(x: rect.minX + w * 0.18, y: rect.minY + h * 0.74))
        return path
    }
}
