import Foundation
import SwiftUI
import Combine

// MARK: - Apps

/// Every app that NewOS can show. `.none` means "no app is open".
enum NewOSAppID: String, CaseIterable, Identifiable {
    case none
    case settings
    case safari
    case calculator
    case notes
    case terminal
    case camera
    case photos
    case contacts
    case calendar
    case music
    case shortcuts
    case clock
    case reminders
    case voiceMemos
    case files
    case maps

    var id: String { rawValue }

    /// Apps shown in the Home Screen grid, in this order.
    static let library: [NewOSAppID] = [.clock, .calendar, .reminders, .notes,
                                        .calculator, .maps, .files, .voiceMemos,
                                        .contacts, .shortcuts, .terminal, .settings]

    /// Apps shown in the floating dock by default.
    static let defaultDock: [NewOSAppID] = [.safari, .photos, .camera, .music]

    var title: String {
        switch self {
        case .none: return "Home"
        case .settings: return "Settings"
        case .safari: return "Safari"
        case .calculator: return "Calculator"
        case .notes: return "Notes"
        case .terminal: return "Terminal"
        case .camera: return "Camera"
        case .photos: return "Photos"
        case .contacts: return "Contacts"
        case .calendar: return "Calendar"
        case .music: return "Music"
        case .shortcuts: return "Shortcuts"
        case .clock: return "Clock"
        case .reminders: return "Reminders"
        case .voiceMemos: return "Voice Memos"
        case .files: return "Files"
        case .maps: return "Maps"
        }
    }

    /// SF Symbols that exist on iOS 15.
    var symbolName: String {
        switch self {
        case .none: return "house.fill"
        case .settings: return "gearshape.fill"
        case .safari: return "safari"
        case .calculator: return "plus.forwardslash.minus"
        case .notes: return "note.text"
        case .terminal: return "chevron.left.forwardslash.chevron.right"
        case .camera: return "camera.fill"
        case .photos: return "photo.on.rectangle.angled"
        case .contacts: return "person.crop.circle.fill"
        case .calendar: return "calendar"
        case .music: return "music.note"
        case .shortcuts: return "square.stack.3d.up.fill"
        case .clock: return "clock.fill"
        case .reminders: return "list.bullet"
        case .voiceMemos: return "waveform"
        case .files: return "folder.fill"
        case .maps: return "map.fill"
        }
    }

    /// Icon gradient, from top to bottom.
    var gradient: [Color] {
        switch self {
        case .none:
            return [Color(white: 0.35), Color(white: 0.15)]
        case .settings:
            return [Color(red: 0.55, green: 0.57, blue: 0.62), Color(red: 0.28, green: 0.30, blue: 0.35)]
        case .safari:
            return [Color(red: 0.24, green: 0.62, blue: 1.00), Color(red: 0.08, green: 0.32, blue: 0.85)]
        case .calculator:
            return [Color(red: 0.30, green: 0.30, blue: 0.32), Color(red: 0.10, green: 0.10, blue: 0.11)]
        case .notes:
            return [Color(red: 0.99, green: 0.84, blue: 0.24), Color(red: 0.97, green: 0.72, blue: 0.15)]
        case .terminal:
            return [Color(red: 0.13, green: 0.17, blue: 0.15), Color(red: 0.02, green: 0.05, blue: 0.04)]
        case .camera:
            return [Color(red: 0.32, green: 0.34, blue: 0.40), Color(red: 0.10, green: 0.11, blue: 0.15)]
        case .photos:
            return [Color(white: 0.98), Color(white: 0.90)]
        case .contacts:
            return [Color(white: 0.96), Color(white: 0.88)]
        case .calendar:
            return [Color(white: 0.98), Color(white: 0.92)]
        case .music:
            return [Color(red: 0.99, green: 0.31, blue: 0.42), Color(red: 0.93, green: 0.12, blue: 0.36)]
        case .shortcuts:
            return [Color(red: 0.38, green: 0.55, blue: 1.00), Color(red: 0.55, green: 0.32, blue: 0.96)]
        case .clock:
            return [Color(white: 0.98), Color(white: 0.90)]
        case .reminders:
            return [Color(white: 0.98), Color(white: 0.92)]
        case .voiceMemos:
            return [Color(white: 0.16), Color(white: 0.04)]
        case .files:
            return [Color(white: 0.98), Color(white: 0.92)]
        case .maps:
            return [Color(red: 0.36, green: 0.72, blue: 0.42), Color(red: 0.20, green: 0.52, blue: 0.86)]
        }
    }

