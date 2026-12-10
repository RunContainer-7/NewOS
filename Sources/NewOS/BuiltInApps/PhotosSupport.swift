import SwiftUI
import UIKit
import Photos
import AVKit
import MapKit

// MARK: - Tabs

enum PhotosTab: String, CaseIterable, Identifiable {
    case library
    case forYou
    case albums
    case search

    var id: String { rawValue }

    var title: String {
        switch self {
        case .library: return "Library"
        case .forYou: return "For You"
        case .albums: return "Albums"
        case .search: return "Search"
        }
    }

    var symbol: String {
        switch self {
        case .library: return "photo.on.rectangle"
        case .forYou: return "sparkles"
        case .albums: return "rectangle.stack"
        case .search: return "magnifyingglass"
        }
    }
}

enum PhotoFilter: String, CaseIterable, Identifiable {
    case all
    case photos
    case videos
    case favorites

    var id: String { rawValue }

    var title: String {
        switch self {
        case .all: return "All"
        case .photos: return "Photos"
        case .videos: return "Videos"
        case .favorites: return "Favorites"
        }
    }
}

enum LibraryMode: String, CaseIterable, Identifiable {
    case years
    case months
    case days
    case all

    var id: String { rawValue }

    var title: String {
        switch self {
        case .years: return "Years"
        case .months: return "Months"
        case .days: return "Days"
        case .all: return "All Photos"
        }
    }
}

struct PhotoAlbum: Identifiable {
    var id: String { name }
    let name: String
    let assets: [PHAsset]
}

struct AssetSection: Identifiable {
    let id: Date
    let title: String
    let assets: [PHAsset]
}

struct PhotoDayGroup: Identifiable {
    var id: Date { day }
    let day: Date
    let assets: [PHAsset]
}

// MARK: - Shared helpers

enum PhotoFormat {
    /// "1:05" for a video length in seconds.
    static func duration(_ seconds: Double) -> String {
        let total = Int(seconds.rounded())
        return String(format: "%d:%02d", total / 60, total % 60)
    }

    /// Groups assets by the start of their day, newest first. One pass, so a
    /// large library does not compare every pair of photos.
    static func byDay(_ assets: [PHAsset]) -> [PhotoDayGroup] {
        grouped(assets, by: .day).map { PhotoDayGroup(day: $0.0, assets: $0.1) }
    }

    /// Groups assets by the start of a day, month or year, newest first.
    /// Keys come from the calendar, so the work is O(n).
    static func grouped(_ assets: [PHAsset], by component: Calendar.Component) -> [(Date, [PHAsset])] {
        let calendar = Calendar.current
        var groups: [Date: [PHAsset]] = [:]

        for asset in assets {
            guard let date = asset.creationDate else { continue }
            let parts: DateComponents
            switch component {
            case .year:
                parts = calendar.dateComponents([.year], from: date)
            case .month:
                parts = calendar.dateComponents([.year, .month], from: date)
            default:
                parts = calendar.dateComponents([.year, .month, .day], from: date)
            }
            let start = calendar.date(from: parts) ?? calendar.startOfDay(for: date)
            groups[start, default: []].append(asset)
        }

        return groups.keys.sorted(by: >).map { ($0, groups[$0] ?? []) }
    }
}

// MARK: - Thumbnail

struct PhotoThumbnail: View {
    let asset: PHAsset
    let library: PhotoLibraryStore

    @State private var image: UIImage?

    var body: some View {
        ZStack {
            Color(white: 0.10)

            if let image = image {
                Image(uiImage: image)
                    .resizable()
                    .scaledToFill()
            } else {
                Image(systemName: "photo")
                    .font(.system(size: 18))
                    .foregroundColor(Color.white.opacity(0.18))
            }

            if asset.mediaType == .video {
                HStack(spacing: 3) {
                    Image(systemName: "play.fill")
                        .font(.system(size: 8))
                    Text(PhotoFormat.duration(asset.duration))
                        .font(.system(size: 9, weight: .semibold))
                }
                .foregroundColor(.white)
                .padding(.horizontal, 5)
                .padding(.vertical, 3)
                .background(Capsule().fill(Color.black.opacity(0.45)))
                .padding(5)
                .frame(maxWidth: .infinity, maxHeight: .infinity, alignment: .bottomLeading)
            }

            if asset.isFavorite {
                Image(systemName: "heart.fill")
                    .font(.system(size: 9))
                    .foregroundColor(.white)
                    .padding(4)
                    .background(Circle().fill(Color.black.opacity(0.35)))
                    .padding(5)
                    .frame(maxWidth: .infinity, maxHeight: .infinity, alignment: .bottomTrailing)
            }
        }
        .onAppear {
            guard image == nil else { return }
            library.image(for: asset, target: CGSize(width: 320, height: 320)) { loaded in
                image = loaded
            }
        }
    }
}

