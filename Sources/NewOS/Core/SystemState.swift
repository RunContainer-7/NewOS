import Foundation
import SwiftUI
import Combine
import UIKit

/// Core system state: lock, apps, Control Center, Siri, wallpaper and connectivity.
final class SystemState: ObservableObject {
    @Published var isLocked = true
    @Published var isControlCenterOpen = false
    @Published var isSiriActive = false
    @Published var isAppSwitcherOpen = false
    @Published var activeApp: NewOSAppID = .none
    @Published var recents: [NewOSAppID] = []
    @Published var wallpaperIndex = 0
    @Published var brightness = 0.82 {
        didSet {
            UIScreen.main.brightness = CGFloat(max(0.05, min(1, brightness)))
        }
    }
    @Published var glassIntensity = 1.0
    @Published var glassTint = 0.50
    @Published var isDarkMode = true
    @Published var isFlashlightOn = false
    @Published var isIslandExpanded = false
    @Published var clockWeightIndex = 2
    @Published var smallLockClock = false
    @Published var appleIntelligence = true
    @Published var assistantStatus = "Ask me anything, on device."
    @Published var batteryLevel = 0.0
    @Published var hasBatteryReading = false
    @Published var unlockCount = 0
    @Published var hapticsEnabled = true

    private var ticker: AnyCancellable?

    init() {
        UIDevice.current.isBatteryMonitoringEnabled = true
        ticker = Timer.publish(every: 1, on: .main, in: .common)
            .autoconnect()
            .sink { [weak self] _ in
                self?.refreshBattery()
            }
    }

    // MARK: Derived values

    var wallpaperStyle: WallpaperStyle {
        let all = WallpaperStyle.all
        guard !all.isEmpty else { return WallpaperStyle.defaultStyle }
        return all[max(0, min(all.count - 1, wallpaperIndex))]
    }

    var hasOpenApp: Bool { activeApp != .none }

    var clockWeight: Font.Weight {
        switch clockWeightIndex {
        case 0: return .ultraLight
        case 1: return .light
        case 2: return .regular
        case 3: return .semibold
        case 4: return .heavy
        default: return .regular
        }
    }

    var clockWeightName: String {
        switch clockWeightIndex {
        case 0: return "Ultra Light"
        case 1: return "Light"
        case 2: return "Regular"
        case 3: return "Semibold"
        case 4: return "Heavy"
        default: return "Regular"
        }
    }

    // MARK: Lock and unlock

    func unlock() {
        guard isLocked else { return }
        isLocked = false
        unlockCount += 1
        Haptics.impact(.medium, enabled: hapticsEnabled)
    }

    func lock() {
        activeApp = .none
        isControlCenterOpen = false
        isSiriActive = false
        isAppSwitcherOpen = false
        isIslandExpanded = false
        isLocked = true
        Haptics.impact(.light, enabled: hapticsEnabled)
    }

    // MARK: Apps

    func open(_ app: NewOSAppID) {
        guard app != .none else { return }
        isLocked = false
        isControlCenterOpen = false
        isAppSwitcherOpen = false
        isIslandExpanded = false
        recents.removeAll { $0 == app }
        recents.insert(app, at: 0)
        if recents.count > 6 { recents.removeLast() }
        withAnimation(NewOSTheme.appOpen) {
            activeApp = app
        }
        Haptics.impact(.light, enabled: hapticsEnabled)
    }

    func goHome() {
        withAnimation(NewOSTheme.appClose) {
            activeApp = .none
            isAppSwitcherOpen = false
        }
        Haptics.selection(enabled: hapticsEnabled)
    }

    func closeRecent(_ app: NewOSAppID) {
        recents.removeAll { $0 == app }
        if activeApp == app { activeApp = .none }
        Haptics.impact(.light, enabled: hapticsEnabled)
    }

    // MARK: App switcher

    func setAppSwitcher(_ open: Bool) {
        guard !isLocked else { return }
        withAnimation(NewOSTheme.panel) {
            isAppSwitcherOpen = open
            if open {
                isControlCenterOpen = false
                isSiriActive = false
                isIslandExpanded = false
            }
        }
        Haptics.impact(.light, enabled: hapticsEnabled)
    }

    // MARK: Control Center

    func setControlCenter(_ open: Bool) {
        withAnimation(NewOSTheme.panel) {
            isControlCenterOpen = open
            if open {
                isIslandExpanded = false
                isAppSwitcherOpen = false
            }
        }
        Haptics.impact(.light, enabled: hapticsEnabled)
    }

    // MARK: Siri

    func activateSiri() {
        withAnimation(NewOSTheme.panel) {
            isSiriActive = true
            isControlCenterOpen = false
            isIslandExpanded = false
            isAppSwitcherOpen = false
        }
        assistantStatus = "Ready for a command."
        Haptics.impact(.medium, enabled: hapticsEnabled)
    }

    func deactivateSiri() {
        withAnimation(NewOSTheme.panel) {
            isSiriActive = false
        }
    }

    // MARK: Wallpaper and appearance

    func nextWallpaper() {
        setWallpaper((wallpaperIndex + 1) % WallpaperStyle.all.count)
    }

    func setWallpaper(_ index: Int) {
        withAnimation(NewOSTheme.panel) {
            wallpaperIndex = ((index % WallpaperStyle.all.count) + WallpaperStyle.all.count) % WallpaperStyle.all.count
        }
    }

    func setGlassIntensity(_ value: Double) {
        glassIntensity = max(0.5, min(1.5, value))
    }

    func setGlassTint(_ value: Double) {
        glassTint = max(0, min(1, value))
    }

    func cycleClockWeight() {
        clockWeightIndex = (clockWeightIndex + 1) % 5
    }

    func toggleDarkMode() {
        withAnimation(NewOSTheme.panel) {
            isDarkMode.toggle()
        }
    }

    // MARK: Connectivity

    func toggleFlashlight() {
        isFlashlightOn.toggle()
        Haptics.impact(.light, enabled: hapticsEnabled)
    }

    // MARK: Dynamic Island

    func toggleIsland() {
        withAnimation(NewOSTheme.springy) {
            isIslandExpanded.toggle()
        }
        Haptics.selection(enabled: hapticsEnabled)
    }

    // MARK: Internals

    private func refreshBattery() {
        let realBattery = UIDevice.current.batteryLevel
        guard realBattery >= 0 else { return }
        let level = Double(realBattery)
        // Publish only a real change, so the app does not refresh every second.
        if level != batteryLevel { batteryLevel = level }
        if !hasBatteryReading { hasBatteryReading = true }
    }
}