    var accentColor: Color {
        switch self {
        case .terminal: return Color(red: 0.32, green: 0.95, blue: 0.55)
        case .notes: return Color(red: 1.00, green: 0.80, blue: 0.25)
        case .camera: return Color(red: 0.85, green: 0.87, blue: 0.92)
        case .calculator: return Color(red: 1.00, green: 0.58, blue: 0.20)
        case .settings: return Color(red: 0.70, green: 0.72, blue: 0.78)
        case .safari: return Color(red: 0.35, green: 0.70, blue: 1.00)
        case .photos: return Color(red: 0.98, green: 0.55, blue: 0.25)
        case .contacts: return Color(red: 0.62, green: 0.64, blue: 0.68)
        case .calendar: return Color(red: 0.96, green: 0.25, blue: 0.21)
        case .music: return Color(red: 0.99, green: 0.31, blue: 0.42)
        case .shortcuts: return Color(red: 0.38, green: 0.55, blue: 1.00)
        case .clock: return Color(red: 1.00, green: 0.58, blue: 0.20)
        case .reminders: return Color(red: 0.30, green: 0.52, blue: 1.00)
        case .voiceMemos: return Color(red: 0.96, green: 0.24, blue: 0.32)
        case .files: return Color(red: 0.20, green: 0.52, blue: 0.98)
        case .maps: return Color(red: 0.30, green: 0.72, blue: 0.42)
        case .none: return .white
        }
    }
}

// MARK: - Lock screen notifications

struct OSNotification: Identifiable, Equatable {
    let id = UUID()
    var appName: String
    var title: String
    var message: String
    var symbolName: String
    var accent: Color
    var minutesAgo: Int
}

// MARK: - Music

struct Track: Identifiable, Equatable {
    let id: Int
    var title: String
    var artist: String
    var album: String
    /// Length in seconds.
    var duration: Double
}

struct NowPlayingItem: Equatable {
    var track: Track
    var isPlaying: Bool
    /// 0.0 ... 1.0
    var progress: Double
}

// MARK: - Assistant actions

/// A command that the offline assistant can ask NewOS to run.
enum AssistantAction: Equatable {
    case openApp(NewOSAppID)
    case goHome
    case lock
    case unlock
    case setDarkMode(Bool)
    case nextWallpaper
    case setWallpaper(Int)
    case setWiFi(Bool)
    case setBluetooth(Bool)
    case setAirplaneMode(Bool)
    case setBrightness(Double)
    case setVolume(Double)
    case setGlassIntensity(Double)
    case setControlCenter(Bool)
    case startTimer(Int)
    case stopTimer
    case setMusicPlaying(Bool)
    case closeSiri
}

// MARK: - OS state

/// The single source of truth for the whole simulated operating system.
final class NewOSState: ObservableObject {

    // MARK: Core OS state

    @Published var isLocked: Bool = true
    @Published var isControlCenterOpen: Bool = false
    @Published var isSiriActive: Bool = false
    @Published var activeApp: NewOSAppID = .none
    @Published var wallpaperIndex: Int = 0
    @Published var brightness: Double = 0.82
    @Published var volume: Double = 0.55
    @Published var wifiEnabled: Bool = true
    @Published var bluetoothEnabled: Bool = true
    @Published var glassIntensity: Double = 1.0
    @Published var dockApps: [NewOSAppID] = NewOSAppID.defaultDock

    // MARK: Extra OS state

