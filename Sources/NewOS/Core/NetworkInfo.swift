import Foundation
import Network
import Combine

/// The real network path from the phone. iOS does not tell an app the Wi-Fi
/// power state, but `NWPathMonitor` does tell us which interface carries
/// traffic. The status bar uses that to draw the Wi-Fi glyph only when the
/// phone is really on Wi-Fi.
final class NetworkInfo: ObservableObject {
    static let shared = NetworkInfo()

    @Published private(set) var isWiFi = false
    @Published private(set) var isCellular = false
    @Published private(set) var isOnline = true

    /// True when the phone is on Wi-Fi, or when it is online without cellular
    /// (for example on a simulator's Ethernet path).
    var showsWiFi: Bool { isWiFi || (isOnline && !isCellular) }

    private let monitor = NWPathMonitor()
    private let queue = DispatchQueue(label: "com.example.NewOS.network")

    private init() {
        monitor.pathUpdateHandler = { [weak self] path in
            let wifi = path.usesInterfaceType(.wifi)
            let cellular = path.usesInterfaceType(.cellular)
            let online = path.status == .satisfied
            DispatchQueue.main.async {
                guard let self = self else { return }
                if self.isWiFi != wifi { self.isWiFi = wifi }
                if self.isCellular != cellular { self.isCellular = cellular }
                if self.isOnline != online { self.isOnline = online }
            }
        }
        monitor.start(queue: queue)
    }
}
