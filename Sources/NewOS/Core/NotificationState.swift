import Foundation
import SwiftUI
import Combine

struct OSNotification: Identifiable, Equatable {
    let id = UUID()
    var appName: String
    var title: String
    var message: String
    var symbolName: String
    var accent: Color
    var minutesAgo: Int
}

/// The lock screen notifications.
final class NotificationState: ObservableObject {
    @Published var items: [OSNotification] = []

    func dismiss(_ notification: OSNotification) {
        withAnimation(NewOSTheme.panel) {
            items.removeAll { $0.id == notification.id }
        }
        Haptics.selection(enabled: true)
    }

    func clear() {
        withAnimation(NewOSTheme.panel) {
            items.removeAll()
        }
    }

    func addTimerFinished() {
        items.insert(
            OSNotification(appName: "Clock",
                           title: "Timer finished",
                           message: "Your NewOS timer is done.",
                           symbolName: "alarm.fill",
                           accent: Color(red: 1.00, green: 0.45, blue: 0.30),
                           minutesAgo: 0),
            at: 0
        )
    }
}
