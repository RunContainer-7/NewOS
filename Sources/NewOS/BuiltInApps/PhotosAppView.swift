import SwiftUI
import Combine
import UIKit
import Photos

/// The real photo library from the phone, with the four iOS Photos tabs:
/// Library, For You, Albums and Search.
struct PhotosAppView: View {
    @EnvironmentObject private var os: NewOSState
    @StateObject private var library = PhotoLibraryStore()

    @State private var tab: PhotosTab = .library
    @State private var selected: PHAsset?
    @State private var album: PhotoAlbum?
    @State private var query = ""
    @State private var filter: PhotoFilter = .all

    private let columns = Array(repeating: GridItem(.flexible(), spacing: 2), count: 3)

    var body: some View {
        ZStack {
            Color.black.ignoresSafeArea()

            if library.isAuthorized {
                content

                if let asset = selected {
                    PhotoViewer(asset: asset, library: library) {
                        withAnimation(NewOSTheme.panel) { selected = nil }
                    }
                    .zIndex(3)
                }
            } else if library.isDenied {
                PermissionNotice(
                    symbol: "photo.on.rectangle.angled",
                    title: "Allow Access to Photos",
                    message: "NewOS shows your library in its Photos app. You can change this later in Settings.",
                    isDenied: true
                ) {}
            } else {
                PermissionNotice(
                    symbol: "photo.on.rectangle.angled",
                    title: "Photos",
                    message: "NewOS shows your library in its Photos app. Your photos stay on this phone.",
                    buttonTitle: "Continue"
                ) {
                    library.requestIfNeeded()
                }
            }
        }
        .environment(\.colorScheme, .dark)
        .overlay(alignment: .top) { header }
        .overlay(alignment: .bottom) {
            if library.isAuthorized && album == nil && selected == nil {
                tabBar
            }
        }
        .onAppear { library.requestIfNeeded() }
        .onReceive(NotificationCenter.default.publisher(for: UIApplication.didBecomeActiveNotification)) { _ in
            library.requestIfNeeded()
        }
    }

    // MARK: - Header

    private var header: some View {
        HStack(spacing: 10) {
            if album != nil {
                Button {
                    withAnimation(NewOSTheme.panel) { album = nil }
                } label: {
                    Image(systemName: "chevron.left")
                        .font(.system(size: 14, weight: .semibold))
                        .foregroundColor(.white)
                        .frame(width: 30, height: 30)
                        .background(Circle().fill(Color.white.opacity(0.14)))
                }
                .buttonStyle(IconButtonStyle())
            }

            Text(headerTitle)
                .font(.system(size: 32, weight: .bold))
                .foregroundColor(.white)
                .lineLimit(1)

            Spacer()

            Button {
                os.goHome()
            } label: {
                Image(systemName: "chevron.down")
                    .font(.system(size: 12, weight: .semibold))
                    .foregroundColor(.white.opacity(0.85))
                    .frame(width: 30, height: 30)
                    .background(Circle().fill(Color.white.opacity(0.14)))
            }
            .buttonStyle(IconButtonStyle())
        }
        .padding(.horizontal, 20)
        .padding(.top, 62)
        .padding(.bottom, 8)
        .background(
            LinearGradient(colors: [Color.black.opacity(0.80), Color.black.opacity(0)],
                           startPoint: .top, endPoint: .bottom)
        )
    }

    private var headerTitle: String {
        if let album = album { return album.name }
        return tab.title
    }

    // MARK: - Content

    @ViewBuilder
    private var content: some View {
        if let album = album {
            albumGrid(album)
        } else {
            switch tab {
            case .library:
                libraryGrid
            case .forYou:
                forYou
            case .albums:
                albums
            case .search:
                search
            }
        }
    }

    private var libraryGrid: some View {
        ScrollView {
            LazyVGrid(columns: columns, spacing: 2) {
                ForEach(library.assets, id: \.localIdentifier) { asset in
                    thumbnailButton(asset)
                }
            }
            .padding(.top, 100)
            .padding(.bottom, 110)
        }
    }

    private func albumGrid(_ album: PhotoAlbum) -> some View {
        ScrollView {
            LazyVGrid(columns: columns, spacing: 2) {
                ForEach(album.assets, id: \.localIdentifier) { asset in
                    thumbnailButton(asset)
                }
            }
            .padding(.top, 100)
            .padding(.bottom, 40)
        }
    }

