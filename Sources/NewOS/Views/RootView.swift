import SwiftUI

/// Composes the whole simulated OS: wallpaper, lock screen, Home Screen,
/// apps, Control Center, the app switcher, Siri, plus the system chrome.
struct RootView: View {
    @EnvironmentObject private var os: NewOSState
    @StateObject private var musicStore = MusicStore()

    var body: some View {
        ZStack {
            MeshWallpaperView(style: os.wallpaperStyle)
                .id(os.wallpaperStyle.id)

            contentLayer

            cornerSwipeZone
            chrome
            homeIndicator

            if os.isControlCenterOpen {
                ControlCenterView()
                    .zIndex(3)
            }

            if os.isAppSwitcherOpen {
                AppSwitcherView()
                    .transition(.opacity)
                    .zIndex(3)
            }

            if os.isSiriActive {
                SiriAIOverlayView()
                    .transition(.opacity)
                    .zIndex(4)
            }
        }
        .environmentObject(musicStore)
        .environment(\.glassDarkMode, os.isDarkMode)
        .environment(\.glassIntensity, os.glassIntensity)
        .environment(\.glassTint, os.glassTint)
        .preferredColorScheme(os.isDarkMode ? .dark : .light)
        .edgesIgnoringSafeArea(.all)
        .onAppear { SmokeTour.startIfNeeded(os) }
        .modifier(SystemBottomEdgeDeferral())
    }

    /// Hide the real home indicator and give the app the first bottom swipe on
/// iOS 16 and later. The simulated home bar then owns the gesture, so the
/// phone's SpringBoard gesture does not fight it. iOS 15 keeps the system bar.
private struct SystemBottomEdgeDeferral: ViewModifier {
    @ViewBuilder
    func body(content: Content) -> some View {
        if #available(iOS 16.0, *) {
            content
                .defersSystemGestures(on: .bottom)
                .persistentSystemOverlays(.hidden)
        } else {
            content
        }
    }
}

// MARK: - Layers

    @ViewBuilder
    private var contentLayer: some View {
        ZStack {
            if os.isLocked {
                LockScreenView()
                    .transition(.opacity)
            } else if os.hasOpenApp {
                // The switcher shows its own snapshots. Hide the live app so its
                // text cannot ghost through the switcher backdrop.
                appLayer
                    .opacity(os.isAppSwitcherOpen ? 0 : 1)
                    .allowsHitTesting(!os.isAppSwitcherOpen)
                    .accessibilityHidden(os.isAppSwitcherOpen)
                    .transition(.scale(scale: 0.9).combined(with: .opacity))
            } else {
                HomeScreenView()
                    .transition(.opacity)
            }
        }
        .animation(NewOSTheme.appOpen, value: os.activeApp)
        .animation(NewOSTheme.panel, value: os.isLocked)
    }

    @ViewBuilder
    private var appLayer: some View {
        switch os.activeApp {
        case .phone:
            PhoneAppView()
        case .messages:
            MessagesAppView()
        case .mail:
            MailAppView()
        case .facetime:
            FaceTimeAppView()
        case .appleIntelligence:
            AppleIntelligenceAppView()
        case .settings:
            SettingsAppView()
        case .safari:
            BrowserAppView()
        case .notes:
            NotesAppView()
        case .calculator:
            CalculatorAppView()
        case .terminal:
            TerminalAppView()
        case .camera:
            CameraAppView()
        case .photos:
            PhotosAppView()
        case .contacts:
            ContactsAppView()
        case .calendar:
            CalendarAppView()
        case .music:
            MusicAppView()
        case .shortcuts:
            ShortcutsAppView()
        case .clock:
            ClockAppView()
        case .reminders:
            RemindersAppView()
        case .voiceMemos:
            VoiceMemosAppView()
        case .files:
            FilesAppView()
        case .maps:
            MapsAppView()
        case .weather:
            WeatherAppView()
        case .health:
            HealthAppView()
        case .compass:
            CompassAppView()
        case .stocks:
            StocksAppView()
        case .none:
            HomeScreenView()
        }
    }

    // MARK: - System chrome

    /// The status bar and the Dynamic Island.
    private var chrome: some View {
        ZStack(alignment: .top) {
            VStack(spacing: 0) {
                IOSStatusBar(tint: statusBarTint, showTime: !os.isLocked)
                    .padding(.top, 8)
                Spacer(minLength: 0)
            }

            IOSDynamicIsland()
                .padding(.top, 10)
        }
        .opacity(os.isControlCenterOpen || os.isSiriActive || os.isAppSwitcherOpen ? 0 : 1)
        .allowsHitTesting(!os.isControlCenterOpen && !os.isSiriActive && !os.isAppSwitcherOpen)
        .zIndex(2)
    }

    /// White ink on the wallpaper and on dark apps, black ink on the light
    /// Settings page so the time stays readable.
    private var statusBarTint: Color {
        if os.activeApp == .settings && !os.isDarkMode { return .black }
        return .white
    }

    // MARK: - Swipe down from the top-right corner opens Control Center.

    @ViewBuilder
    private var cornerSwipeZone: some View {
        if !os.isLocked && !os.isSiriActive && !os.isControlCenterOpen && !os.isAppSwitcherOpen {
            VStack {
                HStack {
                    Spacer()
                    CornerSwipeCatcher {
                        os.setControlCenter(true)
                    }
                    .frame(width: 96, height: 132)
                }
                Spacer()
            }
            .ignoresSafeArea()
        }
    }

    // MARK: - Home indicator

    @ViewBuilder
    private var homeIndicator: some View {
        if !os.isControlCenterOpen && !os.isSiriActive && !os.isAppSwitcherOpen {
            VStack {
                Spacer()
                HomeIndicatorBar()
            }
            .ignoresSafeArea(.container, edges: .bottom)
            .zIndex(2)
        }
    }
}

