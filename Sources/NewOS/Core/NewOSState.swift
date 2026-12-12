import Foundation
import SwiftUI
import Combine

// MARK: - Apps

/// Every app that NewOS can show. `.none` means "no app is open".
enum NewOSAppID: String, CaseIterable, Identifiable {
    case none
    case phone
    case messages
    case mail
    case facetime
    case appleIntelligence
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
    case weather
    case health
    case compass
    case stocks

    var id: String { rawValue }

    /// Apps shown in the Home Screen grid, in this order.
    static let library: [NewOSAppID] = [.phone, .messages, .mail, .facetime,
                                        .contacts, .calendar, .notes, .reminders,
                                        .weather, .maps, .health, .stocks,
                                        .compass, .clock, .calculator, .files,
                                        .voiceMemos, .shortcuts, .terminal,
                                        .appleIntelligence, .settings]

    /// Apps shown in the floating dock by default.
    static let defaultDock: [NewOSAppID] = [.safari, .photos, .camera, .music]

    /// The App Library shows every app, including the dock apps.
    static var allApps: [NewOSAppID] {
        var seen = Set<String>()
        return (library + defaultDock).filter { app in
            guard !seen.contains(app.rawValue) else { return false }
            seen.insert(app.rawValue)
            return true
        }
    }

    var title: String {
        switch self {
        case .none: return "Home"
        case .phone: return "Phone"
        case .messages: return "Messages"
        case .mail: return "Mail"
        case .facetime: return "FaceTime"
        case .appleIntelligence: return "Apple Intelligence"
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
        case .weather: return "Weather"
        case .health: return "Health"
        case .compass: return "Compass"
        case .stocks: return "Stocks"
        }
    }

    /// Short title for the Home Screen and the App Library.
    var shortTitle: String {
        self == .appleIntelligence ? "Intelligence" : title
    }

    /// SF Symbols that exist on iOS 15.
    var symbolName: String {
        switch self {
        case .none: return "house.fill"
        case .phone: return "phone.fill"
        case .messages: return "message.fill"
        case .mail: return "envelope.fill"
        case .facetime: return "video.fill"
        case .appleIntelligence: return "sparkles"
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
        case .weather: return "cloud.sun.fill"
        case .health: return "heart.fill"
        case .compass: return "location.north.line.fill"
        case .stocks: return "chart.line.uptrend.xyaxis"
        }
    }

    /// Icon gradient, from top to bottom.
    var gradient: [Color] {
        switch self {
        case .none:
            return [Color(white: 0.35), Color(white: 0.15)]
        case .phone:
            return [Color(red: 0.36, green: 0.86, blue: 0.36), Color(red: 0.10, green: 0.66, blue: 0.22)]
        case .messages:
            return [Color(red: 0.38, green: 0.90, blue: 0.38), Color(red: 0.12, green: 0.68, blue: 0.24)]
        case .mail:
            return [Color(red: 0.32, green: 0.66, blue: 1.00), Color(red: 0.06, green: 0.36, blue: 0.94)]
        case .facetime:
            return [Color(red: 0.34, green: 0.86, blue: 0.42), Color(red: 0.08, green: 0.62, blue: 0.28)]
        case .appleIntelligence:
            return [Color(white: 0.10), Color(white: 0.02)]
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
        case .weather:
            return [Color(red: 0.24, green: 0.60, blue: 0.98), Color(red: 0.06, green: 0.26, blue: 0.72)]
        case .health:
            return [Color(white: 0.99), Color(red: 0.98, green: 0.86, blue: 0.90)]
        case .compass:
            return [Color(white: 0.22), Color(white: 0.04)]
        case .stocks:
            return [Color(white: 0.12), Color.black]
        }
    }

    var accentColor: Color {
        switch self {
        case .phone: return Color(red: 0.20, green: 0.80, blue: 0.30)
        case .messages: return Color(red: 0.20, green: 0.82, blue: 0.32)
        case .mail: return Color(red: 0.20, green: 0.52, blue: 1.00)
        case .facetime: return Color(red: 0.20, green: 0.80, blue: 0.36)
        case .appleIntelligence: return Color(red: 0.62, green: 0.60, blue: 1.00)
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
        case .weather: return Color(red: 1.00, green: 0.72, blue: 0.25)
        case .health: return Color(red: 0.98, green: 0.24, blue: 0.42)
        case .compass: return Color(red: 0.92, green: 0.26, blue: 0.24)
        case .stocks: return Color(red: 0.30, green: 0.85, blue: 0.52)
        case .none: return .white
        }
    }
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
    case setBrightness(Double)
    case setGlassIntensity(Double)
    case setControlCenter(Bool)
    case startTimer(Int)
    case stopTimer
    case closeSiri
}

// MARK: - OS state

/// The facade for the simulated OS. The work lives in focused stores:
/// `SystemState`, `TimerState`, `NotificationState` and `DockState`.
final class NewOSState: ObservableObject {
    let system = SystemState()
    let clock = ClockState()
    let timer = TimerState()
    let notificationState = NotificationState()
    let dock = DockState()

    private var cancellables: Set<AnyCancellable> = []