    private func thumbnailButton(_ asset: PHAsset) -> some View {
        Button {
            withAnimation(NewOSTheme.panel) { selected = asset }
        } label: {
            PhotoThumbnail(asset: asset, library: library)
                .aspectRatio(1, contentMode: .fill)
                .clipped()
        }
        .buttonStyle(.plain)
    }

    // MARK: - For You

    private var forYou: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 22) {
                if let hero = library.assets.first {
                    Button {
                        selected = hero
                    } label: {
                        PhotoThumbnail(asset: hero, library: library)
                            .frame(height: 300)
                            .frame(maxWidth: .infinity)
                            .clipped()
                            .clipShape(RoundedRectangle(cornerRadius: 18, style: .continuous))
                            .overlay(alignment: .bottomLeading) {
                                VStack(alignment: .leading, spacing: 2) {
                                    Text("RECENT HIGHLIGHT")
                                        .font(.system(size: 10, weight: .semibold))
                                        .kerning(0.6)
                                        .foregroundColor(.white.opacity(0.7))
                                    Text(hero.creationDate?.formatted(date: .long, time: .omitted) ?? "Today")
                                        .font(.system(size: 17, weight: .semibold))
                                        .foregroundColor(.white)
                                }
                                .padding(14)
                            }
                    }
                    .buttonStyle(.plain)
                    .padding(.horizontal, 16)
                }

                if !recentDays.isEmpty {
                    section("Recent Days") {
                        VStack(spacing: 14) {
                            ForEach(recentDays) { group in
                                VStack(spacing: 6) {
                                    HStack {
                                        Text(group.day.formatted(date: .abbreviated, time: .omitted))
                                            .font(.system(size: 14, weight: .semibold))
                                            .foregroundColor(.white)
                                        Spacer()
                                        Text("\(group.assets.count)")
                                            .font(.system(size: 12))
                                            .foregroundColor(.white.opacity(0.4))
                                    }
                                    .padding(.horizontal, 16)

                                    horizontalRow(group.assets)
                                }
                            }
                        }
                    }
                }

                if !videos.isEmpty {
                    section("Videos") { horizontalRow(videos) }
                }

                if !favorites.isEmpty {
                    section("Favorites") { horizontalRow(favorites) }
                }

                if library.assets.isEmpty {
                    Text("No Photos")
                        .font(.system(size: 15, weight: .medium))
                        .foregroundColor(.white.opacity(0.45))
                        .frame(maxWidth: .infinity)
                        .padding(.top, 70)
                }
            }
            .padding(.top, 100)
            .padding(.bottom, 110)
        }
    }

    private func section<Content: View>(_ title: String,
                                        @ViewBuilder content: () -> Content) -> some View {
        VStack(alignment: .leading, spacing: 10) {
            Text(title)
                .font(.system(size: 20, weight: .bold))
                .foregroundColor(.white)
                .padding(.horizontal, 16)
            content()
        }
    }

    private func horizontalRow(_ assets: [PHAsset]) -> some View {
        ScrollView(.horizontal, showsIndicators: false) {
            HStack(spacing: 3) {
                ForEach(assets.prefix(16), id: \.localIdentifier) { asset in
                    Button {
                        selected = asset
                    } label: {
                        PhotoThumbnail(asset: asset, library: library)
                            .frame(width: 108, height: 108)
                            .clipped()
                    }
                    .buttonStyle(.plain)
                }
            }
            .padding(.horizontal, 16)
        }
    }

    private struct DayGroup: Identifiable {
        var id: Date { day }
        let day: Date
        let assets: [PHAsset]
    }

    private var recentDays: [DayGroup] {
        let calendar = Calendar.current
        var groups: [(Date, [PHAsset])] = []

        for asset in library.assets {
            guard let date = asset.creationDate else { continue }
            let day = calendar.startOfDay(for: date)
            if let index = groups.firstIndex(where: { $0.0 == day }) {
                groups[index].1.append(asset)
            } else {
                groups.append((day, [asset]))
            }
        }

        return groups.prefix(7).map { DayGroup(day: $0.0, assets: $0.1) }
    }

    private var videos: [PHAsset] {
        library.assets.filter { $0.mediaType == .video }
    }

    private var favorites: [PHAsset] {
        library.assets.filter { $0.isFavorite }
    }

    // MARK: - Albums

    private var albums: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 24) {
                albumSection("Media Types", albums: mediaAlbums)
                albumSection("Years", albums: yearAlbums)
            }
            .padding(.top, 100)
            .padding(.bottom, 110)
        }
    }

    private var mediaAlbums: [PhotoAlbum] {
        let photos = library.assets.filter { $0.mediaType == .image }
        let videos = library.assets.filter { $0.mediaType == .video }
        let live = library.assets.filter { $0.mediaSubtypes.contains(.photoLive) }
        let screenshots = library.assets.filter { $0.mediaSubtypes.contains(.photoScreenshot) }
        let favorites = library.assets.filter { $0.isFavorite }

        return [
            PhotoAlbum(name: "Photos", assets: photos),
            PhotoAlbum(name: "Videos", assets: videos),
            PhotoAlbum(name: "Live Photos", assets: live),
            PhotoAlbum(name: "Screenshots", assets: screenshots),
            PhotoAlbum(name: "Favorites", assets: favorites)
        ].filter { !$0.assets.isEmpty }
    }

    private var yearAlbums: [PhotoAlbum] {
        let calendar = Calendar.current
        var groups: [Int: [PHAsset]] = [:]

        for asset in library.assets {
            guard let date = asset.creationDate else { continue }
            let year = calendar.component(.year, from: date)
            groups[year, default: []].append(asset)
        }

        return groups.keys.sorted(by: >).map { year in
            PhotoAlbum(name: String(year), assets: groups[year] ?? [])
        }
    }

    private func albumSection(_ title: String, albums: [PhotoAlbum]) -> some View {
        VStack(alignment: .leading, spacing: 8) {
            Text(title)
                .font(.system(size: 20, weight: .bold))
                .foregroundColor(.white)
                .padding(.horizontal, 16)

            VStack(spacing: 0) {
                ForEach(albums) { album in
                    Button {
                        withAnimation(NewOSTheme.panel) { self.album = album }
                    } label: {
                        HStack(spacing: 12) {
                            if let first = album.assets.first {
                                PhotoThumbnail(asset: first, library: library)
                                    .frame(width: 56, height: 56)
                                    .clipShape(RoundedRectangle(cornerRadius: 8, style: .continuous))
                            } else {
                                RoundedRectangle(cornerRadius: 8, style: .continuous)
                                    .fill(Color.white.opacity(0.08))
                                    .frame(width: 56, height: 56)
                            }

                            VStack(alignment: .leading, spacing: 2) {
                                Text(album.name)
                                    .font(.system(size: 16, weight: .medium))
                                    .foregroundColor(.white)
                                Text("\(album.assets.count)")
                                    .font(.system(size: 12))
                                    .foregroundColor(.white.opacity(0.45))
                            }

                            Spacer()

                            Image(systemName: "chevron.right")
                                .font(.system(size: 12, weight: .semibold))
                                .foregroundColor(.white.opacity(0.3))
                        }
                        .padding(.horizontal, 16)
                        .padding(.vertical, 8)
                        .contentShape(Rectangle())
                    }
                    .buttonStyle(.plain)

                    Divider()
                        .background(Color.white.opacity(0.10))
                        .padding(.leading, 84)
                }
            }
        }
    }

    // MARK: - Search

    private var search: some View {
        VStack(spacing: 12) {
            HStack(spacing: 6) {
                Image(systemName: "magnifyingglass")
                    .font(.system(size: 14, weight: .semibold))
                    .foregroundColor(.white.opacity(0.5))

                TextField("Search by date", text: $query)
                    .font(.system(size: 16))
                    .foregroundColor(.white)
                    .textInputAutocapitalization(.never)
                    .disableAutocorrection(true)

                if !query.isEmpty {
                    Button {
                        query = ""
                    } label: {
                        Image(systemName: "xmark.circle.fill")
                            .foregroundColor(.white.opacity(0.4))
                    }
                }
            }
            .padding(.horizontal, 10)
            .frame(height: 38)
            .background(
                RoundedRectangle(cornerRadius: 10, style: .continuous)
                    .fill(Color.white.opacity(0.12))
            )
            .padding(.horizontal, 16)

            HStack(spacing: 8) {
                ForEach(PhotoFilter.allCases) { item in
                    Button {
                        filter = item
                    } label: {
                        Text(item.title)
                            .font(.system(size: 12, weight: .medium))
                            .foregroundColor(filter == item ? .black : .white)
                            .padding(.horizontal, 12)
                            .padding(.vertical, 7)
                            .background(
                                Capsule().fill(filter == item ? Color.white : Color.white.opacity(0.12))
                            )
                    }
                    .buttonStyle(.plain)
                }
                Spacer()
            }
            .padding(.horizontal, 16)

            ScrollView {
                LazyVGrid(columns: columns, spacing: 2) {
                    ForEach(filteredAssets, id: \.localIdentifier) { asset in
                        thumbnailButton(asset)
                    }
                }
                .padding(.bottom, 110)
            }
            .padding(.top, 4)
        }
        .padding(.top, 100)
    }

    private var filteredAssets: [PHAsset] {
        var assets = library.assets

        switch filter {
        case .all:
            break
        case .photos:
            assets = assets.filter { $0.mediaType == .image }
        case .videos:
            assets = assets.filter { $0.mediaType == .video }
        case .favorites:
            assets = assets.filter { $0.isFavorite }
        }

        let text = query.trimmingCharacters(in: .whitespacesAndNewlines)
        guard !text.isEmpty else { return assets }

        return assets.filter { asset in
            guard let date = asset.creationDate else { return false }
            return date.formatted(date: .long, time: .omitted).localizedCaseInsensitiveContains(text)
                || date.formatted(date: .abbreviated, time: .omitted).localizedCaseInsensitiveContains(text)
        }
    }

    // MARK: - Tab bar

    private var tabBar: some View {
        HStack(spacing: 0) {
            ForEach(PhotosTab.allCases) { item in
                Button {
                    withAnimation(NewOSTheme.panel) {
                        tab = item
                        album = nil
                    }
                } label: {
                    VStack(spacing: 3) {
                        Image(systemName: item.symbol)
                            .font(.system(size: 20, weight: .regular))
                        Text(item.title)
                            .font(.system(size: 10, weight: .medium))
                    }
                    .foregroundColor(tab == item ? .white : Color.white.opacity(0.45))
                    .frame(maxWidth: .infinity)
                }
                .buttonStyle(.plain)
            }
        }
        .padding(.horizontal, 10)
        .padding(.top, 10)
        .padding(.bottom, 26)
        .background(
            RoundedRectangle(cornerRadius: 26, style: .continuous)
                .fill(.ultraThinMaterial)
                .environment(\.colorScheme, .dark)
                .opacity(0.95)
                .overlay(
                    RoundedRectangle(cornerRadius: 26, style: .continuous)
                        .strokeBorder(Color.white.opacity(0.10), lineWidth: 0.5)
                )
        )
        .padding(.horizontal, 16)
        .padding(.bottom, 4)
    }
}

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

