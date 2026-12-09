import Foundation

// MARK: - Messages

struct AssistantMessage: Identifiable, Equatable {
    let id = UUID()
    var isUser: Bool
    var text: String
}

struct AssistantReply {
    var text: String
    var action: AssistantAction?
}

// MARK: - Offline assistant

/// A small, fully offline command parser and chat companion.
/// It has no network access and no model: just clear rules and a few
/// friendly fallbacks, which keeps it fast on legacy hardware.
enum AssistantEngine {

    static let suggestions = ["Open Settings", "Turn on dark mode", "Change wallpaper", "Neofetch"]

    // MARK: Entry point

    static func respond(to rawInput: String, state: NewOSState) -> AssistantReply {
        let input = normalize(rawInput)
        guard !input.isEmpty else {
            return AssistantReply(text: "Type a command, or tap a suggestion below.", action: nil)
        }

        // Apps first: "open settings" and friends.
        if let app = appToOpen(from: input) {
            return AssistantReply(text: "Opening \(app.title).", action: .openApp(app))
        }

        if hasWord("home", in: input) && !input.contains("home screen app") {
            return AssistantReply(text: "Back to your Home Screen.", action: .goHome)
        }

        if input.contains("unlock") {
            return AssistantReply(text: "Unlocked. Welcome back.", action: .unlock)
        }

        if hasWord("lock", in: input) {
            return AssistantReply(text: "Locking NewOS now.", action: .lock)
        }

        if input.contains("help") || input.contains("what can you do") || input.contains("command") {
            return AssistantReply(text: helpText(), action: nil)
        }

        if input.contains("dark") || input.contains("light mode") || input.contains("appearance") || input.contains("theme") {
            let wantsDark = !(input.contains("light mode")
                || hasWord("off", in: input)
                || hasWord("disable", in: input)
                || input.contains("turn off"))
            return AssistantReply(text: wantsDark ? "Dark appearance on. The glass will love it." : "Light glass mode on.",
                                  action: .setDarkMode(wantsDark))
        }

        if input.contains("wallpaper") || input.contains("background") {
            if let number = firstNumber(in: input), number >= 1, number <= WallpaperStyle.all.count {
                return AssistantReply(text: "Wallpaper set to number \(number).", action: .setWallpaper(number - 1))
            }
            return AssistantReply(text: "Trying the next wallpaper.", action: .nextWallpaper)
        }

        if input.contains("glass") && (input.contains("more") || input.contains("strong") || input.contains("thick")) {
            return AssistantReply(text: "More glass, more depth.", action: .setGlassIntensity(1.5))
        }

        if input.contains("glass") && (input.contains("less") || input.contains("subtle") || input.contains("thin")) {
            return AssistantReply(text: "Making the glass more subtle.", action: .setGlassIntensity(0.6))
        }

        if input.contains("wifi") || input.contains("wi-fi") || input.contains("internet") {
            let on = !(hasWord("off", in: input) || hasWord("disable", in: input))
            return AssistantReply(text: on ? "Wi-Fi on." : "Wi-Fi off.", action: .setWiFi(on))
        }

        if input.contains("bluetooth") {
            let on = !(hasWord("off", in: input) || hasWord("disable", in: input))
            return AssistantReply(text: on ? "Bluetooth on." : "Bluetooth off.", action: .setBluetooth(on))
        }

        if input.contains("airplane") || input.contains("flight mode") {
            let on = !(hasWord("off", in: input) || hasWord("disable", in: input))
            return AssistantReply(text: on ? "Airplane Mode on." : "Airplane Mode off.", action: .setAirplaneMode(on))
        }

        if input.contains("brightness") || input.contains("dim") || input.contains("brighter") {
            return AssistantReply(text: "Adjusting the screen.", action: .setBrightness(brightnessValue(from: input)))
        }

        if input.contains("volume") || input.contains("louder") || input.contains("quieter") || input.contains("mute") {
            let value = input.contains("mute") ? 0.0 : volumeValue(from: input)
            return AssistantReply(text: input.contains("mute") ? "Muted." : "Volume adjusted.", action: .setVolume(value))
        }

        if input.contains("control center") {
            return AssistantReply(text: "Here is Control Center.", action: .setControlCenter(true))
        }

        if input.contains("timer") {
            if hasWord("stop", in: input) || hasWord("cancel", in: input) {
                return AssistantReply(text: "Timer stopped.", action: .stopTimer)
            }
            let minutes = firstNumber(in: input) ?? 5
            return AssistantReply(text: "Timer set for \(minutes) minute\(minutes == 1 ? "" : "s").",
                                  action: .startTimer(minutes))
        }

        if input.contains("pause") || input.contains("resume") || input.contains("stop music") {
            return AssistantReply(text: "Opening Music. Use the controls there.", action: .openApp(.music))
        }

        if input.contains("play music") || input.contains("play a song") || input.contains("play some music") {
            return AssistantReply(text: "Opening Music.", action: .openApp(.music))
        }

        if input.contains("time") && !input.contains("timer") {
            return AssistantReply(text: "It is \(clockText()).", action: nil)
        }

        if input.contains("date") || input.contains("today") {
            return AssistantReply(text: "Today is \(dateText()).", action: nil)
        }

        if input.contains("battery") || input.contains("charge") {
            let percent = Int((state.batteryLevel * 100).rounded())
            return AssistantReply(text: "The battery is at \(percent) percent.", action: nil)
        }

        if input.contains("weather") {
            return AssistantReply(text: "Opening Weather for the live forecast.", action: .openApp(.weather))
        }

        if input.contains("neofetch") || input.contains("spec") || input.contains("hardware") || input.contains("about") {
            return AssistantReply(text: SystemInfo.neofetchLines.joined(separator: "\n"), action: nil)
        }

        if input.contains("who are you") || input.contains("your name") || input.contains("what is newos") {
            return AssistantReply(text: "I am NewOS Intelligence, the built-in assistant. I run on this device with no network, so I answer fast.", action: nil)
        }

        if input.contains("joke") {
            return AssistantReply(text: joke(), action: nil)
        }

        if input.contains("thank") {
            return AssistantReply(text: "You are welcome. That is what I am here for.", action: nil)
        }

        if let math = simpleMath(input) {
            return AssistantReply(text: "\(math).", action: nil)
        }

        return AssistantReply(text: fallback(for: input), action: nil)
    }

