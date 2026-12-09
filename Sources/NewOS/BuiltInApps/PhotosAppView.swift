import SwiftUI
import Combine
import UIKit
import Photos
import AVKit
import MapKit

/// The real photo library from the phone, with the four iOS Photos tabs:
/// Library, For You, Albums and Search.
struct PhotosAppView: View {
    @EnvironmentObject private var os: NewOSState
    @StateObject private var library = PhotoLibraryStore()

    @State private var tab: PhotosTab = .library
    @State private var selected: PHAsset?
    @State private var album: PhotoAlbum?
    @State private var showPlaces = false
    @State private var query = ""
    @State private var filter: PhotoFilter = .all
    @State private var libraryMode: LibraryMode = .all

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
            if library.isAuthorized && album == nil && !showPlaces && selected == nil {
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
            if album != nil || showPlaces {
                Button {
                    withAnimation(NewOSTheme.panel) {
                        album = nil
                        showPlaces = false
                    }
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
        if showPlaces { return "Places" }
        if let album = album { return album.name }
        return tab.title
    }

    // MARK: - Content

    @ViewBuilder
    private var content: some View {
        if showPlaces {
            PhotoPlacesView(assets: library.assets) { asset in
                withAnimation(NewOSTheme.panel) { selected = asset }
            }
        } else if let album = album {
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

    // MARK: - Library

    private var libraryGrid: some View {
        ScrollView(showsIndicators: false) {
            VStack(spacing: 14) {
                Picker("Library", selection: $libraryMode) {
                    ForEach(LibraryMode.allCases) { mode in
                        Text(mode.title).tag(mode)
                    }
                }
                .pickerStyle(.segmented)
                .padding(.horizontal, 16)

                if library.assets.isEmpty {
                    emptyLibrary
                } else {
                    ForEach(librarySections) { section in
                        VStack(alignment: .leading, spacing: 6) {
                            HStack {
                                Text(section.title)
                                    .font(.system(size: 17, weight: .semibold))
                                    .foregroundColor(.white)
                                Spacer()
                                Text("\(section.assets.count)")
                                    .font(.system(size: 12))
                                    .foregroundColor(.white.opacity(0.4))
                            }
                            .padding(.horizontal, 16)

                            LazyVGrid(columns: columns, spacing: 2) {
                                ForEach(section.assets, id: \.localIdentifier) { asset in
                                    thumbnailButton(asset)
                                }
                            }
                        }
                    }
                }
            }
            .padding(.top, 100)
            .padding(.bottom, 110)
        }
    }

    private var emptyLibrary: some View {
        VStack(spacing: 10) {
            Image(systemName: "photo.on.rectangle.angled")
                .font(.system(size: 34))
                .foregroundColor(.white.opacity(0.3))
            Text("No Photos")
                .font(.system(size: 17, weight: .semibold))
                .foregroundColor(.white.opacity(0.6))
            Text("Photos you take or save appear here.")
                .font(.system(size: 13))
                .foregroundColor(.white.opacity(0.35))
        }
        .frame(maxWidth: .infinity)
        .padding(.top, 60)
    }

    private var librarySections: [AssetSection] {
        let calendar = Calendar.current

        switch libraryMode {
        case .all:
            return [AssetSection(id: "all", title: "All Photos", assets: library.assets)]

        case .years:
            var groups: [Int: [PHAsset]] = [:]
            for asset in library.assets {
                guard let date = asset.creationDate else { continue }
                groups[calendar.component(.year, from: date), default: []].append(asset)
            }
            return groups.keys.sorted(by: >).map { year in
                AssetSection(id: "\(year)", title: String(year), assets: groups[year] ?? [])
            }

        case .months:
            var groups: [(Date, [PHAsset])] = []
            for asset in library.assets {
                guard let date = asset.creationDate else { continue }
                let comps = calendar.dateComponents([.year, .month], from: date)
                let key = calendar.date(from: comps) ?? date
                if let index = groups.firstIndex(where: { calendar.isDate($0.0, equalTo: key, toGranularity: .month) }) {
                    groups[index].1.append(asset)
                } else {
                    groups.append((key, [asset]))
                }
            }
            return groups.sorted { $0.0 > $1.0 }.map { group in
                AssetSection(id: "\(group.0.timeIntervalSince1970)",
                             title: group.0.formatted(.dateTime.month(.wide).year()),
                             assets: group.1)
            }

        case .days:
            var groups: [(Date, [PHAsset])] = []
            for asset in library.assets {
                guard let date = asset.creationDate else { continue }
                let key = calendar.startOfDay(for: date)
                if let index = groups.firstIndex(where: { $0.0 == key }) {
                    groups[index].1.append(asset)
                } else {
                    groups.append((key, [asset]))
                }
            }
            return groups.sorted { $0.0 > $1.0 }.map { group in
                AssetSection(id: "\(group.0.timeIntervalSince1970)",
                             title: group.0.formatted(date: .complete, time: .omitted),
                             assets: group.1)
            }
        }
    }

    private func albumGrid(_ album: PhotoAlbum) -> some View {
        ScrollView(showsIndicators: false) {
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
        ScrollView(showsIndicators: false) {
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
        ScrollView(showsIndicators: false) {
            VStack(alignment: .leading, spacing: 24) {
                placesRow
                albumSection("Utilities", albums: mediaAlbums)
                albumSection("Years", albums: yearAlbums)
            }
            .padding(.top, 100)
            .padding(.bottom, 110)
        }
    }

    private var locatedAssets: [PHAsset] {
        library.assets.filter { $0.location != nil }
    }

    private var placesRow: some View {
        VStack(alignment: .leading, spacing: 8) {
            Text("Places")
                .font(.system(size: 20, weight: .bold))
                .foregroundColor(.white)
                .padding(.horizontal, 16)

            Button {
                withAnimation(NewOSTheme.panel) { showPlaces = true }
            } label: {
                HStack(spacing: 12) {
                    ZStack {
                        RoundedRectangle(cornerRadius: 8, style: .continuous)
                            .fill(
                                LinearGradient(colors: [Color(red: 0.36, green: 0.72, blue: 0.42),
                                                        Color(red: 0.20, green: 0.52, blue: 0.86)],
                                               startPoint: .topLeading, endPoint: .bottomTrailing)
                            )
                            .frame(width: 56, height: 56)
                        Image(systemName: "map.fill")
                            .font(.system(size: 22))
                            .foregroundColor(.white)
                    }

                    VStack(alignment: .leading, spacing: 2) {
                        Text("Places")
                            .font(.system(size: 16, weight: .medium))
                            .foregroundColor(.white)
                        Text("\(locatedAssets.count) photos on a map")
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

                TextField("Search photos, videos, dates", text: $query)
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

            if query.isEmpty {
                Text("Try “video”, “favorite”, “screenshot” or a year.")
                    .font(.system(size: 11))
                    .foregroundColor(.white.opacity(0.35))
                    .frame(maxWidth: .infinity, alignment: .leading)
                    .padding(.horizontal, 16)
            }

            ScrollView(showsIndicators: false) {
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

        let text = query.trimmingCharacters(in: .whitespacesAndNewlines).lowercased()
        guard !text.isEmpty else { return assets }

        return assets.filter { asset in
            if let date = asset.creationDate {
                let long = date.formatted(date: .long, time: .omitted).lowercased()
                let abbreviated = date.formatted(date: .abbreviated, time: .omitted).lowercased()
                let year = String(Calendar.current.component(.year, from: date))
                if long.contains(text) || abbreviated.contains(text) || year.contains(text) {
                    return true
                }
            }
            if asset.isFavorite && matches(text, "favorite") { return true }
            if asset.mediaType == .video && matches(text, "video") { return true }
            if asset.mediaType == .image && matches(text, "photo") { return true }
            if asset.mediaSubtypes.contains(.photoScreenshot) && matches(text, "screenshot") { return true }
            if asset.mediaSubtypes.contains(.photoLive) && matches(text, "live") { return true }
            if asset.mediaSubtypes.contains(.photoPanorama) && matches(text, "panorama") { return true }
            if asset.mediaSubtypes.contains(.photoHDR) && matches(text, "hdr") { return true }
            if asset.mediaSubtypes.contains(.photoDepthEffect) && matches(text, "portrait") { return true }
            if asset.mediaSubtypes.contains(.videoHighFrameRate) && matches(text, "slow") { return true }
            if asset.mediaSubtypes.contains(.videoTimelapse) && matches(text, "timelapse") { return true }
            return false
        }
    }

    private func matches(_ query: String, _ keyword: String) -> Bool {
        query.contains(keyword) || keyword.contains(query)
    }

    // MARK: - Tab bar

    private var tabBar: some View {
        HStack(spacing: 0) {
            ForEach(PhotosTab.allCases) { item in
                Button {
                    withAnimation(NewOSTheme.panel) {
                        tab = item
                        album = nil
                        showPlaces = false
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

private struct PhotoAlbum: Identifiable {
    var id: String { name }
    let name: String
    let assets: [PHAsset]
}

private struct AssetSection: Identifiable {
    let id: String
    let title: String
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
                HStack(spacing: 3) {
                    Image(systemName: "play.fill")
                        .font(.system(size: 8))
                    Text(durationText)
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

    private var durationText: String {
        let total = Int(asset.duration.rounded())
        return String(format: "%d:%02d", total / 60, total % 60)
    }
}

// MARK: - Viewer

private struct PhotoViewer: View {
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
                 ? "\(durationText) · Video"
                 : "\(asset.pixelWidth) × \(asset.pixelHeight)")
                .font(.system(size: 11))
                .foregroundColor(.white.opacity(0.45))
        }
        .padding(.bottom, 34)
    }

    private var durationText: String {
        let total = Int(asset.duration.rounded())
        return String(format: "%d:%02d", total / 60, total % 60)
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

private struct PhotoPlacesView: View {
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

private struct PhotoPin: Identifiable {
    var id: String { asset.localIdentifier }
    let asset: PHAsset
    let coordinate: CLLocationCoordinate2D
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
                if asset.mediaType == .video {
                    row("Duration", durationText)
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

    private var durationText: String {
        let total = Int(asset.duration.rounded())
        return String(format: "%d:%02d", total / 60, total % 60)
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
