import SwiftUI
import Combine
import UserNotifications
import AudioToolbox

/// The Clock app: real world clocks, a working stopwatch and a countdown
/// timer that also posts a local notification.
struct ClockAppView: View {
    @EnvironmentObject private var os: NewOSState

    @State private var tab: ClockTab = .world
    @State private var now = Date()

    private let ticker = Timer.publish(every: 1, on: .main, in: .common).autoconnect()

    var body: some View {
        ZStack {
            Color.black.ignoresSafeArea()

            VStack(spacing: 0) {
                header

                Group {
                    switch tab {
                    case .world:
                        WorldClockView(now: now)
                    case .stopwatch:
                        StopwatchView()
                    case .timer:
                        TimerView()
                    }
                }
                .frame(maxWidth: .infinity, maxHeight: .infinity)

                tabBar
            }
        }
        .environment(\.colorScheme, .dark)
        .onReceive(ticker) { now = $0 }
    }

    private var header: some View {
        HStack {
            Text("Clock")
                .font(.system(size: 34, weight: .bold))
                .foregroundColor(.white)

            Spacer()

            Button {
                os.goHome()
            } label: {
                Image(systemName: "chevron.down")
                    .font(.system(size: 12, weight: .semibold))
                    .foregroundColor(.white.opacity(0.85))
                    .frame(width: 30, height: 30)
                    .background(Circle().fill(Color.white.opacity(0.14)))
            }
            .buttonStyle(IconButtonStyle())
        }
        .padding(.horizontal, 20)
        .padding(.top, 62)
        .padding(.bottom, 10)
    }

    private var tabBar: some View {
        HStack(spacing: 0) {
            ForEach(ClockTab.allCases) { item in
                Button {
                    withAnimation(NewOSTheme.panel) { tab = item }
                } label: {
                    VStack(spacing: 3) {
                        Image(systemName: item.symbol)
                            .font(.system(size: 19, weight: .regular))
                        Text(item.title)
                            .font(.system(size: 10, weight: .medium))
                    }
                    .foregroundColor(tab == item ? .orange : Color.white.opacity(0.5))
                    .frame(maxWidth: .infinity)
                }
                .buttonStyle(.plain)
            }
        }
        .padding(.top, 10)
        .padding(.bottom, 26)
        .background(
            Rectangle()
                .fill(.ultraThinMaterial)
                .environment(\.colorScheme, .dark)
                .opacity(0.9)
                .overlay(
                    Rectangle()
                        .fill(Color.white.opacity(0.08))
                        .frame(height: 0.5),
                    alignment: .top
                )
        )
    }
}

enum ClockTab: String, CaseIterable, Identifiable {
    case world
    case stopwatch
    case timer

    var id: String { rawValue }

    var title: String {
        switch self {
        case .world: return "World Clock"
        case .stopwatch: return "Stopwatch"
        case .timer: return "Timers"
        }
    }

    var symbol: String {
        switch self {
        case .world: return "globe"
        case .stopwatch: return "stopwatch"
        case .timer: return "timer"
        }
    }
}

// MARK: - World clock

private struct WorldClockView: View {
    let now: Date

    private let cities: [(name: String, zone: String)] = [
        ("Cupertino", "America/Los_Angeles"),
        ("New York", "America/New_York"),
        ("London", "Europe/London"),
        ("Paris", "Europe/Paris"),
        ("Tokyo", "Asia/Tokyo"),
        ("Sydney", "Australia/Sydney")
    ]

    var body: some View {
        ScrollView {
            VStack(spacing: 0) {
                ForEach(cities.indices, id: \.self) { index in
                    let city = cities[index]
                    if let zone = TimeZone(identifier: city.zone) {
                        HStack {
                            VStack(alignment: .leading, spacing: 3) {
                                Text(city.name)
                                    .font(.system(size: 20, weight: .regular))
                                    .foregroundColor(.white)
                                Text(offsetText(zone))
                                    .font(.system(size: 12))
                                    .foregroundColor(.white.opacity(0.45))
                            }

                            Spacer()

                            Text(timeText(zone))
                                .font(.system(size: 44, weight: .light, design: .rounded))
                                .monospacedDigit()
                                .foregroundColor(.white)
                        }
                        .padding(.horizontal, 20)
                        .padding(.vertical, 14)

                        Divider()
                            .background(Color.white.opacity(0.12))
                            .padding(.leading, 20)
                    }
                }
            }
            .padding(.top, 8)
        }
    }

