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
    @Published var items: [OSNotification]

    init() {
        items = [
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
    }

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