    @Published var airplaneMode: Bool = false
    @Published var isDarkMode: Bool = true
    @Published var screenMirroring: Bool = false
    @Published var isFlashlightOn: Bool = false
    @Published var isIslandExpanded: Bool = false
    @Published var clockWeightIndex: Int = 2
    @Published var notifications: [OSNotification]
    @Published var nowPlaying: NowPlayingItem
    @Published var timerRemaining: Int = 0
    @Published var timerIsRunning: Bool = false
    @Published var assistantStatus: String = "Ask me anything, on device."
    @Published var currentDate: Date = Date()
    @Published var batteryLevel: Double = 0.78
    @Published var unlockCount: Int = 0
    @Published var hapticsEnabled: Bool = true

    /// Tracks of the simulated music app.
    let tracks: [Track]

    private var ticker: AnyCancellable?

    // MARK: Init

    init() {
        let trackList: [Track] = [
            Track(id: 0, title: "Liquid Dreams", artist: "Neon Fields", album: "Backported", duration: 214),
            Track(id: 1, title: "Glass Horizon", artist: "Aurora Lines", album: "Night Shift", duration: 187),
            Track(id: 2, title: "Legacy Hardware", artist: "The Legacy", album: "iOS 27", duration: 243)
        ]
        self.tracks = trackList

        self.notifications = [
            OSNotification(appName: "Messages",
                           title: "Sam",
                           message: "The new glass build looks unreal on my old phone.",
                           symbolName: "message.fill",
                           accent: Color(red: 0.20, green: 0.85, blue: 0.40),
                           minutesAgo: 2),
            OSNotification(appName: "NewOS",
                           title: "Welcome to iOS 27",
                           message: "Running on legacy hardware. Swipe up to begin.",
                           symbolName: "sparkles",
                           accent: Color(red: 0.45, green: 0.65, blue: 1.00),
                           minutesAgo: 9),
            OSNotification(appName: "Weather",
                           title: "Clear skies tonight",
                           message: "18° and calm. A good night for a glass UI.",
                           symbolName: "cloud.sun.fill",
                           accent: Color(red: 1.00, green: 0.72, blue: 0.25),
                           minutesAgo: 24)
        ]
        self.nowPlaying = NowPlayingItem(track: trackList[0], isPlaying: false, progress: 0.18)
        UIDevice.current.isBatteryMonitoringEnabled = true

        ticker = Timer.publish(every: 1, on: .main, in: .common)
            .autoconnect()
            .sink { [weak self] date in
                self?.tick(date)
            }
    }

    // MARK: Derived values

    var wallpaperStyle: WallpaperStyle {
        let all = WallpaperStyle.all
        guard !all.isEmpty else { return WallpaperStyle.defaultStyle }
        return all[max(0, min(all.count - 1, wallpaperIndex))]
    }

    var hasOpenApp: Bool { activeApp != .none }

    /// How dark the screen overlay is. 1.0 brightness means no overlay.
    var dimmingOpacity: Double {
        Double(max(0.0, min(1.0, 1.0 - brightness))) * 0.75
    }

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

    var timerText: String {
        let minutes = timerRemaining / 60
        let seconds = timerRemaining % 60
        return String(format: "%02d:%02d", minutes, seconds)
    }

    var nowPlayingTimeText: String {
        let elapsed = nowPlaying.progress * nowPlaying.track.duration
        return Self.timeText(seconds: elapsed)
    }

    var statusSummary: String {
        if isSiriActive { return "NewOS Intelligence" }
        if timerIsRunning { return timerText }
        if nowPlaying.isPlaying { return nowPlaying.track.title }
        return "iOS 27"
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
        isIslandExpanded = false
        isLocked = true
        Haptics.impact(.light, enabled: hapticsEnabled)
    }

    // MARK: Apps

    func open(_ app: NewOSAppID) {
        guard app != .none else { return }
        isLocked = false
        isControlCenterOpen = false
        isIslandExpanded = false
        withAnimation(NewOSTheme.appOpen) {
            activeApp = app
        }
        Haptics.impact(.light, enabled: hapticsEnabled)
    }