    // MARK: Normalising helpers

    private static func normalize(_ text: String) -> String {
        text.lowercased()
            .trimmingCharacters(in: .whitespacesAndNewlines)
            .replacingOccurrences(of: "?", with: "")
            .replacingOccurrences(of: "!", with: "")
            .replacingOccurrences(of: "  ", with: " ")
    }

    private static func hasWord(_ word: String, in input: String) -> Bool {
        input.split(whereSeparator: { !$0.isLetter && !$0.isNumber })
            .contains { String($0) == word }
    }

    private static func firstNumber(in input: String) -> Int? {
        let digits = input.compactMap { $0.isNumber ? $0 : nil }
        guard !digits.isEmpty else { return nil }
        return Int(String(digits.prefix(3)))
    }

    private static func appToOpen(from input: String) -> NewOSAppID? {
        guard input.contains("open") || input.contains("launch") || input.contains("start") || input.contains("show") else {
            return nil
        }
        if input.contains("setting") { return .settings }
        if input.contains("browser") || input.contains("safari") || input.contains("web") { return .safari }
        if input.contains("note") { return .notes }
        if input.contains("calc") || input.contains("math") { return .calculator }
        if input.contains("terminal") || input.contains("shell") { return .terminal }
        if input.contains("camera") { return .camera }
        if input.contains("photo") { return .photos }
        if input.contains("contact") { return .contacts }
        if input.contains("calendar") { return .calendar }
        if input.contains("music") { return .music }
        if input.contains("shortcut") { return .shortcuts }
        if input.contains("clock") || input.contains("alarm") { return .clock }
        if input.contains("reminder") { return .reminders }
        if input.contains("voice") || input.contains("memo") { return .voiceMemos }
        if input.contains("file") { return .files }
        if input.contains("map") { return .maps }
        if input.contains("weather") { return .weather }
        if input.contains("health") { return .health }
        if input.contains("compass") { return .compass }
        if input.contains("stock") { return .stocks }
        return nil
    }

    private static func brightnessValue(from input: String) -> Double {
        if input.contains("max") || input.contains("full") || input.contains("brighter") || input.contains("up") {
            return 1.0
        }
        if input.contains("dim") || input.contains("dark") || input.contains("down") || input.contains("min") {
            return 0.25
        }
        if let percent = firstNumber(in: input) {
            return min(1.0, Double(percent) / 100.0)
        }
        return 0.8
    }