// MARK: - Viewer

struct PhotoViewer: View {
    let asset: PHAsset
    let library: PhotoLibraryStore
    var onClose: () -> Void

    @State private var image: UIImage?
    @State private var player: AVPlayer?
    @State private var videoURL: URL?
    @State private var isFavorite: Bool
    @State private var showShare = false
    @State private var showInfo = false

    init(asset: PHAsset, library: PhotoLibraryStore, onClose: @escaping () -> Void) {
        self.asset = asset
        self.library = library
        self.onClose = onClose
        _isFavorite = State(initialValue: asset.isFavorite)
    }

    var body: some View {
        ZStack {
            Color.black.ignoresSafeArea()

            if asset.mediaType == .video {
                if let player = player {
                    VideoPlayer(player: player)
                        .ignoresSafeArea()
                        .onAppear { player.play() }
                } else {
                    ProgressView().tint(.white)
                }
            } else if let image = image {
                Image(uiImage: image)
                    .resizable()
                    .scaledToFit()
                    .ignoresSafeArea()
            } else {
                ProgressView().tint(.white)
            }

            VStack {
                topBar
                Spacer()
                bottomBar
            }
        }
        .onAppear {
            if asset.mediaType == .video {
                loadVideo()
            } else {
                library.image(for: asset, target: CGSize(width: 1600, height: 1600)) { loaded in
                    image = loaded
                }
            }
        }
        .onDisappear { player?.pause() }
        .sheet(isPresented: $showShare) {
            if asset.mediaType == .video, let url = videoURL {
                ActivityView(items: [url])
            } else if let image = image {
                ActivityView(items: [image])
            }
        }
        .sheet(isPresented: $showInfo) {
            PhotoInfoSheet(asset: asset)
        }
    }

    private var topBar: some View {
        HStack(spacing: 10) {
            Button(action: onClose) {
                circleIcon("chevron.left")
            }

            Spacer()

            Button {
                toggleFavorite()
            } label: {
                circleIcon(isFavorite ? "heart.fill" : "heart",
                           tint: isFavorite ? Color(red: 1.0, green: 0.30, blue: 0.36) : .white)
            }

            Button {
                showShare = true
            } label: {
                circleIcon("square.and.arrow.up")
            }

            Button {
                showInfo = true
            } label: {
                circleIcon("info.circle")
            }
        }
        .padding(.horizontal, 16)
        .padding(.top, 56)
    }

    private var bottomBar: some View {
        VStack(spacing: 4) {
            if let date = asset.creationDate {
                Text(date.formatted(date: .long, time: .shortened))
                    .font(.system(size: 12, weight: .medium))
                    .foregroundColor(.white.opacity(0.7))
            }

            Text(asset.mediaType == .video
                 ? "\(PhotoFormat.duration(asset.duration)) · Video"
                 : "\(asset.pixelWidth) × \(asset.pixelHeight)")
                .font(.system(size: 11))
                .foregroundColor(.white.opacity(0.45))
        }
        .padding(.bottom, 34)
    }

    private func loadVideo() {
        let options = PHVideoRequestOptions()
        options.isNetworkAccessAllowed = true
        options.deliveryMode = .automatic
        PHImageManager.default().requestAVAsset(forVideo: asset, options: options) { avAsset, _, _ in
            DispatchQueue.main.async {
                if let urlAsset = avAsset as? AVURLAsset {
                    videoURL = urlAsset.url
                    player = AVPlayer(url: urlAsset.url)
                }
            }
        }
    }

    private func toggleFavorite() {
        library.toggleFavorite(asset) { value in
            isFavorite = value
        }
    }

