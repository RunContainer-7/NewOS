import SwiftUI
import UIKit

// MARK: - Wallpaper model

/// One iOS 27 wallpaper treatment. The artwork is the real layered-glass
/// wallpaper; the other presets only change its colour and light.
struct WallpaperStyle: Identifiable, Equatable {
    var id: Int
    var name: String
    var saturation: Double = 1
    var hue: Double = 0
    var brightness: Double = 0
    var overlay: Color = .clear
    var overlayOpacity: Double = 0
    var accent: Color

    static let defaultStyle = WallpaperStyle.all[0]

    static let all: [WallpaperStyle] = [
        WallpaperStyle(
            id: 0,
            name: "Blue",
            accent: Color(red: 0.55, green: 0.88, blue: 1.00)
        ),
        WallpaperStyle(
            id: 1,
            name: "Dark Blue",
            saturation: 0.92,
            brightness: -0.10,
            overlay: Color.black,
            overlayOpacity: 0.16,
            accent: Color(red: 0.32, green: 0.62, blue: 1.00)
        ),
        WallpaperStyle(
            id: 2,
            name: "Gold",
            saturation: 0.78,
            hue: 155,
            brightness: -0.04,
            overlay: Color(red: 1.00, green: 0.65, blue: 0.30),
            overlayOpacity: 0.20,
            accent: Color(red: 1.00, green: 0.76, blue: 0.38)
        ),
        WallpaperStyle(
            id: 3,
            name: "Ink",
            saturation: 0,
            brightness: -0.06,
            overlay: Color.black,
            overlayOpacity: 0.24,
            accent: Color(red: 0.78, green: 0.82, blue: 0.90)
        )
    ]
}

// MARK: - Wallpaper artwork

/// Loads the bundled iOS 27 wallpaper once. It works in the Xcode build and
/// in a SwiftPM build, so the Home Screen always has the real artwork.
enum WallpaperImage {
    static let blue: UIImage? = {
        if let image = UIImage(named: "WallpaperBlue.jpg") { return image }
        if let url = Bundle.main.url(forResource: "WallpaperBlue", withExtension: "jpg"),
           let image = UIImage(contentsOfFile: url.path) {
            return image
        }
        #if SWIFT_PACKAGE
        if let url = Bundle.module.url(forResource: "WallpaperBlue", withExtension: "jpg"),
           let image = UIImage(contentsOfFile: url.path) {
            return image
        }
        #endif
        return nil
    }()
}

// MARK: - Wallpaper view

/// The iOS 27 Home Screen wallpaper: layered glass petals with a slow drift,
/// like the real system wallpaper. A gradient is the fallback if the asset
/// cannot load.
struct MeshWallpaperView: View {
    let style: WallpaperStyle
    var animationEnabled: Bool = true

    @State private var drift: CGFloat = 0

    var body: some View {
        GeometryReader { geo in
            ZStack {
                if let image = WallpaperImage.blue {
                    Image(uiImage: image)
                        .resizable()
                        .scaledToFill()
                        .frame(width: geo.size.width, height: geo.size.height)
                        .saturation(style.saturation)
                        .hueRotation(.degrees(style.hue))
                        .brightness(style.brightness)
                        .overlay(style.overlay.opacity(style.overlayOpacity))
                        .scaleEffect(1.07)
                        .offset(x: (drift - 0.5) * 9, y: (drift - 0.5) * 12)
                        .clipped()
                } else {
                    LinearGradient(
                        colors: [Color(red: 0.16, green: 0.49, blue: 0.80),
                                 Color(red: 0.04, green: 0.22, blue: 0.46),
                                 Color(red: 0.01, green: 0.08, blue: 0.20)],
                        startPoint: .top,
                        endPoint: .bottom
                    )
                }

                // A light top scrim and a soft bottom shade, like iOS puts
                // behind the status bar and the Home indicator.
                LinearGradient(
                    stops: [
                        .init(color: Color.black.opacity(0.16), location: 0.0),
                        .init(color: Color.clear, location: 0.16),
                        .init(color: Color.clear, location: 0.80),
                        .init(color: Color.black.opacity(0.14), location: 1.0)
                    ],
                    startPoint: .top,
                    endPoint: .bottom
                )
            }
            .frame(width: geo.size.width, height: geo.size.height)
            .clipped()
        }
        .ignoresSafeArea()
        .onAppear {
            guard animationEnabled else { return }
            withAnimation(.easeInOut(duration: 26).repeatForever(autoreverses: true)) {
                drift = 1
            }
        }
    }
}

// MARK: - Wallpaper thumbnail

/// The same wallpaper at thumbnail size. Used by Settings and the picker.
struct WallpaperThumbnail: View {
    let style: WallpaperStyle

    var body: some View {
        GeometryReader { geo in
            Group {
                if let image = WallpaperImage.blue {
                    Image(uiImage: image)
                        .resizable()
                        .scaledToFill()
                        .frame(width: geo.size.width, height: geo.size.height)
                        .saturation(style.saturation)
                        .hueRotation(.degrees(style.hue))
                        .brightness(style.brightness)
                        .overlay(style.overlay.opacity(style.overlayOpacity))
                } else {
                    LinearGradient(colors: [Color(red: 0.16, green: 0.49, blue: 0.80),
                                            Color(red: 0.01, green: 0.08, blue: 0.20)],
                                   startPoint: .top,
                                   endPoint: .bottom)
                }
            }
            .frame(width: geo.size.width, height: geo.size.height)
            .clipped()
            .clipShape(RoundedRectangle(cornerRadius: 20, style: .continuous))
        }
    }
}