// MARK: - Corner swipe catcher

/// A transparent strip in the top-right corner. A short downward drag
/// opens Control Center, like the real OS.
struct CornerSwipeCatcher: View {
    var onPull: () -> Void

    @State private var pulled: CGFloat = 0

    var body: some View {
        Color.white.opacity(0.001)
            .contentShape(Rectangle())
            .overlay(
                Capsule()
                    .fill(Color.white.opacity(pulled > 6 ? 0.28 : 0))
                    .frame(width: 54, height: 5)
                    .padding(.top, 42),
                alignment: .top
            )
            .gesture(
                DragGesture(minimumDistance: 4)
                    .onChanged { value in
                        pulled = max(0, value.translation.height)
                    }
                    .onEnded { value in
                        let shouldOpen = value.translation.height > 34 || value.predictedEndTranslation.height > 60
                        pulled = 0
                        if shouldOpen { onPull() }
                    }
            )
    }
}

// MARK: - Home indicator

/// The bar at the bottom of the screen.
/// Swipe up to unlock, leave an app or close Control Center.
/// Swipe up and hold to open the app switcher.
/// Long press to talk to the assistant.
struct HomeIndicatorBar: View {
    @EnvironmentObject private var os: NewOSState
    @Environment(\.glassDarkMode) private var darkMode

    @State private var lift: CGFloat = 0
    @State private var holdTask: DispatchWorkItem?
    @State private var openedSwitcher = false

    var body: some View {
        VStack(spacing: 0) {
            Capsule()
                .fill(Color.white.opacity(darkMode ? 0.92 : 0.75))
                .frame(width: 134 + max(0, -lift) * 0.25, height: 5)
                .shadow(color: Color.black.opacity(0.22), radius: 2, y: 0.5)
                .offset(y: lift)
                .gesture(
                    DragGesture(minimumDistance: 3)
                        .onChanged { value in
                            lift = min(0, value.translation.height)
                            if value.translation.height < -28, holdTask == nil, !os.isLocked {
                                scheduleSwitcher()
                            }
                        }
                        .onEnded { value in
                            holdTask?.cancel()
                            holdTask = nil
                            let travelled = value.translation.height
                            withAnimation(NewOSTheme.springy) { lift = 0 }
                            if openedSwitcher {
                                openedSwitcher = false
                                return
                            }
                            if travelled < -18 {
                                if os.isLocked {
                                    os.unlock()
                                } else if os.hasOpenApp {
                                    os.goHome()
                                }
                            }
                        }
                )
                .onLongPressGesture(minimumDuration: 0.45) {
                    if !os.isLocked && !os.isControlCenterOpen {
                        os.activateSiri()
                    }
                }
                .padding(.bottom, 9)
                .padding(.top, 16)
                .padding(.horizontal, 120)
                .contentShape(Rectangle())
        }
        .frame(maxWidth: .infinity)
    }

    /// Swipe up and hold: iOS opens the app switcher after a short moment.
    private func scheduleSwitcher() {
        let task = DispatchWorkItem {
            guard !os.isLocked else { return }
            openedSwitcher = true
            os.setAppSwitcher(true)
        }
        holdTask = task
        DispatchQueue.main.asyncAfter(deadline: .now() + 0.38, execute: task)
    }
}
