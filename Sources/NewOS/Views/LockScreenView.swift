import SwiftUI

/// The Lock Screen in the iOS 26/27 style: a large glass clock, glass widgets,
/// frosted notifications and glass quick buttons.
struct LockScreenView: View {
    @EnvironmentObject private var os: NewOSState
    @EnvironmentObject private var clock: ClockState
    @EnvironmentObject private var music: MusicStore

    @State private var drag: CGFloat = 0
    @State private var showWeightHint = false

    private var dateText: String {
        let formatter = DateFormatter()
        formatter.dateFormat = "EEEE, d MMMM"
        return formatter.string(from: clock.now)
    }

    private var timeText: String {
        TimeFormat.clock(clock.now)
    }

    var body: some View {
        GeometryReader { _ in
            VStack(spacing: 0) {
                Color.clear.frame(height: 64)

                Image(systemName: "lock.fill")
                    .font(.system(size: 15, weight: .semibold))
                    .foregroundColor(Color.white.opacity(0.72))

                if os.smallLockClock {
                    compactClock
                        .padding(.top, 4)
                } else {
                    Text(dateText)
                        .font(.system(size: 17, weight: .semibold))
                        .foregroundColor(Color.white.opacity(0.92))
                        .padding(.top, 5)

                    bigClock
                }

                widgets
                    .padding(.top, 14)
                    .padding(.horizontal, 2)

                notifications
                    .padding(.top, 24)

                Spacer(minLength: 12)

                quickButtons
                    .padding(.horizontal, 32)

                Color.clear.frame(height: 40)
            }
            .padding(.horizontal, 18)
            .frame(maxWidth: .infinity, maxHeight: .infinity)
            .offset(y: max(-30, min(0, drag)))
        }
        .contentShape(Rectangle())
        .gesture(
            DragGesture(minimumDistance: 10)
                .onChanged { value in
                    drag = min(0, value.translation.height)
                }
                .onEnded { value in
                    let shouldUnlock = value.translation.height < -50 || value.predictedEndTranslation.height < -90
                    withAnimation(NewOSTheme.panel) { drag = 0 }
                    if shouldUnlock { os.unlock() }
                }
        )
    }

    // MARK: - Clock

    private var bigClock: some View {
        VStack(spacing: 2) {
            Text(timeText)
                .font(.system(size: 94, weight: os.clockWeight, design: .rounded))
                .kerning(-1)
                .minimumScaleFactor(0.55)
                .lineLimit(1)
                .foregroundStyle(
                    LinearGradient(
                        colors: [Color.white.opacity(0.99), Color.white.opacity(0.84)],
                        startPoint: .top,
                        endPoint: .bottom
                    )
                )
                .shadow(color: Color.black.opacity(0.28), radius: 14, y: 5)
                .onLongPressGesture(minimumDuration: 0.45) {
                    os.cycleClockWeight()
                    Haptics.impact(.light, enabled: os.hapticsEnabled)
                    withAnimation(NewOSTheme.panel) { showWeightHint = true }
                    DispatchQueue.main.asyncAfter(deadline: .now() + 1.2) {
                        withAnimation(.easeOut(duration: 0.3)) { showWeightHint = false }
                    }
                }

            if showWeightHint {
                Text("Clock weight: \(os.clockWeightName)")
                    .font(.system(size: 11, weight: .medium))
                    .foregroundColor(.white.opacity(0.85))
                    .padding(.horizontal, 10)
                    .padding(.vertical, 5)
                    .background(Capsule().fill(Color.white.opacity(0.18)))
                    .transition(.opacity)
            }
        }
        .padding(.top, 2)
    }

    // MARK: - Compact clock (iOS 27)

    /// iOS 27 can move the time next to the date, under the Dynamic Island.
    private var compactClock: some View {
        HStack(spacing: 9) {
            Text(dateText)
                .font(.system(size: 15, weight: .semibold))
                .foregroundColor(Color.white.opacity(0.92))

            Circle()
                .fill(Color.white.opacity(0.45))
                .frame(width: 3, height: 3)

            Text(timeText)
                .font(.system(size: 22, weight: .semibold).monospacedDigit())
                .foregroundColor(.white)
        }
        .padding(.horizontal, 14)
        .padding(.vertical, 6)
        .background(
            Capsule()
                .fill(.ultraThinMaterial)
                .environment(\.colorScheme, .dark)
                .opacity(0.55)
        )
    }

    // MARK: - Widgets

    private var widgets: some View {
        HStack(spacing: 8) {
            widgetChip {
                HStack(spacing: 7) {
                    batteryRing
                    VStack(alignment: .leading, spacing: 0) {
                        Text(os.hasBatteryReading ? "\(Int(os.batteryLevel * 100))%" : "—")
                            .font(.system(size: 15, weight: .semibold))
                        Text(DeviceInfo.isCharging ? "Charging" : "Battery")
                            .font(.system(size: 10))
                            .foregroundColor(.white.opacity(0.6))
                    }
                    Spacer(minLength: 0)
                }
            }

            if music.hasItem {
                widgetChip {
                    HStack(spacing: 7) {
                        Image(systemName: music.isPlaying ? "waveform" : "music.note")
                            .font(.system(size: 15, weight: .semibold))
                        Text(music.title)
                            .font(.system(size: 12, weight: .medium))
                            .lineLimit(1)
                        Spacer(minLength: 0)
                    }
                }
            }
        }
        .frame(maxWidth: .infinity)
    }