    private func timeText(_ zone: TimeZone) -> String {
        let formatter = DateFormatter()
        formatter.timeZone = zone
        formatter.dateFormat = "H:mm"
        return formatter.string(from: now)
    }

    private func offsetText(_ zone: TimeZone) -> String {
        let difference = zone.secondsFromGMT(for: now) - TimeZone.current.secondsFromGMT(for: now)
        let hours = difference / 3600
        if hours == 0 { return "Same time" }
        return "Today, " + String(format: "%+dH", hours)
    }
}

// MARK: - Stopwatch

private struct StopwatchView: View {
    @State private var elapsed: TimeInterval = 0
    @State private var running = false
    @State private var laps: [TimeInterval] = []

    private let ticker = Timer.publish(every: 0.03, on: .main, in: .common).autoconnect()

    var body: some View {
        VStack(spacing: 0) {
            Spacer()

            Text(timeText(elapsed))
                .font(.system(size: 78, weight: .thin, design: .rounded))
                .monospacedDigit()
                .foregroundColor(.white)
                .minimumScaleFactor(0.55)
                .lineLimit(1)
                .padding(.horizontal, 20)

            Spacer()

            HStack(spacing: 90) {
                Button {
                    if running { laps.append(elapsed) } else { reset() }
                } label: {
                    ClockCircleButton(title: running ? "Lap" : "Reset",
                                      color: Color.white.opacity(0.16))
                }

                Button {
                    running.toggle()
                } label: {
                    ClockCircleButton(title: running ? "Stop" : "Start",
                                      color: running
                                        ? Color(red: 0.92, green: 0.26, blue: 0.24)
                                        : Color(red: 0.20, green: 0.72, blue: 0.36))
                }
            }
            .padding(.bottom, 20)

            if !laps.isEmpty {
                ScrollView {
                    VStack(spacing: 0) {
                        ForEach(Array(laps.indices).reversed(), id: \.self) { index in
                            HStack {
                                Text("Lap \(index + 1)")
                                    .foregroundColor(.white.opacity(0.7))
                                Spacer()
                                Text(timeText(laps[index]))
                                    .monospacedDigit()
                                    .foregroundColor(.white)
                            }
                            .font(.system(size: 14))
                            .padding(.horizontal, 24)
                            .padding(.vertical, 9)

                            Divider()
                                .background(Color.white.opacity(0.10))
                                .padding(.leading, 24)
                        }
                    }
                }
                .frame(maxHeight: 210)
            }
        }
        .onReceive(ticker) { _ in
            if running { elapsed += 0.03 }
        }
    }

    private func reset() {
        elapsed = 0
        laps = []
    }

    private func timeText(_ value: TimeInterval) -> String {
        let total = max(0, value)
        let minutes = Int(total) / 60
        let seconds = Int(total) % 60
        let hundredths = Int(total.truncatingRemainder(dividingBy: 1) * 100)
        return String(format: "%02d:%02d.%02d", minutes, seconds, hundredths)
    }
}

// MARK: - Timer

private struct TimerView: View {
    @State private var minutes = 5
    @State private var seconds = 0
    @State private var remaining: TimeInterval = 0
    @State private var running = false
    @State private var finished = false

    private let ticker = Timer.publish(every: 0.1, on: .main, in: .common).autoconnect()

    private var total: TimeInterval { Double(minutes * 60 + seconds) }

    private var display: TimeInterval {
        if finished { return 0 }
        if running || remaining > 0 { return remaining }
        return total
    }

    private var progress: Double {
        guard total > 0 else { return 0 }
        return min(1, max(0, 1 - remaining / total))
    }

