import Foundation

/// A guided walk through the main screens. It runs only when the app is
/// launched with a smoke argument, so normal use never sees it.
///
/// `--smoke-step home|photos|settings|cc|weather|ai|switcher` opens one screen
/// at once. One screen per launch keeps the simulator screenshots in step,
/// because a screenshot can take several seconds to capture.
enum SmokeTour {
    /// Lets a smoke launch open the App Library page, the way a person would
    /// swipe to page two. Normal launches start on the Home page.
    static var initialHomePage: Int {
        let arguments = ProcessInfo.processInfo.arguments
        guard let flag = arguments.firstIndex(of: "--smoke-step"),
              arguments.index(after: flag) < arguments.endIndex else { return 0 }
        return arguments[arguments.index(after: flag)] == "xl" ? 1 : 0
    }

    static func startIfNeeded(_ os: NewOSState) {
        let arguments = ProcessInfo.processInfo.arguments
        guard let flag = arguments.firstIndex(of: "--smoke-step"),
              arguments.index(after: flag) < arguments.endIndex else { return }

        switch arguments[arguments.index(after: flag)] {
        case "home":
            os.unlock()
        case "lock":
            // Show the default Lock Screen clock while the phone stays locked.
            os.smallLockClock = false
        case "xl":
            os.unlock()
        case "photos":
            os.open(.photos)
        case "settings", "appearance", "liquid":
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