    private func circleIcon(_ name: String, tint: Color = .white) -> some View {
        Image(systemName: name)
            .font(.system(size: 16, weight: .semibold))
            .foregroundColor(tint)
            .frame(width: 36, height: 36)
            .background(Circle().fill(Color.black.opacity(0.35)))
    }
}

// MARK: - Places

struct PhotoPlacesView: View {
    let assets: [PHAsset]
    var onSelect: (PHAsset) -> Void

    @State private var region: MKCoordinateRegion

    init(assets: [PHAsset], onSelect: @escaping (PHAsset) -> Void) {
        let located = assets.filter { $0.location != nil }
        self.assets = located
        self.onSelect = onSelect
        let first = located.first?.location?.coordinate
            ?? CLLocationCoordinate2D(latitude: 37.3349, longitude: -122.0090)
        _region = State(initialValue: MKCoordinateRegion(
            center: first,
            span: MKCoordinateSpan(latitudeDelta: 0.08, longitudeDelta: 0.08)
        ))
    }

    private var pins: [PhotoPin] {
        assets.compactMap { asset in
            guard let location = asset.location else { return nil }
            return PhotoPin(asset: asset, coordinate: location.coordinate)
        }
    }

    var body: some View {
        Group {
            if pins.isEmpty {
                VStack(spacing: 10) {
                    Image(systemName: "map")
                        .font(.system(size: 34))
                        .foregroundColor(.white.opacity(0.3))
                    Text("No Places")
                        .font(.system(size: 17, weight: .semibold))
                        .foregroundColor(.white.opacity(0.6))
                    Text("Photos with a location appear on this map.")
                        .font(.system(size: 13))
                        .foregroundColor(.white.opacity(0.35))
                }
                .frame(maxWidth: .infinity, maxHeight: .infinity)
                .padding(.top, 100)
            } else {
                Map(coordinateRegion: $region, annotationItems: pins) { pin in
                    MapAnnotation(coordinate: pin.coordinate) {
                        Button {
                            onSelect(pin.asset)
                        } label: {
                            Image(systemName: "photo.fill")
                                .font(.system(size: 12, weight: .bold))
                                .foregroundColor(.white)
                                .frame(width: 30, height: 30)
                                .background(Circle().fill(Color(red: 0.98, green: 0.55, blue: 0.25)))
                                .overlay(Circle().strokeBorder(Color.white, lineWidth: 2))
                        }
                        .buttonStyle(.plain)
                    }
                }
                .ignoresSafeArea()
                .padding(.top, 100)
            }
        }
    }
}

struct PhotoPin: Identifiable {
    var id: String { asset.localIdentifier }
    let asset: PHAsset
    let coordinate: CLLocationCoordinate2D
}

// MARK: - Info sheet

struct PhotoInfoSheet: View {
    let asset: PHAsset

    @Environment(\.dismiss) private var dismiss

    var body: some View {
        NavigationView {
            List {
                row("Date", asset.creationDate?.formatted(date: .long, time: .shortened) ?? "Unknown")
                row("Size", "\(asset.pixelWidth) × \(asset.pixelHeight)")
                row("Type", typeText)
                if asset.mediaType == .video {
                    row("Duration", PhotoFormat.duration(asset.duration))
                }
                if let location = asset.location {
                    row("Location", String(format: "%.4f, %.4f",
                                           location.coordinate.latitude,
                                           location.coordinate.longitude))
                }
                row("Favorite", asset.isFavorite ? "Yes" : "No")
            }
            .navigationTitle("Info")
            .toolbar {
                ToolbarItem(placement: .navigationBarTrailing) {
                    Button("Done") { dismiss() }
                }
            }
        }
    }

    private var typeText: String {
        switch asset.mediaType {
        case .image: return "Photo"
        case .video: return "Video"
        case .audio: return "Audio"
        default: return "Unknown"
        }
    }

    private func row(_ title: String, _ value: String) -> some View {
        HStack {
            Text(title)
            Spacer()
            Text(value)
                .foregroundColor(.secondary)
                .multilineTextAlignment(.trailing)
        }
    }
}

// MARK: - Share sheet

struct ActivityView: UIViewControllerRepresentable {
    let items: [Any]

    func makeUIViewController(context: Context) -> UIActivityViewController {
        UIActivityViewController(activityItems: items, applicationActivities: nil)
    }

    func updateUIViewController(_ uiViewController: UIActivityViewController, context: Context) {}
}