    private var batteryRing: some View {
        ZStack {
            Circle()
                .stroke(Color.white.opacity(0.25), lineWidth: 2.5)
            Circle()
                .trim(from: 0, to: CGFloat(os.hasBatteryReading ? max(0.02, min(1, os.batteryLevel)) : 0.02))
                .stroke(DeviceInfo.isCharging ? Color.green : Color.white,
                        style: StrokeStyle(lineWidth: 2.5, lineCap: .round))
                .rotationEffect(.degrees(-90))
        }
        .frame(width: 17, height: 17)
    }

    private func widgetChip<Content: View>(@ViewBuilder content: () -> Content) -> some View {
        content()
            .foregroundColor(.white)
            .padding(.horizontal, 10)
            .frame(maxWidth: .infinity)
            .frame(height: 38)
            .background(
                RoundedRectangle(cornerRadius: 18, style: .continuous)
                    .fill(.ultraThinMaterial)
                    .environment(\.colorScheme, .dark)
                    .opacity(0.85)
            )
            .overlay(
                RoundedRectangle(cornerRadius: 18, style: .continuous)
                    .strokeBorder(Color.white.opacity(0.10), lineWidth: 0.5)
            )
    }

    // MARK: - Notifications

    private var notifications: some View {
        VStack(spacing: 8) {
            ForEach(os.notifications.prefix(3)) { notification in
                LockNotificationCard(notification: notification) {
                    os.dismiss(notification)
                }
            }
        }
    }

    // MARK: - Quick buttons

    private var quickButtons: some View {
        HStack {
            Button {
                os.toggleFlashlight()
                Torch.set(os.isFlashlightOn)
            } label: {
                Image(systemName: "flashlight.off.fill")
                    .font(.system(size: 18, weight: .medium))
                    .foregroundColor(.white)
                    .frame(width: 46, height: 46)
                    .background(
                        Circle()
                            .fill(.ultraThinMaterial)
                            .environment(\.colorScheme, .dark)
                            .opacity(0.9)
                    )
            }
            .buttonStyle(IconButtonStyle())

            Spacer()

            Button {
                os.open(.camera)
            } label: {
                Image(systemName: "camera.fill")
                    .font(.system(size: 18, weight: .medium))
                    .foregroundColor(.white)
                    .frame(width: 46, height: 46)
                    .background(
                        Circle()
                            .fill(.ultraThinMaterial)
                            .environment(\.colorScheme, .dark)
                            .opacity(0.9)
                    )
            }
            .buttonStyle(IconButtonStyle())
        }
    }
}

// MARK: - Notification card

/// A frosted notification, like iOS 26 Liquid Glass notifications.
struct LockNotificationCard: View {
    let notification: OSNotification
    var onDismiss: () -> Void

    @State private var offset: CGFloat = 0

    var body: some View {
        HStack(alignment: .top, spacing: 10) {
            RoundedRectangle(cornerRadius: 9, style: .continuous)
                .fill(
                    LinearGradient(colors: [notification.accent, notification.accent.opacity(0.62)],
                                   startPoint: .top, endPoint: .bottom)
                )
                .frame(width: 38, height: 38)
                .overlay(
                    Image(systemName: notification.symbolName)
                        .font(.system(size: 18, weight: .semibold))
                        .foregroundColor(.white)
                )

            VStack(alignment: .leading, spacing: 2) {
                HStack(spacing: 6) {
                    Text(notification.appName.uppercased())
                        .font(.system(size: 10, weight: .semibold))
                        .kerning(0.3)
                        .foregroundColor(.white.opacity(0.62))
                    Spacer(minLength: 0)
                    Text(notification.minutesAgo == 0 ? "now" : "\(notification.minutesAgo)m")
                        .font(.system(size: 11))
                        .foregroundColor(.white.opacity(0.5))
                }
                Text(notification.title)
                    .font(.system(size: 13, weight: .semibold))
                    .foregroundColor(.white)
                    .lineLimit(1)
                Text(notification.message)
                    .font(.system(size: 12))
                    .foregroundColor(.white.opacity(0.76))
                    .lineLimit(2)
                    .fixedSize(horizontal: false, vertical: true)
            }
        }
        .padding(12)
        .background(
            RoundedRectangle(cornerRadius: 24, style: .continuous)
                .fill(.ultraThinMaterial)
                .environment(\.colorScheme, .dark)
                .opacity(0.9)
        )
        .overlay(
            RoundedRectangle(cornerRadius: 24, style: .continuous)
                .strokeBorder(Color.white.opacity(0.10), lineWidth: 0.5)
        )
        .offset(x: offset)
        .gesture(
            DragGesture(minimumDistance: 12)
                .onChanged { value in
                    offset = min(0, value.translation.width)
                }
                .onEnded { value in
                    if value.translation.width < -80 {
                        onDismiss()
                    } else {
                        withAnimation(NewOSTheme.springy) { offset = 0 }
                    }
                }
        )
    }
}
