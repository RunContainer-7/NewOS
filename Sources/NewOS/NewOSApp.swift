import SwiftUI
import UIKit

/// Entry point. NewOS is meant to feel like an operating system, not an app,
/// so the system status bar is hidden and the window is edge to edge.
@main
struct NewOSApp: App {
    @UIApplicationDelegateAdaptor(NewOSAppDelegate.self) private var appDelegate
    @StateObject private var os = NewOSState()

    var body: some Scene {
        WindowGroup {
            RootView()
                .environmentObject(os)
                .environmentObject(os.clock)
                .statusBar(hidden: true)
                .preferredColorScheme(os.isDarkMode ? .dark : .light)
                .onAppear {
                    // Keep the simulated screen awake while it is in use.
                    UIApplication.shared.isIdleTimerDisabled = true
                }
        }
    }
}

/// Keeps NewOS in portrait and answers the status bar question.
/// `Support/Info.plist` also sets `UIStatusBarHidden`, so the bar is hidden
/// before SwiftUI draws its first frame.
final class NewOSAppDelegate: NSObject, UIApplicationDelegate {
    func application(_ application: UIApplication,
                     didFinishLaunchingWithOptions launchOptions: [UIApplication.LaunchOptionsKey: Any]? = nil) -> Bool {
        true
    }

    func application(_ application: UIApplication,
                     supportedInterfaceOrientationsFor window: UIWindow?) -> UIInterfaceOrientationMask {
        .portrait
    }
}
