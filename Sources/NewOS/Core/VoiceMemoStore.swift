import Foundation
import AVFoundation
import Combine

struct VoiceMemo: Identifiable {
    let id: String
    let url: URL
    let date: Date
    let duration: TimeInterval
}

/// Records and plays real voice memos in the app's Documents folder.
final class VoiceMemoStore: NSObject, ObservableObject, AVAudioPlayerDelegate {
    @Published var memos: [VoiceMemo] = []
    @Published var isRecording = false
    @Published var playingID: String?
    @Published var permission: AVAudioSession.RecordPermission = AVAudioSession.sharedInstance().recordPermission
    @Published var elapsed: TimeInterval = 0
    @Published var errorText: String?

    private var recorder: AVAudioRecorder?
    private var player: AVAudioPlayer?
    private var ticker: AnyCancellable?

    private var folder: URL {
        let base = FileManager.default.urls(for: .documentDirectory, in: .userDomainMask)[0]
        let directory = base.appendingPathComponent("Recordings", isDirectory: true)
        if !FileManager.default.fileExists(atPath: directory.path) {
            try? FileManager.default.createDirectory(at: directory, withIntermediateDirectories: true)
        }
        return directory
    }

    override init() {
        super.init()
        load()
    }

    func requestPermission() {
        let session = AVAudioSession.sharedInstance()
        switch session.recordPermission {
        case .granted:
            permission = .granted
        case .denied:
            permission = .denied
        default:
            session.requestRecordPermission { [weak self] granted in
                DispatchQueue.main.async {
                    self?.permission = granted ? .granted : .denied
                }
            }
        }
    }

    func load() {
        let files = (try? FileManager.default.contentsOfDirectory(
            at: folder,
            includingPropertiesForKeys: [.creationDateKey],
            options: [.skipsHiddenFiles]
        )) ?? []

        var items: [VoiceMemo] = []
        for url in files where url.pathExtension == "m4a" {
            let asset = AVURLAsset(url: url)
            let seconds = CMTimeGetSeconds(asset.duration)
            let date = (try? url.resourceValues(forKeys: [.creationDateKey]).creationDate) ?? Date()
            items.append(VoiceMemo(id: url.lastPathComponent,
                                   url: url,
                                   date: date,
                                   duration: seconds.isFinite ? seconds : 0))
        }

        memos = items.sorted { $0.date > $1.date }
    }

    func start() {
        guard permission == .granted else {
            requestPermission()
            return
        }

        let session = AVAudioSession.sharedInstance()
        do {
            try session.setCategory(.playAndRecord, mode: .default, options: [.defaultToSpeaker])
            try session.setActive(true)

            let url = folder.appendingPathComponent("Memo-\(Int(Date().timeIntervalSince1970)).m4a")
            let settings: [String: Any] = [
                AVFormatIDKey: Int(kAudioFormatMPEG4AAC),
                AVSampleRateKey: 44_100,
                AVNumberOfChannelsKey: 1,
                AVEncoderAudioQualityKey: AVAudioQuality.high.rawValue
            ]

            let recorder = try AVAudioRecorder(url: url, settings: settings)
            recorder.record()
            self.recorder = recorder
            isRecording = true
            elapsed = 0

            ticker = Timer.publish(every: 0.1, on: .main, in: .common)
                .autoconnect()
                .sink { [weak self] _ in
                    guard let self = self, self.isRecording else { return }
                    self.elapsed = self.recorder?.currentTime ?? 0
                }
        } catch {
            errorText = error.localizedDescription
        }
    }

    func stop() {
        recorder?.stop()
        recorder = nil
        isRecording = false
        ticker?.cancel()
        ticker = nil
        try? AVAudioSession.sharedInstance().setActive(false, options: .notifyOthersOnDeactivation)
        load()
    }

    func play(_ memo: VoiceMemo) {
        if playingID == memo.id {
            player?.stop()
            player = nil
            playingID = nil
            return
        }

        do {
            try AVAudioSession.sharedInstance().setCategory(.playback, mode: .default)
            try AVAudioSession.sharedInstance().setActive(true)
            let player = try AVAudioPlayer(contentsOf: memo.url)
            player.delegate = self
            player.play()
            self.player = player
            playingID = memo.id
        } catch {
            errorText = error.localizedDescription
        }
    }

    func delete(_ memo: VoiceMemo) {
        if playingID == memo.id {
            player?.stop()
            player = nil
            playingID = nil
        }
        try? FileManager.default.removeItem(at: memo.url)
        load()
    }

    func audioPlayerDidFinishPlaying(_ player: AVAudioPlayer, successfully flag: Bool) {
        DispatchQueue.main.async {
            self.playingID = nil
        }
    }
}
