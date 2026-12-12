import SwiftUI
import UIKit
import Photos
import AVFoundation
import Contacts
import EventKit
import MediaPlayer
import CoreLocation
import HealthKit

/// Settings, built like the real iOS Settings app: a grouped list, a search
/// field, a profile row, colored icons, and real device and permission data.
struct SettingsAppView: View {
    @EnvironmentObject private var os: NewOSState

    @State private var search = ""
    @State private var showWallpapers = false

    private let clockWeights = ["Ultra Light", "Light", "Regular", "Semibold", "Heavy"]

    private var cardColor: Color { Color(uiColor: .secondarySystemGroupedBackground) }
    private var groupedColor: Color { Color(uiColor: .systemGroupedBackground) }

    var body: some View {
        ZStack {
            groupedColor.ignoresSafeArea()

            ScrollView(.vertical, showsIndicators: false) {
                VStack(alignment: .leading, spacing: 0) {
                    Text("Settings")
                        .font(.system(size: 34, weight: .bold))
                        .foregroundColor(.primary)
                        .padding(.horizontal, 16)
                        .padding(.top, 62)

                    searchField
                        .padding(.horizontal, 16)
                        .padding(.top, 10)

                    if search.isEmpty {
                        profileCard
                            .padding(.top, 18)
                        newOSSection
                        appleIntelligenceSection
                        privacySection
                        aboutSection
                        footer
                    } else {
                        resultsSection
                    }
                }
                .padding(.bottom, 40)
            }
        }
    }

    // MARK: - Search

