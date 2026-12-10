import Foundation

/// Formats the clock the way iOS does. The 24-Hour Time setting picks the format.
enum TimeFormat {
    /// True when the user turned on 24-Hour Time.
    static var uses24Hour: Bool {
        let template = DateFormatter.dateFormat(fromTemplate: "j", options: 0, locale: .current) ?? "h a"
        return !template.contains("a")
    }

    /// The time without AM or PM, as the Lock Screen and the status bar show it.
    static func clock(_ date: Date) -> String {
        let formatter = DateFormatter()
        formatter.locale = .current
        formatter.dateFormat = uses24Hour ? "HH:mm" : "h:mm"
        return formatter.string(from: date)
    }
}
