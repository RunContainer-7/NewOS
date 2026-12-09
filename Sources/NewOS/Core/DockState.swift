import Foundation
import Combine

/// The apps in the floating dock.
final class DockState: ObservableObject {
    @Published var apps: [NewOSAppID] = NewOSAppID.defaultDock
}
