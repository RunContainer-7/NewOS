import Foundation

/// A guided walk through the main screens. It runs only when the app is
/// launched with `--smoke-tour`, so normal use never sees it.
enum SmokeTour {
    static func startIfNeeded(_ os: NewOSState) {
        guard ProcessInfo.processInfo.arguments.contains("--smoke-tour") else { return }

        let steps: [(TimeInterval, () -> Void)] = [
            (1.5, { os.unlock() }),
            (4.0, { os.open(.photos) }),
            (9.0, { os.open(.settings) }),
            (13.0, { os.setControlCenter(true) }),
            (16.0, { os.setControlCenter(false); os.open(.weather) }),
            (19.0, { os.goHome(); os.lock() })
        ]

        for (delay, action) in steps {
            DispatchQueue.main.asyncAfter(deadline: .now() + delay, execute: action)
        }
    }
}