    private var searchField: some View {
        HStack(spacing: 6) {
            Image(systemName: "magnifyingglass")
                .font(.system(size: 14, weight: .semibold))
                .foregroundColor(.secondary)
            TextField("Search", text: $search)
                .font(.system(size: 16))
                .textInputAutocapitalization(.never)
                .disableAutocorrection(true)
            if !search.isEmpty {
                Button {
                    search = ""
                } label: {
                    Image(systemName: "xmark.circle.fill")
                        .foregroundColor(Color(uiColor: .tertiaryLabel))
                }
            }
        }
        .padding(.horizontal, 10)
        .frame(height: 36)
        .background(
            RoundedRectangle(cornerRadius: 10, style: .continuous)
                .fill(Color(uiColor: .tertiarySystemFill))
        )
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
                                colors: [Color(red: 0.42, green: 0.52, blue: 0.98),
                                         Color(red: 0.62, green: 0.36, blue: 0.94)],
                                startPoint: .topLeading,
                                endPoint: .bottomTrailing
                            )
                        )
                    Text(initials)
                        .font(.system(size: 24, weight: .semibold))
                        .foregroundColor(.white)
                }
                .frame(width: 60, height: 60)

                VStack(alignment: .leading, spacing: 2) {
                    Text(DeviceInfo.deviceName)
                        .font(.system(size: 20, weight: .semibold))
                        .foregroundColor(.primary)
                        .lineLimit(1)
                    Text("Apple ID, iCloud, Media & Purchases")
                        .font(.system(size: 12))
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
            .clipShape(RoundedRectangle(cornerRadius: 12, style: .continuous))
            .padding(.horizontal, 16)
        }
        .buttonStyle(.plain)
    }

    private var initials: String {
        let name = DeviceInfo.deviceName.trimmingCharacters(in: .whitespaces)
        return String(name.prefix(1)).uppercased()
    }

    // MARK: - NewOS

    private var newOSSection: some View {
        VStack(alignment: .leading, spacing: 0) {
            sectionHeader("NewOS")

            card {
                rowButton(icon: "photo.on.rectangle",
                          tint: Color(red: 0.20, green: 0.52, blue: 0.98),
                          title: "Wallpaper",
                          value: os.wallpaperStyle.name,
                          chevron: true) {
                    withAnimation(NewOSTheme.panel) { showWallpapers.toggle() }
                }

                if showWallpapers {
                    wallpaperPicker
                }

                divider

                VStack(spacing: 6) {
                    rowContent(icon: "sparkles",
                               tint: Color(red: 0.62, green: 0.42, blue: 0.94),
                               title: "Glass depth",
                               value: String(format: "%.2fx", os.glassIntensity),
                               chevron: false)
                    Slider(value: Binding(get: { os.glassIntensity },
                                          set: { os.setGlassIntensity($0) }),
                           in: 0.5...1.5)
                        .tint(Color(uiColor: .systemBlue))
                        .padding(.horizontal, 14)
                        .padding(.bottom, 10)
                }

                divider

                VStack(spacing: 4) {
                    rowContent(icon: "circle.lefthalf.filled",
                               tint: Color(red: 0.36, green: 0.46, blue: 0.86),
                               title: "Liquid Glass",
                               value: glassLabel,
                               chevron: false)

                    LiquidGlassAppearancePreview()
                        .padding(.horizontal, 14)
                        .padding(.top, 2)

                    Slider(value: Binding(get: { os.glassTint },
                                          set: { os.setGlassTint($0) }),
                           in: 0...1)
                        .tint(Color(uiColor: .systemBlue))
                        .padding(.horizontal, 14)

                    HStack {
                        Text("Clear")
                        Spacer()
                        Text("Tinted")
                    }
                    .font(.system(size: 10, weight: .medium))
                    .foregroundColor(.secondary)
                    .padding(.horizontal, 18)
                    .padding(.bottom, 8)
                }

                divider

                toggleRow(icon: "clock.fill",
                          tint: Color(red: 0.98, green: 0.58, blue: 0.20),
                          title: "Compact lock clock",
                          isOn: Binding(get: { os.smallLockClock },
                                        set: { os.smallLockClock = $0 }))

                divider

                toggleRow(icon: "moon.fill",
                          tint: Color(red: 0.30, green: 0.32, blue: 0.40),
                          title: "Dark glass",
                          isOn: Binding(get: { os.isDarkMode },
                                        set: { os.isDarkMode = $0 }))

                divider

                toggleRow(icon: "hand.tap.fill",
                          tint: Color(red: 0.94, green: 0.36, blue: 0.52),
                          title: "Haptic feedback",
                          isOn: Binding(get: { os.hapticsEnabled },
                                        set: { os.hapticsEnabled = $0 }))

                divider

                clockWeightRow

                divider

                rowButton(icon: "arrow.counterclockwise",
                          tint: Color(red: 0.55, green: 0.56, blue: 0.58),
                          title: "Reset glass",
                          value: nil,
                          chevron: false) {
                    os.setGlassIntensity(1.0)
                }
            }
        }
    }

    private var wallpaperPicker: some View {
        HStack(spacing: 10) {
            ForEach(WallpaperStyle.all) { style in
                Button {
                    os.setWallpaper(style.id)
                } label: {
                    WallpaperThumbnail(style: style)
                        .frame(height: 92)
                        .overlay(
                            RoundedRectangle(cornerRadius: 16, style: .continuous)
                                .strokeBorder(Color.primary.opacity(os.wallpaperIndex == style.id ? 0.8 : 0.12),
                                              lineWidth: os.wallpaperIndex == style.id ? 2 : 1)
                        )
                }
                .buttonStyle(.plain)
            }
        }
        .padding(.horizontal, 14)
        .padding(.bottom, 12)
    }

    private var clockWeightRow: some View {
        Menu {
            ForEach(0..<clockWeights.count, id: \.self) { index in
                Button(clockWeights[index]) {
                    os.clockWeightIndex = index
                    Haptics.selection(enabled: os.hapticsEnabled)
                }
            }
        } label: {
            rowContent(icon: "clock.fill",
                       tint: Color(red: 0.98, green: 0.58, blue: 0.20),
                       title: "Clock weight",
                       value: os.clockWeightName,
                       chevron: true)
        }
    }

    // MARK: - Apple Intelligence

    private var appleIntelligenceSection: some View {
        VStack(alignment: .leading, spacing: 0) {
            sectionHeader("Apple Intelligence & Siri")

            card {
                toggleRow(icon: "sparkles",
                          tint: Color(red: 0.58, green: 0.40, blue: 0.98),
                          title: "Apple Intelligence",
                          isOn: Binding(get: { os.appleIntelligence },
                                        set: { os.appleIntelligence = $0 }))

                divider

                rowButton(icon: "waveform",
                          tint: Color(red: 0.42, green: 0.52, blue: 0.98),
                          title: "Siri",
                          value: os.appleIntelligence ? "Ready" : "Off",
                          chevron: true) {
                    os.appleIntelligence = true
                    os.activateSiri()
                }
            }
        }
    }

    private var glassLabel: String {
        if os.glassTint < 0.34 { return "Clear" }
        if os.glassTint < 0.70 { return "Balanced" }
        return "Tinted"
    }

    // MARK: - Privacy

    private var privacySection: some View {
        VStack(alignment: .leading, spacing: 0) {
            sectionHeader("Privacy & Access")

            card {
                ForEach(permissions) { row in
                    rowButton(icon: row.symbol,
                              tint: row.tint,
                              title: row.title,
                              value: row.state,
                              chevron: true) {
                        openSystemSettings()
                    }
                    if row.id != permissions.last?.id {
                        divider
                    }
                }
            }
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

    // MARK: - About

    private var aboutSection: some View {
        VStack(alignment: .leading, spacing: 0) {
            sectionHeader("About")

            card {
                infoRow("Version", "\(SystemInfo.version) (\(SystemInfo.build))")
                divider
                infoRow("Model", DeviceInfo.machineName)
                divider
                infoRow("iOS", DeviceInfo.systemName)
                divider
                infoRow("Storage", "\(DeviceInfo.storage.used) of \(DeviceInfo.storage.total)")
                divider
                infoRow("Battery", DeviceInfo.batteryText + (DeviceInfo.isCharging ? " · Charging" : ""))
                divider
                infoRow("Uptime", DeviceInfo.uptimeText)
                divider
                infoRow("Display", DeviceInfo.screenSize)
            }
        }
    }

    private var footer: some View {
        VStack(spacing: 4) {
            Text("NewOS \(SystemInfo.version) · A recreation of iOS 27")
            Text("Not affiliated with Apple. Runs on iOS 15.0 and later.")
        }
        .font(.system(size: 11))
        .foregroundColor(.secondary)
        .multilineTextAlignment(.center)
        .frame(maxWidth: .infinity)
        .padding(.horizontal, 24)
        .padding(.top, 24)
    }

    // MARK: - Search results

    private var resultsSection: some View {
        VStack(alignment: .leading, spacing: 0) {
            sectionHeader("Results")

            card {
                if searchRows.isEmpty {
                    Text("No Results")
                        .font(.system(size: 15))
                        .foregroundColor(.secondary)
                        .frame(maxWidth: .infinity, alignment: .leading)
                        .padding(.horizontal, 14)
                        .frame(height: 44)
                } else {
                    ForEach(0..<searchRows.count, id: \.self) { index in
                        infoRow(searchRows[index].0, searchRows[index].1)
                        if index < searchRows.count - 1 {
                            divider
                        }
                    }
                }
            }
        }
    }

    private var searchRows: [(String, String)] {
        var rows: [(String, String)] = permissions.map { ($0.title, $0.state) }
        rows.append(("Wallpaper", os.wallpaperStyle.name))
        rows.append(("Glass depth", String(format: "%.2fx", os.glassIntensity)))
        rows.append(("Dark glass", os.isDarkMode ? "On" : "Off"))
        rows.append(("Haptic feedback", os.hapticsEnabled ? "On" : "Off"))
        rows.append(("Clock weight", os.clockWeightName))
        rows.append(("Apple Intelligence", os.appleIntelligence ? "On" : "Off"))
        rows.append(("Siri", os.appleIntelligence ? "Ready" : "Off"))
        rows.append(("Liquid Glass", glassLabel))
        rows.append(("Compact lock clock", os.smallLockClock ? "On" : "Off"))
        rows.append(("Version", "\(SystemInfo.version) (\(SystemInfo.build))"))
        rows.append(("Model", DeviceInfo.machineName))
        rows.append(("iOS", DeviceInfo.systemName))
        rows.append(("Storage", "\(DeviceInfo.storage.used) of \(DeviceInfo.storage.total)"))
        rows.append(("Battery", DeviceInfo.batteryText))
        return rows.filter { $0.0.localizedCaseInsensitiveContains(search) }
    }

    // MARK: - Building blocks

    private func sectionHeader(_ text: String) -> some View {
        Text(text.uppercased())
            .font(.system(size: 13))
            .foregroundColor(.secondary)
            .padding(.horizontal, 16)
            .padding(.top, 24)
            .padding(.bottom, 7)
    }

    private func card<Content: View>(@ViewBuilder content: () -> Content) -> some View {
        VStack(spacing: 0) {
            content()
        }
        .background(cardColor)
        .clipShape(RoundedRectangle(cornerRadius: 12, style: .continuous))
        .padding(.horizontal, 16)
    }

    private var divider: some View {
        Divider().padding(.leading, 55)
    }

    private func rowContent(icon: String,
                            tint: Color,
                            title: String,
                            value: String?,
                            chevron: Bool) -> some View {
        HStack(spacing: 12) {
            Image(systemName: icon)
                .font(.system(size: 14, weight: .semibold))
                .foregroundColor(.white)
                .frame(width: 29, height: 29)
                .background(
                    RoundedRectangle(cornerRadius: 7, style: .continuous)
                        .fill(tint)
                )
            Text(title)
                .font(.system(size: 16))
                .foregroundColor(.primary)
            Spacer(minLength: 8)
            if let value = value {
                Text(value)
                    .font(.system(size: 15))
                    .foregroundColor(.secondary)
                    .lineLimit(1)
            }
            if chevron {
                Image(systemName: "chevron.right")
                    .font(.system(size: 12, weight: .semibold))
                    .foregroundColor(Color(uiColor: .tertiaryLabel))
            }
        }
        .padding(.horizontal, 14)
        .frame(minHeight: 44)
        .contentShape(Rectangle())
    }

    private func rowButton(icon: String,
                           tint: Color,
                           title: String,
                           value: String?,
                           chevron: Bool,
                           action: @escaping () -> Void) -> some View {
        Button(action: action) {
            rowContent(icon: icon, tint: tint, title: title, value: value, chevron: chevron)
        }
        .buttonStyle(.plain)
    }

    private func toggleRow(icon: String,
                           tint: Color,
                           title: String,
                           isOn: Binding<Bool>) -> some View {
        HStack(spacing: 12) {
            Image(systemName: icon)
                .font(.system(size: 14, weight: .semibold))
                .foregroundColor(.white)
                .frame(width: 29, height: 29)
                .background(
                    RoundedRectangle(cornerRadius: 7, style: .continuous)
                        .fill(tint)
                )
            Text(title)
                .font(.system(size: 16))
                .foregroundColor(.primary)
            Spacer()
            Toggle("", isOn: isOn)
                .labelsHidden()
                .tint(.green)
        }
        .padding(.horizontal, 14)
        .frame(minHeight: 44)
    }

    private func infoRow(_ title: String, _ value: String) -> some View {
        HStack(spacing: 12) {
            Text(title)
                .font(.system(size: 16))
                .foregroundColor(.primary)
            Spacer(minLength: 8)
            Text(value)
                .font(.system(size: 15))
                .foregroundColor(.secondary)
                .lineLimit(1)
                .minimumScaleFactor(0.8)
        }
        .padding(.horizontal, 14)
        .frame(minHeight: 44)
    }

    private func openSystemSettings() {
        guard let url = URL(string: UIApplication.openSettingsURLString) else { return }
        UIApplication.shared.open(url)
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

// MARK: - Liquid Glass appearance preview

/// The live sample that iOS 27 shows above its Liquid Glass slider. It uses
/// the real glass material, so both sliders change it in place.
private struct LiquidGlassAppearancePreview: View {
    var body: some View {
        ZStack {
            LinearGradient(colors: [Color(red: 0.68, green: 0.28, blue: 0.48),
                                    Color(red: 0.16, green: 0.18, blue: 0.44)],
                           startPoint: .topLeading,
                           endPoint: .bottomTrailing)

            Circle()
                .fill(Color(red: 1.00, green: 0.66, blue: 0.30).opacity(0.55))
                .frame(width: 110, height: 110)
                .blur(radius: 24)
                .offset(x: 92, y: -22)

            HStack(spacing: 10) {
                Image(systemName: "airplane")
                    .font(.system(size: 13, weight: .semibold))
                    .foregroundColor(.white)
                    .frame(width: 30, height: 30)
                    .background(Circle().fill(Color.white.opacity(0.16)))

                VStack(alignment: .leading, spacing: 1) {
                    Text("Liquid Glass")
                        .font(.system(size: 13, weight: .semibold))
                        .foregroundColor(.white)
                    Text("Clear to Tinted")
                        .font(.system(size: 9))
                        .foregroundColor(.white.opacity(0.60))
                }

                Spacer(minLength: 0)

                Image(systemName: "moon.fill")
                    .font(.system(size: 12, weight: .semibold))
                    .foregroundColor(.white.opacity(0.90))
            }
            .padding(.horizontal, 12)
            .frame(height: 52)
            .liquidGlass(cornerRadius: 26, interactive: false)
            .padding(16)
        }
        .frame(height: 104)
        .clipShape(RoundedRectangle(cornerRadius: 14, style: .continuous))
        .overlay(
            RoundedRectangle(cornerRadius: 14, style: .continuous)
                .strokeBorder(Color.white.opacity(0.16), lineWidth: 0.6)
        )
        .allowsHitTesting(false)
    }
}
