import SwiftUI

/// The NewOS lock screen: depth clock, glass widgets, swipe-away
/// notifications, quick buttons and a springy swipe-up-to-unlock.
struct LockScreenView: View {
    @EnvironmentObject private var os: NewOSState
    @Environment(\.glassDarkMode) private var darkMode

    @State private var dragOffset: CGFloat = 0

    private static let dateFormatter: DateFormatter = {
        let formatter = DateFormatter()
        formatter.dateFormat = "EEEE, MMMM d"
        return formatter
    }()

    private static let timeFormatter: DateFormatter = {
        let formatter = DateFormatter()
        formatter.dateFormat = "HH:mm"
        return formatter
    }()

    var body: some View {
        GeometryReader { geo in
            ZStack {
                Color.white.opacity(0.001)
                    .contentShape(Rectangle())

                VStack(spacing: 0) {
                    header
                        .padding(.top, max(48, geo.safeAreaInsets.top + 14))

                    clock
                        .padding(.top, 6)

                    widgetRow
                        .padding(.top, 18)

                    notifications
                        .padding(.top, 20)

                    Spacer(minLength: 10)

                    quickButtons
                        .padding(.horizontal, 34)

                    unlockHint
                        .padding(.top, 18)
                        .padding(.bottom, max(24, geo.safeAreaInsets.bottom + 14))
                }
                .padding(.horizontal, 20)
                .offset(y: dragOffset)
                .opacity(dragOffset < -260 ? 0.4 : 1)
                .gesture(unlockGesture)
            }
        }
    }

    // MARK: Header

    private var header: some View {
        VStack(spacing: 8) {
            Image(systemName: "lock.fill")
                .font(.system(size: 13, weight: .bold))
                .foregroundColor(.white.opacity(0.92))
                .frame(width: 30, height: 30)
                .liquidGlass(cornerRadius: 15, fillOpacity: 0.25, interactive: false)

            Text(Self.dateFormatter.string(from: os.currentDate))
                .font(.system(size: 15, weight: .semibold))
                .foregroundColor(.white.opacity(0.85))
                .shadow(color: Color.black.opacity(0.25), radius: 6, y: 2)
        }
    }

    // MARK: Clock

    private var clock: some View {
        VStack(spacing: 0) {
            DepthClockText(time: Self.timeFormatter.string(from: os.currentDate),
                           weight: os.clockWeight)
                .minimumScaleFactor(0.6)
                .lineLimit(1)

            Button(action: {
                os.cycleClockWeight()
            }) {
                Text("Font: \(os.clockWeightName) — tap to change")
                    .font(.system(size: 10, weight: .medium))
                    .foregroundColor(.white.opacity(0.55))
                    .padding(.top, 4)
            }
            .buttonStyle(PlainButtonStyle())
        }
        .frame(maxWidth: .infinity)
    }

    // MARK: Widgets

    private var widgetRow: some View {
        HStack(spacing: 10) {
            WeatherWidgetCard()

            BatteryWidgetCard()

            Button(action: { os.activateSiri() }) {
                VStack(alignment: .leading, spacing: 10) {
                    HStack {
                        Image(systemName: "sparkles")
                            .font(.system(size: 13, weight: .semibold))
                        Spacer()
                        AIOrbView(size: 20, isActive: false)
                    }
                    Text("Quick AI")
                        .font(.system(size: 12, weight: .semibold))
                    Text("Ask NewOS")
                        .font(.system(size: 10, weight: .regular))
                        .foregroundColor(NewOSTheme.secondary(darkMode))
                }
                .foregroundColor(NewOSTheme.primary(darkMode))
                .frame(maxWidth: .infinity, alignment: .leading)
                .padding(12)
                .liquidGlass(cornerRadius: 22,
                             tint: Color(red: 0.55, green: 0.55, blue: 1.0),
                             tintOpacity: 0.18,
                             interactive: false)
            }
            .buttonStyle(IconButtonStyle())
        }
    }

    // MARK: Notifications