    var body: some View {
        VStack(spacing: 0) {
            Spacer()

            ZStack {
                Circle()
                    .stroke(Color.white.opacity(0.10), lineWidth: 10)

                Circle()
                    .trim(from: 0, to: progress)
                    .stroke(Color.orange, style: StrokeStyle(lineWidth: 10, lineCap: .round))
                    .rotationEffect(.degrees(-90))

                VStack(spacing: 4) {
                    Text(timeText(display))
                        .font(.system(size: 54, weight: .light, design: .rounded))
                        .monospacedDigit()
                        .foregroundColor(.white)
                    if finished {
                        Text("Done")
                            .font(.system(size: 13, weight: .semibold))
                            .foregroundColor(.orange)
                    }
                }
            }
            .frame(width: 270, height: 270)

            Spacer()

            if running || remaining > 0 {
                HStack(spacing: 90) {
                    Button {
                        cancel()
                    } label: {
                        ClockCircleButton(title: "Cancel", color: Color.white.opacity(0.16))
                    }

                    Button {
                        if running {
                            running = false
                            UNUserNotificationCenter.current().removePendingNotificationRequests(withIdentifiers: ["newos.timer"])
                        } else {
                            running = true
                            scheduleNotification(after: remaining)
                        }
                    } label: {
                        ClockCircleButton(title: running ? "Pause" : "Resume",
                                          color: Color(red: 0.20, green: 0.72, blue: 0.36))
                    }
                }
            } else {
                HStack(spacing: 0) {
                    Picker("Minutes", selection: $minutes) {
                        ForEach(0..<60, id: \.self) { value in
                            Text("\(value) min").tag(value)
                        }
                    }
                    .pickerStyle(.wheel)
                    .frame(width: 110, height: 120)
                    .clipped()

                    Picker("Seconds", selection: $seconds) {
                        ForEach(0..<60, id: \.self) { value in
                            Text("\(value) sec").tag(value)
                        }
                    }
                    .pickerStyle(.wheel)
                    .frame(width: 110, height: 120)
                    .clipped()
                }
                .colorScheme(.dark)

                Button {
                    start()
                } label: {
                    ClockCircleButton(title: "Start",
                                      color: Color(red: 0.20, green: 0.72, blue: 0.36))
                }
                .padding(.top, 8)
            }

            HStack(spacing: 10) {
                ForEach([1, 5, 10, 15], id: \.self) { value in
                    Button {
                        minutes = value
                        seconds = 0
                        remaining = 0
                        finished = false
                    } label: {
                        Text("\(value) min")
                            .font(.system(size: 12, weight: .medium))
                            .foregroundColor(.white.opacity(0.8))
                            .padding(.horizontal, 12)
                            .padding(.vertical, 7)
                            .background(Capsule().fill(Color.white.opacity(0.12)))
                    }
                    .buttonStyle(.plain)
                }
            }
            .padding(.top, 16)
            .padding(.bottom, 20)
        }
        .onReceive(ticker) { _ in
            guard running else { return }
            remaining -= 0.1
            if remaining <= 0 { finish() }
        }
    }

    private func start() {
        guard total > 0 else { return }
        remaining = total
        running = true
        finished = false

        UNUserNotificationCenter.current().requestAuthorization(options: [.alert, .sound]) { _, _ in }
        scheduleNotification(after: total)
    }

    private func scheduleNotification(after interval: TimeInterval) {
        guard interval > 0 else { return }
        let content = UNMutableNotificationContent()
        content.title = "Timer"
        content.body = "Your timer is done."
        content.sound = .default

        let trigger = UNTimeIntervalNotificationTrigger(timeInterval: interval, repeats: false)
        let request = UNNotificationRequest(identifier: "newos.timer", content: content, trigger: trigger)
        UNUserNotificationCenter.current().add(request)
    }

    private func cancel() {
        running = false
        remaining = 0
        finished = false
        UNUserNotificationCenter.current().removePendingNotificationRequests(withIdentifiers: ["newos.timer"])
    }

    private func finish() {
        running = false
        remaining = 0
        finished = true
        AudioServicesPlaySystemSound(1005)
        UNUserNotificationCenter.current().removePendingNotificationRequests(withIdentifiers: ["newos.timer"])
    }

    private func timeText(_ value: TimeInterval) -> String {
        let total = Int(max(0, value).rounded())
        return String(format: "%02d:%02d", total / 60, total % 60)
    }
}

// MARK: - Shared button

private struct ClockCircleButton: View {
    let title: String
    let color: Color

    var body: some View {
        Text(title)
            .font(.system(size: 16, weight: .medium))
            .foregroundColor(.white)
            .frame(width: 84, height: 84)
            .background(Circle().fill(color))
            .overlay(Circle().strokeBorder(Color.white.opacity(0.10), lineWidth: 1))
    }
}
