import Foundation

/// A guided walk through the main screens. It runs only when the app is
/// launched with a smoke argument, so normal use never sees it.
///
/// `--smoke-step home|photos|settings|cc|weather|ai` opens one screen at once.
enum SmokeTour {
    static func startIfNeeded(_ os: NewOSState) {
        let arguments = ProcessInfo.processInfo.arguments
        guard let flag = arguments.firstIndex(of: "--smoke-step"),
              arguments.index(after: flag) < arguments.endIndex else { return }

        switch arguments[arguments.index(after: flag)] {
        case "home":
            os.unlock()
        case "photos":
            os.open(.photos)
        case "settings":
            os.open(.settings)
        case "cc":
            os.unlock()
            os.setControlCenter(true)
        case "weather":
            os.open(.weather)
        case "ai":
            os.open(.appleIntelligence)
        case "switcher":
            os.open(.settings)
            DispatchQueue.main.asyncAfter(deadline: .now() + 1.2) {
                os.setAppSwitcher(true)
            }
        default:
            break
        }
    }
}