    private static func volumeValue(from input: String) -> Double {
        if input.contains("max") || input.contains("full") || input.contains("up") || input.contains("louder") {
            return 1.0
        }
        if input.contains("down") || input.contains("lower") || input.contains("quieter") || input.contains("min") {
            return 0.2
        }
        if let percent = firstNumber(in: input) {
            return min(1.0, Double(percent) / 100.0)
        }
        return 0.6
    }

    // MARK: Text helpers

    static func clockText() -> String {
        let formatter = DateFormatter()
        formatter.dateFormat = "h:mm a"
        return formatter.string(from: Date())
    }

    static func dateText() -> String {
        let formatter = DateFormatter()
        formatter.dateFormat = "EEEE, MMMM d"
        return formatter.string(from: Date())
    }

    static func helpText() -> String {
        """
        I can do these things offline:
        • Open an app: "open settings", "open notes", "open terminal"
        • Appearance: "turn on dark mode", "turn off dark mode"
        • Wallpaper: "change wallpaper", "wallpaper 2"
        • Glass: "more glass", "less glass"
        • Radios: "wifi off", "bluetooth on", "airplane mode"
        • Screen: "brightness 40", "volume up", "mute"
        • Timers: "timer 5 minutes", "stop timer"
        • Music: "play music", "pause"
        • System: "neofetch", "battery", "time", "date"
        • Simple maths: "what is 12 * 4"
        """
    }

    private static func joke() -> String {
        let jokes = [
            "Why did the old iPhone install NewOS? It wanted to feel 27 again.",
            "I told the glass UI to calm down. It would not stop refracting.",
            "Legacy hardware is not old. It is pre-loved silicon.",
            "My favourite colour is transparency. It goes with everything."
        ]
        return jokes[abs(ProcessInfo.processInfo.systemUptime.hashValue) % jokes.count]
    }

    private static func fallback(for input: String) -> String {
        // A tiny topic map keeps the chat feeling aware without a model.
        if input.contains("hello") || input.contains("hi") || input.contains("hey") {
            return "Hello. I am NewOS Intelligence. Try \"open settings\" or \"change wallpaper\"."
        }
        if input.contains("sad") || input.contains("tired") || input.contains("stress") {
            return "That sounds heavy. Maybe dim the screen, set a 5 minute timer, and breathe for a moment."
        }
        if input.contains("love") || input.contains("cool") || input.contains("nice") || input.contains("great") {
            return "Glad you like it. Everything here runs on iOS 15 APIs, so it stays quick."
        }
        let chats = [
            "I am offline, so I keep my answers short. Ask me to open an app or change a setting.",
            "I understand simple commands best. Try \"open notes\" or \"neofetch\".",
            "Noted. If you want an action, say it plainly, for example \"turn on dark mode\".",
            "I only know what is inside NewOS. Try asking for the time, the battery, or a timer."
        ]
        let index = abs(input.unicodeScalars.reduce(0) { $0 + Int($1.value) }) % chats.count
        return chats[index]
    }

    // MARK: Maths

    /// Handles a single operation such as "12 * 4" or "8 plus 9".
    private static func simpleMath(_ input: String) -> String? {
        let prepared = input
            .replacingOccurrences(of: "what is", with: " ")
            .replacingOccurrences(of: "whats", with: " ")
            .replacingOccurrences(of: "calculate", with: " ")
            .replacingOccurrences(of: "plus", with: " + ")
            .replacingOccurrences(of: "minus", with: " - ")
            .replacingOccurrences(of: "times", with: " * ")
            .replacingOccurrences(of: "multiplied by", with: " * ")
            .replacingOccurrences(of: "divided by", with: " / ")
            .replacingOccurrences(of: "x", with: " * ")
            .replacingOccurrences(of: "×", with: " * ")
            .replacingOccurrences(of: "÷", with: " / ")

        var numbers: [Double] = []
        var operation: Character?

        for token in prepared.split(separator: " ") {
            if let value = Double(token) {
                numbers.append(value)
            } else if token.count == 1, let symbol = token.first, "+-*/".contains(symbol) {
                operation = symbol
            }
        }

        guard numbers.count == 2, let op = operation else { return nil }

        let result: Double
        switch op {
        case "+": result = numbers[0] + numbers[1]
        case "-": result = numbers[0] - numbers[1]
        case "*": result = numbers[0] * numbers[1]
        case "/":
            guard numbers[1] != 0 else { return "That would divide by zero, which even iOS 27 refuses to do" }
            result = numbers[0] / numbers[1]
        default: return nil
        }

        if result.rounded() == result && abs(result) < 1_000_000_000 {
            return "\(Int(result))"
        }
        return String(format: "%.2f", result)
    }
}
