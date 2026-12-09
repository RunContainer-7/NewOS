import Foundation
import Combine
import AudioToolbox
import UserNotifications

/// One countdown timer for the whole OS: the Clock app, the Dynamic Island and
/// the assistant all use this store.
final class TimerState: ObservableObject {
    @Published var remaining = 0
    @Published var isRunning = false
    @Published var total = 0

    /// Called once when the timer reaches zero.
    var onFinish: (() -> Void)?

    private var ticker: AnyCancellable?
    private var deadline: Date?

    init() {
        ticker = Timer.publish(every: 1, on: .main, in: .common)
            .autoconnect()
            .sink { [weak self] _ in
                self?.tick()
            }
    }

    var text: String {
        String(format: "%02d:%02d", remaining / 60, remaining % 60)
    }

    var progress: Double {
        guard total > 0 else { return 0 }
        return min(1, max(0, 1 - Double(remaining) / Double(total)))
    }

    func start(minutes: Int, seconds: Int = 0) {
        let value = max(1, minutes * 60 + seconds)
        total = value
        remaining = value
        deadline = Date().addingTimeInterval(TimeInterval(value))
        isRunning = true
        scheduleNotification(after: TimeInterval(value))
        Haptics.impact(.medium, enabled: true)
    }

    func pause() {
        guard isRunning else { return }
        if let deadline = deadline {
            remaining = max(0, Int(deadline.timeIntervalSinceNow.rounded()))
        }
        isRunning = false
        deadline = nil
        cancelNotification()
    }

    func resume() {
        guard !isRunning, remaining > 0 else { return }
        deadline = Date().addingTimeInterval(TimeInterval(remaining))
        isRunning = true
        scheduleNotification(after: TimeInterval(remaining))
    }

    func stop() {
        isRunning = false
        deadline = nil
        remaining = 0
        total = 0
        cancelNotification()
    }

    private func tick() {
        guard isRunning, let deadline = deadline else { return }
        let value = max(0, Int(deadline.timeIntervalSinceNow.rounded()))
        remaining = value
        if value == 0 {
            isRunning = false
            self.deadline = nil
            cancelNotification()
            AudioServicesPlaySystemSound(1005)
            onFinish?()
        }
    }

    private func scheduleNotification(after interval: TimeInterval) {
        guard interval > 0 else { return }
        UNUserNotificationCenter.current().requestAuthorization(options: [.alert, .sound]) { _, _ in }

        let content = UNMutableNotificationContent()
        content.title = "Timer"
        content.body = "Your timer is done."
        content.sound = .default

        let trigger = UNTimeIntervalNotificationTrigger(timeInterval: interval, repeats: false)
        let request = UNNotificationRequest(identifier: "newos.timer", content: content, trigger: trigger)
        UNUserNotificationCenter.current().add(request)
    }

    private func cancelNotification() {
        UNUserNotificationCenter.current().removePendingNotificationRequests(withIdentifiers: ["newos.timer"])
    }
}
