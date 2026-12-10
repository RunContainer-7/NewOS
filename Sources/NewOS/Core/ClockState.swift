import Foundation
import Combine

/// The live clock. It is separate from `NewOSState`, so a new second refreshes
/// only the views that show the time.
final class ClockState: ObservableObject {
    @Published var now = Date()

    private var ticker: AnyCancellable?

    init() {
        ticker = Timer.publish(every: 1, on: .main, in: .common)
            .autoconnect()
            .sink { [weak self] date in
                self?.now = date
            }
    }
}
