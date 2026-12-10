import Foundation

/// A guided walk through the main screens. It runs only when the app is
/// launched with `--smoke-tour`, so normal use never sees it.
/// Each screen stays for 30 seconds, because a simulator screenshot can take
/// several seconds to capture.
enum SmokeTour {
    static func startIfNeeded(_ os: NewOSState) {
        guard ProcessInfo.processInfo.arguments.contains("--smoke-tour") else { return }

        let steps: [(TimeInterval, () -> Void)] = [
            (2.0, { os.unlock() }),
            (25.0, { os.open(.photos) }),
            (55.0, { os.open(.settings) }),
            (85.0, { os.setControlCenter(true) }),
            (115.0, { os.setControlCenter(false); os.open(.weather) }),
            (145.0, { os.goHome(); os.lock() })
        ]

        for (delay, action) in steps {
            DispatchQueue.main.asyncAfter(deadline: .now() + delay, execute: action)
        }
    }
}