    private var notifications: some View {
        VStack(spacing: 8) {
            if os.notifications.isEmpty {
                EmptyNotificationsCard()
            } else {
                ForEach(Array(os.notifications.prefix(3))) { notification in
                    LockNotificationCard(notification: notification)
                }

                HStack(spacing: 14) {
                    Text("Swipe a card to dismiss")
                        .font(.system(size: 10, weight: .regular))
                        .foregroundColor(.white.opacity(0.5))
                    Spacer()
                    Button(action: { os.clearNotifications() }) {
                        Text("Clear")
                            .font(.system(size: 11, weight: .semibold))
                            .foregroundColor(.white.opacity(0.85))
                            .padding(.horizontal, 12)
                            .padding(.vertical, 6)
                            .liquidGlass(cornerRadius: 14, interactive: false)
                    }
                    .buttonStyle(IconButtonStyle())
                }
                .padding(.top, 2)
            }
        }
        .frame(maxWidth: .infinity)
    }

    // MARK: Quick buttons

    private var quickButtons: some View {
        HStack {
            GlassCircleButton(symbolName: os.isFlashlightOn ? "flashlight.on.fill" : "flashlight.off.fill",
                              size: 54,
                              isOn: os.isFlashlightOn,
                              activeColor: Color(red: 1.0, green: 0.93, blue: 0.70),
                              caption: nil,
                              action: { os.toggleFlashlight() })

            Spacer()

            GlassCircleButton(symbolName: "camera.fill",
                              size: 54,
                              isOn: false,
                              activeColor: Color(red: 0.4, green: 0.6, blue: 1.0),
                              caption: nil,
                              action: {
                                  os.unlock()
                                  os.open(.camera)
                              })
        }
    }

    // MARK: Unlock hint

    private var unlockHint: some View {
        VStack(spacing: 6) {
            Image(systemName: "chevron.up")
                .font(.system(size: 12, weight: .bold))
                .foregroundColor(.white.opacity(0.75))
            Text("Swipe up to unlock")
                .font(.system(size: 12, weight: .medium))
                .foregroundColor(.white.opacity(0.65))
        }
        .shadow(color: Color.black.opacity(0.3), radius: 8, y: 2)
    }

    // MARK: Gesture

    private var unlockGesture: some Gesture {
        DragGesture(minimumDistance: 12)
            .onChanged { value in
                let height = value.translation.height
                // Only upward travel moves the lock screen, with resistance.
                dragOffset = height < 0 ? height : height * 0.08
            }
            .onEnded { value in
                let travelled = value.translation.height
                let predicted = value.predictedEndTranslation.height
                if travelled < -110 || predicted < -220 {
                    withAnimation(.easeIn(duration: 0.20)) {
                        dragOffset = -900
                    }
                    DispatchQueue.main.asyncAfter(deadline: .now() + 0.18) {
                        os.unlock()
                        dragOffset = 0
                    }
                } else {
                    withAnimation(NewOSTheme.springy) {
                        dragOffset = 0
                    }
                }
            }
    }
}

// MARK: - Depth clock

/// A large clock with a vertical glass gradient and layered shadows,
/// which gives the iOS 27 depth effect without any new API.
struct DepthClockText: View {
    let time: String
    let weight: Font.Weight

    var body: some View {
        let font = Font.system(size: 92, weight: weight, design: .rounded)
        Text(time)
            .font(font)
            .kerning(-2)
            .foregroundColor(Color.clear)
            .overlay(
                LinearGradient(
                    colors: [Color.white, Color.white.opacity(0.70)],
                    startPoint: .top,
                    endPoint: .bottom
                )
                .mask(
                    Text(time)
                        .font(font)
                        .kerning(-2)
                )
            )
            .shadow(color: Color.black.opacity(0.35), radius: 1, x: 0, y: 2)
            .shadow(color: Color(red: 0.42, green: 0.62, blue: 1.0).opacity(0.38), radius: 26, x: 0, y: 12)
    }
}

// MARK: - Lock widgets

private struct WeatherWidgetCard: View {
    @Environment(\.glassDarkMode) private var darkMode

