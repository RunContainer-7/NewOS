import SwiftUI

/// Composes the whole simulated OS: wallpaper, lock screen, Home Screen,
/// apps, Control Center, Siri, plus the system gestures.
struct RootView: View {
    @EnvironmentObject private var os: NewOSState

    var body: some View {
        ZStack {
            // Wallpaper sits under everything and animates on its own.
            MeshWallpaperView(style: os.wallpaperStyle)
                .id(os.wallpaperStyle.id)

            // Lock screen, Home Screen or an open app.
            contentLayer

            // A screen-wide dim driven by the brightness slider.
            Color.black
                .opacity(os.dimmingOpacity)
                .ignoresSafeArea()
                .allowsHitTesting(false)

            // Gesture hot zones for the system gestures.
            cornerSwipeZone
            homeIndicator

            if os.isControlCenterOpen {
                ControlCenterView()
                    .transition(.move(edge: .top).combined(with: .opacity))
                    .zIndex(3)
            }

            if os.isSiriActive {
                SiriAIOverlayView()
                    .transition(.opacity)
                    .zIndex(4)
            }
        }
        .environment(\.glassDarkMode, os.isDarkMode)
        .environment(\.glassIntensity, os.glassIntensity)
        .preferredColorScheme(os.isDarkMode ? .dark : .light)
        .edgesIgnoringSafeArea(.all)
    }

    // MARK: Layers

    @ViewBuilder
    private var contentLayer: some View {
        ZStack {
            if os.isLocked {
                LockScreenView()
                    .transition(.opacity)
            } else if os.hasOpenApp {
                appLayer
                    .transition(.scale(scale: 0.84).combined(with: .opacity))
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
        case .none:
            HomeScreenView()
        }
    }

    // MARK: Swipe down from the top-right corner opens Control Center.

    @ViewBuilder
    private var cornerSwipeZone: some View {
        if !os.isLocked && !os.isSiriActive && !os.isControlCenterOpen {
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

    // MARK: Home indicator

    @ViewBuilder
    private var homeIndicator: some View {
        if !os.isLocked {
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

/// The floating bar at the bottom of the screen.
/// Swipe up to leave an app. Long press to talk to the assistant.
struct HomeIndicatorBar: View {
    @EnvironmentObject private var os: NewOSState
    @Environment(\.glassDarkMode) private var darkMode

    @State private var lift: CGFloat = 0
    @State private var pressed = false

    var body: some View {
        VStack(spacing: 0) {
            Capsule()
                .fill(Color.white.opacity(darkMode ? 0.92 : 0.75))
                .frame(width: 134 + max(0, -lift) * 0.25, height: 5)
                .shadow(color: Color.black.opacity(0.35), radius: 4, y: 1)
                .offset(y: lift)
                .gesture(
                    DragGesture(minimumDistance: 6)
                        .onChanged { value in
                            lift = min(0, value.translation.height)
                        }
                        .onEnded { value in
                            let travelled = value.translation.height
                            withAnimation(NewOSTheme.springy) { lift = 0 }
                            if travelled < -34 {
                                if os.hasOpenApp {
                                    os.goHome()
                                } else if os.isControlCenterOpen {
                                    os.setControlCenter(false)
                                }
                            }
                        }
                )
                .onLongPressGesture(minimumDuration: 0.45) {
                    os.activateSiri()
                }
                .padding(.bottom, 9)
                .padding(.top, 16)
                .padding(.horizontal, 120)
                .contentShape(Rectangle())
        }
        .frame(maxWidth: .infinity)
    }
}