private struct PhotoAlbum: Identifiable {
    var id: String { name }
    let name: String
    let assets: [PHAsset]
}

// MARK: - Thumbnail

private struct PhotoThumbnail: View {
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
                Image(systemName: "video.fill")
                    .font(.system(size: 11))
                    .foregroundColor(.white)
                    .padding(4)
                    .background(Circle().fill(Color.black.opacity(0.4)))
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

private struct PhotoViewer: View {
    let asset: PHAsset
    let library: PhotoLibraryStore
    var onClose: () -> Void

    @State private var image: UIImage?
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

            if let image = image {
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
            library.image(for: asset, target: CGSize(width: 1600, height: 1600)) { loaded in
                image = loaded
            }
        }
        .sheet(isPresented: $showShare) {
            if let image = image {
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

            Text("\(asset.pixelWidth) × \(asset.pixelHeight)" + (asset.mediaType == .video ? " · Video" : ""))
                .font(.system(size: 11))
                .foregroundColor(.white.opacity(0.45))
        }
        .padding(.bottom, 34)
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

// MARK: - Info sheet

private struct PhotoInfoSheet: View {
    let asset: PHAsset

    @Environment(\.dismiss) private var dismiss

    var body: some View {
        NavigationView {
            List {
                row("Date", asset.creationDate?.formatted(date: .long, time: .shortened) ?? "Unknown")
                row("Size", "\(asset.pixelWidth) × \(asset.pixelHeight)")
                row("Type", typeText)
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