    func goHome() {
        withAnimation(NewOSTheme.appClose) {
            activeApp = .none
        }
        Haptics.selection(enabled: hapticsEnabled)
    }

    // MARK: Control Center

    func setControlCenter(_ open: Bool) {
        withAnimation(NewOSTheme.panel) {
            isControlCenterOpen = open
            if open { isIslandExpanded = false }
        }
        Haptics.impact(.light, enabled: hapticsEnabled)
    }

    // MARK: Siri

    func activateSiri() {
        withAnimation(NewOSTheme.panel) {
            isSiriActive = true
            isControlCenterOpen = false
            isIslandExpanded = false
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
        wallpapersAreChanging = true
        withAnimation(NewOSTheme.panel) {
            wallpaperIndex = ((index % WallpaperStyle.all.count) + WallpaperStyle.all.count) % WallpaperStyle.all.count
        }
        wallpapersAreChanging = false
    }

    func setGlassIntensity(_ value: Double) {
        glassIntensity = max(0.5, min(1.5, value))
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

    func toggleWiFi() {
        wifiEnabled.toggle()
        Haptics.selection(enabled: hapticsEnabled)
    }

    func toggleBluetooth() {
        bluetoothEnabled.toggle()
        Haptics.selection(enabled: hapticsEnabled)
    }

    func toggleAirplaneMode() {
        airplaneMode.toggle()
        if airplaneMode {
            wifiEnabled = false
            bluetoothEnabled = false
        } else {
            wifiEnabled = true
            bluetoothEnabled = true
        }
        Haptics.impact(.medium, enabled: hapticsEnabled)
    }

    func toggleScreenMirroring() {
        screenMirroring.toggle()
        Haptics.selection(enabled: hapticsEnabled)
    }

    func toggleFlashlight() {
        isFlashlightOn.toggle()
        Haptics.impact(.light, enabled: hapticsEnabled)
    }

    // MARK: Music

    func togglePlayback() {
        nowPlaying.isPlaying.toggle()
        Haptics.impact(.light, enabled: hapticsEnabled)
    }

    func nextTrack() {
        let nextIndex = (nowPlaying.track.id + 1) % tracks.count
        nowPlaying = NowPlayingItem(track: tracks[nextIndex], isPlaying: nowPlaying.isPlaying, progress: 0)
    }

    func previousTrack() {
        if nowPlaying.progress > 0.05 {
            nowPlaying.progress = 0
            return
        }
        let prevIndex = (nowPlaying.track.id - 1 + tracks.count) % tracks.count
        nowPlaying = NowPlayingItem(track: tracks[prevIndex], isPlaying: nowPlaying.isPlaying, progress: 0)
    }

    // MARK: Timer

    func startTimer(minutes: Int) {
        timerRemaining = max(1, minutes) * 60
        timerIsRunning = true
        Haptics.impact(.medium, enabled: hapticsEnabled)
    }

    func stopTimer() {
        timerIsRunning = false
        timerRemaining = 0
    }

    // MARK: Notifications

    func dismiss(_ notification: OSNotification) {
        withAnimation(NewOSTheme.panel) {
            notifications.removeAll { $0.id == notification.id }
        }
        Haptics.selection(enabled: hapticsEnabled)
    }

    func clearNotifications() {
        withAnimation(NewOSTheme.panel) {
            notifications.removeAll()
        }
    }

    // MARK: Dynamic Island

    func toggleIsland() {
        withAnimation(NewOSTheme.springy) {
            isIslandExpanded.toggle()
        }
        Haptics.selection(enabled: hapticsEnabled)
    }

    // MARK: Home Screen editing

    func removeFromDock(_ app: NewOSAppID) {
        withAnimation(NewOSTheme.springy) {
            dockApps.removeAll { $0 == app }
        }
    }

    func addToDock(_ app: NewOSAppID) {
        guard app != .none, !dockApps.contains(app) else { return }
        withAnimation(NewOSTheme.springy) {
            dockApps.append(app)
        }
    }

    // MARK: Assistant

    /// Runs one command from the offline assistant.
    @discardableResult
    func apply(_ action: AssistantAction) -> String {
        switch action {
        case .openApp(let app):
            open(app)
            return "Opening \(app.title)."
        case .goHome:
            goHome()
            return "Back to the Home Screen."
        case .lock:
            lock()
            return "Locked."
        case .unlock:
            unlock()
            return "Unlocked."
        case .setDarkMode(let on):
            withAnimation(NewOSTheme.panel) { isDarkMode = on }
            return on ? "Dark appearance on." : "Light appearance on."
        case .nextWallpaper:
            nextWallpaper()
            return "Wallpaper changed to \(wallpaperStyle.name)."
        case .setWallpaper(let index):
            setWallpaper(index)
            return "Wallpaper changed to \(wallpaperStyle.name)."
        case .setWiFi(let on):
            wifiEnabled = on
            return on ? "Wi-Fi on." : "Wi-Fi off."
        case .setBluetooth(let on):
            bluetoothEnabled = on
            return on ? "Bluetooth on." : "Bluetooth off."
        case .setAirplaneMode(let on):
            if airplaneMode != on { toggleAirplaneMode() }
            return on ? "Airplane Mode on." : "Airplane Mode off."
        case .setBrightness(let value):
            withAnimation(.easeOut(duration: 0.2)) { brightness = max(0, min(1, value)) }
            return "Brightness at \(Int(brightness * 100)) percent."
        case .setVolume(let value):
            volume = max(0, min(1, value))
            return "Volume at \(Int(volume * 100)) percent."
        case .setGlassIntensity(let value):
            setGlassIntensity(value)
            return "Glass intensity at \(String(format: "%.1f", glassIntensity))."
        case .setControlCenter(let open):
            setControlCenter(open)
            return open ? "Control Center open." : "Control Center closed."
        case .startTimer(let minutes):
            startTimer(minutes: minutes)
            return "Timer set for \(minutes) minute\(minutes == 1 ? "" : "s")."
        case .stopTimer:
            stopTimer()
            return "Timer stopped."
        case .setMusicPlaying(let playing):
            if nowPlaying.isPlaying != playing {
                togglePlayback()
            }
            return playing ? "Playing \(nowPlaying.track.title)." : "Paused."
        case .closeSiri:
            deactivateSiri()
            return "Goodbye."
        }
    }

    // MARK: Internals

    private var wallpapersAreChanging = false

    private func tick(_ date: Date) {
        currentDate = date

        let realBattery = UIDevice.current.batteryLevel
        if realBattery >= 0 {
            batteryLevel = Double(realBattery)
        }

        if nowPlaying.isPlaying {
            let step = 1.0 / max(nowPlaying.track.duration, 1)
            let next = nowPlaying.progress + step
            if next >= 1 {
                let nextIndex = (nowPlaying.track.id + 1) % tracks.count
                nowPlaying = NowPlayingItem(track: tracks[nextIndex], isPlaying: true, progress: 0)
            } else {
                nowPlaying.progress = next
            }
        }

        if timerIsRunning {
            if timerRemaining > 0 {
                timerRemaining -= 1
            } else {
                timerIsRunning = false
                notifications.insert(
                    OSNotification(appName: "Clock",
                                   title: "Timer finished",
                                   message: "Your NewOS timer is done.",
                                   symbolName: "alarm.fill",
                                   accent: Color(red: 1.00, green: 0.45, blue: 0.30),
                                   minutesAgo: 0),
                    at: 0
                )
                Haptics.notify(.success, enabled: hapticsEnabled)
            }
        }
    }

    static func timeText(seconds: Double) -> String {
        let total = max(0, Int(seconds.rounded()))
        return String(format: "%d:%02d", total / 60, total % 60)
    }
}