    var body: some View {
        VStack(alignment: .leading, spacing: 10) {
            HStack {
                Image(systemName: "cloud.sun.fill")
                    .font(.system(size: 13, weight: .semibold))
                    .foregroundColor(Color(red: 1.0, green: 0.80, blue: 0.35))
                Spacer()
                Text("18°")
                    .font(.system(size: 16, weight: .semibold).monospacedDigit())
            }
            Text("Clear night")
                .font(.system(size: 12, weight: .semibold))
            Text("Perfect for glass")
                .font(.system(size: 10, weight: .regular))
                .foregroundColor(NewOSTheme.secondary(darkMode))
        }
        .foregroundColor(NewOSTheme.primary(darkMode))
        .frame(maxWidth: .infinity, alignment: .leading)
        .padding(12)
        .liquidGlass(cornerRadius: 22, tint: Color(red: 1.0, green: 0.72, blue: 0.35), tintOpacity: 0.12)
    }
}

private struct BatteryWidgetCard: View {
    @EnvironmentObject private var os: NewOSState
    @Environment(\.glassDarkMode) private var darkMode

    var body: some View {
        VStack(alignment: .leading, spacing: 10) {
            HStack {
                Image(systemName: "battery.100")
                    .font(.system(size: 13, weight: .semibold))
                    .foregroundColor(Color(red: 0.45, green: 0.95, blue: 0.62))
                Spacer()
                Text("\(Int(os.batteryLevel * 100))%")
                    .font(.system(size: 16, weight: .semibold).monospacedDigit())
            }
            Text("Battery")
                .font(.system(size: 12, weight: .semibold))
            Text("All day on legacy HW")
                .font(.system(size: 10, weight: .regular))
                .foregroundColor(NewOSTheme.secondary(darkMode))
        }
        .foregroundColor(NewOSTheme.primary(darkMode))
        .frame(maxWidth: .infinity, alignment: .leading)
        .padding(12)
        .liquidGlass(cornerRadius: 22, tint: Color(red: 0.45, green: 0.95, blue: 0.62), tintOpacity: 0.12)
    }
}

private struct EmptyNotificationsCard: View {
    @Environment(\.glassDarkMode) private var darkMode

    var body: some View {
        HStack(spacing: 10) {
            Image(systemName: "bell.slash.fill")
                .font(.system(size: 13, weight: .semibold))
            Text("No new notifications")
                .font(.system(size: 12, weight: .medium))
            Spacer()
        }
        .foregroundColor(NewOSTheme.secondary(darkMode))
        .padding(14)
        .liquidGlass(cornerRadius: 22, interactive: false)
    }
}

/// A glass notification that can be swiped away.
struct LockNotificationCard: View {
    @EnvironmentObject private var os: NewOSState
    @Environment(\.glassDarkMode) private var darkMode

    let notification: OSNotification

    @State private var offset: CGSize = .zero

    var body: some View {
        HStack(alignment: .top, spacing: 11) {
            Image(systemName: notification.symbolName)
                .font(.system(size: 14, weight: .semibold))
                .foregroundColor(.white)
                .frame(width: 30, height: 30)
                .background(Circle().fill(notification.accent.opacity(0.95)))

            VStack(alignment: .leading, spacing: 3) {
                HStack {
                    Text(notification.title)
                        .font(.system(size: 13, weight: .semibold))
                        .foregroundColor(NewOSTheme.primary(darkMode))
                    Spacer(minLength: 4)
                    Text(notification.minutesAgo == 0 ? "now" : "\(notification.minutesAgo)m")
                        .font(.system(size: 10, weight: .regular))
                        .foregroundColor(NewOSTheme.secondary(darkMode))
                }
                Text(notification.message)
                    .font(.system(size: 12, weight: .regular))
                    .foregroundColor(NewOSTheme.secondary(darkMode))
                    .lineLimit(2)
                    .fixedSize(horizontal: false, vertical: true)
            }
        }
        .padding(12)
        .liquidGlass(cornerRadius: 24,
                     tint: notification.accent,
                     tintOpacity: 0.10,
                     fillOpacity: 0.16)
        .offset(x: offset.width)
        .opacity(Double(max(0.0, 1 - abs(offset.width) / 260)))
        .gesture(
            DragGesture(minimumDistance: 8)
                .onChanged { value in
                    offset = value.translation
                }
                .onEnded { value in
                    if abs(value.translation.width) > 100 || abs(value.predictedEndTranslation.width) > 200 {
                        os.dismiss(notification)
                        offset = .zero
                    } else {
                        withAnimation(NewOSTheme.springy) {
                            offset = .zero
                        }
                    }
                }
        )
    }
}
