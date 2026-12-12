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
            return PhotoFormat.grouped(library.assets, by: .year).map { group in
                AssetSection(id: group.0,
                             title: String(calendar.component(.year, from: group.0)),
                             assets: group.1)
            }

        case .months:
            return PhotoFormat.grouped(library.assets, by: .month).map { group in
                AssetSection(id: group.0,
                             title: group.0.formatted(.dateTime.month(.wide).year()),
                             assets: group.1)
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
