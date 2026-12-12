import SwiftUI
import Combine
import UIKit
import Photos

/// The real photo library from the phone, with the four iOS Photos tabs:
/// Library, For You, Albums and Search. The tabs live in `PhotosTabs.swift`.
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
        .onAppear { refreshAccess() }
        .onReceive(NotificationCenter.default.publisher(for: UIApplication.didBecomeActiveNotification)) { _ in
            refreshAccess()
        }
    }

    /// Loads the library when access exists. It never starts the system prompt
    /// on its own: the Continue button asks, so no dialog surprises the user.
    private func refreshAccess() {
        library.status = PHPhotoLibrary.authorizationStatus(for: .readWrite)
        if library.isAuthorized { library.requestIfNeeded() }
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
            PhotosAlbumGrid(album: album, library: library) { asset in
                withAnimation(NewOSTheme.panel) { selected = asset }
            }
        } else {
            switch tab {
            case .library:
                PhotosLibraryTab(library: library, mode: $libraryMode) { asset in
                    withAnimation(NewOSTheme.panel) { selected = asset }
                }
            case .forYou:
                PhotosForYouTab(library: library) { asset in
                    withAnimation(NewOSTheme.panel) { selected = asset }
                }
            case .albums:
                PhotosAlbumsTab(
                    library: library,
                    onOpenAlbum: { chosen in
                        withAnimation(NewOSTheme.panel) { album = chosen }
                    },
                    onOpenPlaces: {
                        withAnimation(NewOSTheme.panel) { showPlaces = true }
                    }
                )
            case .search:
                PhotosSearchTab(library: library, query: $query, filter: $filter) { asset in
                    withAnimation(NewOSTheme.panel) { selected = asset }
                }
            }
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
