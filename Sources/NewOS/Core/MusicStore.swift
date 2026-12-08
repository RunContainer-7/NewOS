import Foundation
import MediaPlayer
import UIKit
import Combine

/// Reads and controls the real music that plays on the phone.
/// If the library is not allowed, or nothing is loaded, it shows "Not Playing",
/// exactly like the system does.
final class MusicStore: ObservableObject {
    @Published var authorized: Bool = MPMediaLibrary.authorizationStatus() == .authorized
    @Published var hasItem: Bool = false
    @Published var title: String = "Not Playing"
    @Published var artist: String = ""
    @Published var albumTitle: String = ""
    @Published var isPlaying: Bool = false
    @Published var duration: Double = 0
    @Published var elapsed: Double = 0
    @Published var artwork: UIImage?

    private let player = MPMusicPlayerController.systemMusicPlayer
    private var observers: [NSObjectProtocol] = []
    private var ticker: AnyCancellable?

    var progress: Double {
        guard duration > 0 else { return 0 }
        return min(1, max(0, elapsed / duration))
    }

    init() {
        player.beginGeneratingPlaybackNotifications()
        let center = NotificationCenter.default
        observers.append(center.addObserver(forName: nil, object: player, queue: .main) { [weak self] _ in
            self?.refresh()
        })
        ticker = Timer.publish(every: 1, on: .main, in: .common)
            .autoconnect()
            .sink { [weak self] _ in
                self?.tick()
            }
        refresh()
    }

    deinit {
        observers.forEach { NotificationCenter.default.removeObserver($0) }
        player.endGeneratingPlaybackNotifications()
    }

    func requestAccess() {
        guard MPMediaLibrary.authorizationStatus() != .authorized else {
            authorized = true
            refresh()
            return
        }
        MPMediaLibrary.requestAuthorization { [weak self] status in
            DispatchQueue.main.async {
                self?.authorized = status == .authorized
                self?.refresh()
            }
        }
    }

    func refresh() {
        let item = player.nowPlayingItem
        hasItem = item != nil
        title = item?.title ?? "Not Playing"
        artist = item?.artist ?? ""
        albumTitle = item?.albumTitle ?? ""
        duration = item?.playbackDuration ?? 0
        artwork = item?.artwork?.image(at: CGSize(width: 600, height: 600))
        isPlaying = player.playbackState == .playing
        let current = player.currentPlaybackTime
        elapsed = current.isFinite ? max(0, current) : 0
    }

    func playPause() {
        if isPlaying {
            player.pause()
        } else {
            player.play()
        }
        refresh()
    }

    func next() {
        player.skipToNextItem()
        refresh()
    }

    func previous() {
        player.skipToPreviousItem()
        refresh()
    }

    private func tick() {
        guard isPlaying else { return }
        let current = player.currentPlaybackTime
        if current.isFinite { elapsed = max(0, current) }
        if (player.nowPlayingItem != nil) != hasItem { refresh() }
    }

    static func openMusicApp() {
        guard let url = URL(string: "music://") else { return }
        UIApplication.shared.open(url)
    }
}
