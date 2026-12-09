import SwiftUI
import Combine
import UIKit
import Photos
import UIKit

/// The real photo library from the phone, laid out like the iOS Photos grid.
struct PhotosAppView: View {
    @EnvironmentObject private var os: NewOSState
    @StateObject private var library = PhotoLibraryStore()
    @State private var selected: PHAsset?

    private let columns = Array(repeating: GridItem(.flexible(), spacing: 2), count: 3)

    var body: some View {
        ZStack {
            Color.black.ignoresSafeArea()

            if library.isAuthorized {
                scrollContent
                if let asset = selected {
                    PhotoViewer(asset: asset, library: library) {
                        withAnimation(NewOSTheme.panel) { selected = nil }
                    }
                    .zIndex(2)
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
        .onAppear { library.requestIfNeeded() }
        .onReceive(NotificationCenter.default.publisher(for: UIApplication.didBecomeActiveNotification)) { _ in
            library.requestIfNeeded()
        }
    }

    private var header: some View {
        HStack(alignment: .center) {
            Text("Library")
                .font(.system(size: 32, weight: .bold))
                .foregroundColor(.white)
            Spacer()
            Button(action: { os.goHome() }) {
                Image(systemName: "house.fill")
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
            LinearGradient(colors: [Color.black.opacity(0.75), Color.black.opacity(0)],
                           startPoint: .top, endPoint: .bottom)
        )
    }

    private var scrollContent: some View {
        ScrollView {
            LazyVGrid(columns: columns, spacing: 2) {
                ForEach(library.assets, id: \.localIdentifier) { asset in
                    Button {
                        withAnimation(NewOSTheme.panel) { selected = asset }
                    } label: {
                        PhotoThumbnail(asset: asset, library: library)
                            .aspectRatio(1, contentMode: .fill)
                            .clipped()
                    }
                    .buttonStyle(.plain)
                }
            }
            .padding(.top, 100)
            .padding(.bottom, 60)
        }
    }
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
                HStack {
                    Button(action: onClose) {
                        Image(systemName: "chevron.left")
                            .font(.system(size: 17, weight: .semibold))
                            .foregroundColor(.white)
                            .frame(width: 34, height: 34)
                            .background(Circle().fill(Color.white.opacity(0.16)))
                    }
                    .buttonStyle(IconButtonStyle())
                    Spacer()
                    if let date = asset.creationDate {
                        Text(date.formatted(date: .abbreviated, time: .shortened))
                            .font(.system(size: 12, weight: .medium))
                            .foregroundColor(.white.opacity(0.7))
                    }
                    Spacer()
                    Color.clear.frame(width: 34, height: 34)
                }
                .padding(.horizontal, 16)
                .padding(.top, 56)
                Spacer()
            }
        }
        .onAppear {
            library.image(for: asset, target: CGSize(width: 1400, height: 1400)) { loaded in
                image = loaded
            }
        }
    }
}