    init() {
        timer.onFinish = { [weak self] in
            guard let self = self else { return }
            Haptics.notify(.success, enabled: self.system.hapticsEnabled)
            self.notificationState.addTimerFinished()
        }

        Publishers.Merge4(system.objectWillChange,
                          timer.objectWillChange,
                          notificationState.objectWillChange,
                          dock.objectWillChange)
            .sink { [weak self] _ in
                self?.objectWillChange.send()
            }
            .store(in: &cancellables)
    }

    // MARK: Forwarded state

    var isLocked: Bool {
        get { system.isLocked }
        set { system.isLocked = newValue }
    }

    var isControlCenterOpen: Bool {
        get { system.isControlCenterOpen }
        set { system.isControlCenterOpen = newValue }
    }

    var isSiriActive: Bool {
        get { system.isSiriActive }
        set { system.isSiriActive = newValue }
    }

    var isAppSwitcherOpen: Bool {
        get { system.isAppSwitcherOpen }
        set { system.isAppSwitcherOpen = newValue }
    }

    var recents: [NewOSAppID] { system.recents }

    var activeApp: NewOSAppID {
        get { system.activeApp }
        set { system.activeApp = newValue }
    }

    var wallpaperIndex: Int {
        get { system.wallpaperIndex }
        set { system.wallpaperIndex = newValue }
    }

    var brightness: Double {
        get { system.brightness }
        set { system.brightness = newValue }
    }

    var glassIntensity: Double {
        get { system.glassIntensity }
        set { system.glassIntensity = newValue }
    }

    var glassTint: Double {
        get { system.glassTint }
        set { system.glassTint = newValue }
    }

    var isDarkMode: Bool {
        get { system.isDarkMode }
        set { system.isDarkMode = newValue }
    }

    var isFlashlightOn: Bool {
        get { system.isFlashlightOn }
        set { system.isFlashlightOn = newValue }
    }

    var isIslandExpanded: Bool {
        get { system.isIslandExpanded }
        set { system.isIslandExpanded = newValue }
    }

    var clockWeightIndex: Int {
        get { system.clockWeightIndex }
        set { system.clockWeightIndex = newValue }
    }

    var smallLockClock: Bool {
        get { system.smallLockClock }
        set { system.smallLockClock = newValue }
    }

    var appleIntelligence: Bool {
        get { system.appleIntelligence }
        set { system.appleIntelligence = newValue }
    }

    var assistantStatus: String {
        get { system.assistantStatus }
        set { system.assistantStatus = newValue }
    }

    var hapticsEnabled: Bool {
        get { system.hapticsEnabled }
        set { system.hapticsEnabled = newValue }
    }

    var dockApps: [NewOSAppID] {
        get { dock.apps }
        set { dock.apps = newValue }
    }

    var batteryLevel: Double { system.batteryLevel }
    var hasBatteryReading: Bool { system.hasBatteryReading }
    var unlockCount: Int { system.unlockCount }
    var notifications: [OSNotification] { notificationState.items }
    var timerRemaining: Int { timer.remaining }
    var timerIsRunning: Bool { timer.isRunning }
    var timerText: String { timer.text }

    var wallpaperStyle: WallpaperStyle { system.wallpaperStyle }
    var hasOpenApp: Bool { system.hasOpenApp }
    var clockWeight: Font.Weight { system.clockWeight }
    var clockWeightName: String { system.clockWeightName }

    // MARK: Forwarded actions

    func unlock() { system.unlock() }
    func lock() { system.lock() }
    func open(_ app: NewOSAppID) { system.open(app) }
    func goHome() { system.goHome() }
    func closeRecent(_ app: NewOSAppID) { system.closeRecent(app) }
    func setAppSwitcher(_ open: Bool) { system.setAppSwitcher(open) }
    func setControlCenter(_ open: Bool) { system.setControlCenter(open) }
    func activateSiri() { system.activateSiri() }
    func deactivateSiri() { system.deactivateSiri() }
    func nextWallpaper() { system.nextWallpaper() }
    func setWallpaper(_ index: Int) { system.setWallpaper(index) }
    func setGlassIntensity(_ value: Double) { system.setGlassIntensity(value) }
    func setGlassTint(_ value: Double) { system.setGlassTint(value) }
    func cycleClockWeight() { system.cycleClockWeight() }
    func toggleDarkMode() { system.toggleDarkMode() }
    func toggleFlashlight() { system.toggleFlashlight() }
    func toggleIsland() { system.toggleIsland() }

    func startTimer(minutes: Int) { timer.start(minutes: minutes) }
    func stopTimer() { timer.stop() }

    func dismiss(_ notification: OSNotification) { notificationState.dismiss(notification) }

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
        case .setBrightness(let value):
            withAnimation(.easeOut(duration: 0.2)) { brightness = max(0, min(1, value)) }
            return "Brightness at \(Int(brightness * 100)) percent."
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
        case .closeSiri:
            deactivateSiri()
            return "Goodbye."
        }
    }

    static func timeText(seconds: Double) -> String {
        let total = max(0, Int(seconds.rounded()))
        return String(format: "%d:%02d", total / 60, total % 60)
    }
}
