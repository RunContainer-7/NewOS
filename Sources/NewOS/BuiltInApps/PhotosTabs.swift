import SwiftUI
import Photos

// MARK: - Shared grid cell

struct PhotoGridCell: View {
    let asset: PHAsset
    let library: PhotoLibraryStore
    var action: () -> Void

    var body: some View {
        Button(action: action) {
            PhotoThumbnail(asset: asset, library: library)
                .aspectRatio(1, contentMode: .fill)
                .clipped()
        }
        .buttonStyle(.plain)
    }
}

// MARK: - Library tab

struct PhotosLibraryTab: View {
    @ObservedObject var library: PhotoLibraryStore
    @Binding var mode: LibraryMode
    var onSelect: (PHAsset) -> Void

    private let columns = Array(repeating: GridItem(.flexible(), spacing: 2), count: 3)

    var body: some View {
        ScrollView(showsIndicators: false) {
            VStack(spacing: 14) {
                Picker("Library", selection: $mode) {
                    ForEach(LibraryMode.allCases) { item in
                        Text(item.title).tag(item)
                    }
                }
                .pickerStyle(.segmented)
                .padding(.horizontal, 16)

                if library.assets.isEmpty {
                    empty
                } else {
                    ForEach(sections) { section in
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
                                    PhotoGridCell(asset: asset, library: library) {
                                        onSelect(asset)
                                    }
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

    private var empty: some View {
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

    private var sections: [AssetSection] {
        let calendar = Calendar.current

        switch mode {
        case .all:
            return [AssetSection(id: Date.distantPast, title: "All Photos", assets: library.assets)]

        case .years:
            var groups: [Int: [PHAsset]] = [:]
            for asset in library.assets {
                guard let date = asset.creationDate else { continue }
                groups[calendar.component(.year, from: date), default: []].append(asset)
            }
            return groups.keys.sorted(by: >).map { year in
                let start = calendar.date(from: DateComponents(year: year, month: 1, day: 1)) ?? Date.distantPast
                return AssetSection(id: start, title: String(year), assets: groups[year] ?? [])
            }

        case .months:
            return PhotoFormat.byDay(library.assets).reduce(into: [AssetSection]()) { sections, group in
                let month = calendar.date(from: calendar.dateComponents([.year, .month], from: group.day)) ?? group.day
                if let index = sections.firstIndex(where: {
                    calendar.isDate($0.id, equalTo: month, toGranularity: .month)
                }) {
                    sections[index] = AssetSection(id: sections[index].id,
                                                   title: sections[index].title,
                                                   assets: sections[index].assets + group.assets)
                } else {
                    sections.append(AssetSection(id: month,
                                                 title: month.formatted(.dateTime.month(.wide).year()),
                                                 assets: group.assets))
                }
            }

        case .days:
            return PhotoFormat.byDay(library.assets).map { group in
                AssetSection(id: group.day,
                             title: group.day.formatted(date: .complete, time: .omitted),
                             assets: group.assets)
            }
        }
    }
}

// MARK: - Album grid

struct PhotosAlbumGrid: View {
    let album: PhotoAlbum
    let library: PhotoLibraryStore
    var onSelect: (PHAsset) -> Void

    private let columns = Array(repeating: GridItem(.flexible(), spacing: 2), count: 3)

    var body: some View {
        ScrollView(showsIndicators: false) {
            LazyVGrid(columns: columns, spacing: 2) {
                ForEach(album.assets, id: \.localIdentifier) { asset in
                    PhotoGridCell(asset: asset, library: library) {
                        onSelect(asset)
                    }
                }
            }
            .padding(.top, 100)
            .padding(.bottom, 40)
        }
    }
}

// MARK: - For You tab

struct PhotosForYouTab: View {
    @ObservedObject var library: PhotoLibraryStore
    var onSelect: (PHAsset) -> Void

    var body: some View {
        ScrollView(showsIndicators: false) {
            VStack(alignment: .leading, spacing: 22) {
                if let hero = library.assets.first {
                    Button {
                        onSelect(hero)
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
                        onSelect(asset)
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

    private var recentDays: [PhotoDayGroup] {
        Array(PhotoFormat.byDay(library.assets).prefix(7))
    }

    private var videos: [PHAsset] {
        library.assets.filter { $0.mediaType == .video }
    }

    private var favorites: [PHAsset] {
        library.assets.filter { $0.isFavorite }
    }
}

// MARK: - Albums tab

struct PhotosAlbumsTab: View {
    @ObservedObject var library: PhotoLibraryStore
    var onOpenAlbum: (PhotoAlbum) -> Void
    var onOpenPlaces: () -> Void

    var body: some View {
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

            Button(action: onOpenPlaces) {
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
            groups[calendar.component(.year, from: date), default: []].append(asset)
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
                        onOpenAlbum(album)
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
}

// MARK: - Search tab

struct PhotosSearchTab: View {
    @ObservedObject var library: PhotoLibraryStore
    @Binding var query: String
    @Binding var filter: PhotoFilter
    var onSelect: (PHAsset) -> Void

    private let columns = Array(repeating: GridItem(.flexible(), spacing: 2), count: 3)

    var body: some View {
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
                        PhotoGridCell(asset: asset, library: library) {
                            onSelect(asset)
                        }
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
}
