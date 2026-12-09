import SwiftUI
import MediaPlayer
import UIKit

/// Control Center in the iOS 26 style: glass modules over a blurred wallpaper,
/// a round connectivity cluster, tall white sliders and compact toggles.
struct ControlCenterView: View {
    @EnvironmentObject private var os: NewOSState
    @EnvironmentObject private var music: MusicStore

    @State private var dragUp: CGFloat = 0

    var body: some View {
        ZStack {
            background

            VStack(spacing: 10) {
                IOSStatusBar()
                    .padding(.top, 10)

                Color.clear.frame(height: 6)

                HStack(alignment: .top, spacing: 10) {
                    connectivityModule
                    mediaModule
                }
                .frame(height: 172)

                HStack(alignment: .top, spacing: 10) {
                    CCSlider(symbolName: "sun.max.fill",
                             value: os.brightness) { value in
                        os.brightness = value
                    }
                    .frame(width: 80)

                    SystemVolumeSlider()
                        .frame(width: 190, height: 80)
                        .rotationEffect(.degrees(-90))
                        .frame(width: 80, height: 190)

                    VStack(spacing: 10) {
                        CCToggle(symbolName: "moon.fill",
                                 isOn: os.isDarkMode,
                                 tint: Color(red: 0.36, green: 0.34, blue: 0.98)) {
                            os.toggleDarkMode()
                        }
                        CCToggle(symbolName: "flashlight.off.fill",
                                 isOn: os.isFlashlightOn,
                                 tint: Color(white: 0.92)) {
                            os.toggleFlashlight()
                            Torch.set(os.isFlashlightOn)
                        }
                    }
                    .frame(maxWidth: .infinity)
                }
                .frame(height: 190)

                mirroringPill

                Spacer(minLength: 0)

                HStack(spacing: 6) {
                    ForEach(0..<2, id: \.self) { index in
                        Circle()
                            .fill(Color.white.opacity(index == 0 ? 0.92 : 0.35))
                            .frame(width: 7, height: 7)
                    }
                }
                .padding(.bottom, 22)
            }
            .padding(.horizontal, 16)
            .offset(y: dragUp)
        }
        .gesture(
            DragGesture(minimumDistance: 12)
                .onChanged { value in
                    dragUp = min(0, value.translation.height)
                }
                .onEnded { value in
                    withAnimation(NewOSTheme.panel) { dragUp = 0 }
                    if value.translation.height < -70 || value.predictedEndTranslation.height < -140 {
                        os.setControlCenter(false)
                    }
                }
        )
        .ignoresSafeArea()
        .transition(.move(edge: .top).combined(with: .opacity))
    }

    private func openSettings() {
        guard let url = URL(string: UIApplication.openSettingsURLString) else { return }
        UIApplication.shared.open(url)
    }

    // MARK: - Background

    private var background: some View {
        ZStack {
            MeshWallpaperView(style: os.wallpaperStyle, animationEnabled: false)
                .blur(radius: 38, opaque: true)
            Color.black.opacity(0.28)
        }
        .ignoresSafeArea()
    }

    // MARK: - Connectivity

    private var connectivityModule: some View {
        CCModule {
            VStack(spacing: 8) {
                HStack(spacing: 8) {
                    CCConnectivityCircle(symbol: "airplane",
                                         isOn: os.airplaneMode,
                                         tint: Color(red: 1.00, green: 0.58, blue: 0.16)) {
                        openSettings()
                    }
                    CCConnectivityCircle(symbol: "antenna.radiowaves.left.and.right",
                                         isOn: !os.airplaneMode,
                                         tint: Color(red: 0.20, green: 0.78, blue: 0.35)) {
                        openSettings()
                    }
                }
                HStack(spacing: 8) {
                    CCConnectivityCircle(symbol: "wifi",
                                         isOn: os.wifiEnabled,
                                         tint: Color(red: 0.20, green: 0.52, blue: 1.00)) {
                        openSettings()
                    }
                    CCConnectivityCircle(symbol: "bluetooth",
                                         isOn: os.bluetoothEnabled,
                                         tint: Color(red: 0.20, green: 0.52, blue: 1.00)) {
                        openSettings()
                    }
                }
            }
        }
    }

    // MARK: - Media

    private var mediaModule: some View {
        CCModule {
            VStack(spacing: 8) {
                if music.hasItem {
                    HStack(spacing: 9) {
                        Group {
                            if let artwork = music.artwork {
                                Image(uiImage: artwork).resizable().scaledToFill()
                            } else {
                                RoundedRectangle(cornerRadius: 8, style: .continuous)
                                    .fill(Color.white.opacity(0.16))
                                    .overlay(Image(systemName: "music.note")
                                        .font(.system(size: 16))
                                        .foregroundColor(.white.opacity(0.7)))
                            }
                        }
                        .frame(width: 40, height: 40)
                        .clipShape(RoundedRectangle(cornerRadius: 8, style: .continuous))

                        VStack(alignment: .leading, spacing: 1) {
                            Text(music.title)
                                .font(.system(size: 12, weight: .semibold))
                                .foregroundColor(.white)
                                .lineLimit(1)
                            Text(music.artist)
                                .font(.system(size: 10))
                                .foregroundColor(.white.opacity(0.6))
                                .lineLimit(1)
                        }
                        Spacer(minLength: 0)
                    }
                } else {
                    VStack(spacing: 4) {
                        Image(systemName: "music.note")
                            .font(.system(size: 22, weight: .medium))
                            .foregroundColor(.white.opacity(0.45))
                        Text("Not Playing")
                            .font(.system(size: 11, weight: .medium))
                            .foregroundColor(.white.opacity(0.55))
                    }
                    .frame(maxWidth: .infinity, maxHeight: .infinity)
                }

                HStack(spacing: 18) {
                    Button(action: music.previous) {
                        Image(systemName: "backward.fill")
                            .font(.system(size: 15))
                            .foregroundColor(.white.opacity(music.hasItem ? 0.95 : 0.3))
                    }
                    Button(action: music.playPause) {
                        Image(systemName: music.isPlaying ? "pause.fill" : "play.fill")
                            .font(.system(size: 19))
                            .foregroundColor(.white.opacity(music.hasItem ? 0.95 : 0.3))
                    }
                    Button(action: music.next) {
                        Image(systemName: "forward.fill")
                            .font(.system(size: 15))
                            .foregroundColor(.white.opacity(music.hasItem ? 0.95 : 0.3))
                    }
                }
                .padding(.bottom, 2)
            }
            .contentShape(Rectangle())
            .onTapGesture {
                os.open(.music)
            }
        }
    }

    // MARK: - Mirroring

    private var mirroringPill: some View {
        Button {
            os.toggleScreenMirroring()
        } label: {
            HStack(spacing: 10) {
                Image(systemName: "rectangle.on.rectangle")
                    .font(.system(size: 17, weight: .semibold))
                    .foregroundColor(.white)
                Text(os.screenMirroring ? "Screen Mirroring On" : "Screen Mirroring")
                    .font(.system(size: 13, weight: .medium))
                    .foregroundColor(.white)
                Spacer()
                Image(systemName: "airplayvideo")
                    .font(.system(size: 15, weight: .semibold))
                    .foregroundColor(os.screenMirroring ? Color(red: 0.35, green: 0.62, blue: 1.0) : .white.opacity(0.55))
            }
            .padding(.horizontal, 14)
            .frame(height: 54)
            .background(
                RoundedRectangle(cornerRadius: 26, style: .continuous)
                    .fill(Color.white.opacity(os.screenMirroring ? 0.20 : 0.12))
            )
            .overlay(
                RoundedRectangle(cornerRadius: 26, style: .continuous)
                    .strokeBorder(Color.white.opacity(0.10), lineWidth: 0.5)
            )
        }
        .buttonStyle(IconButtonStyle())
    }
}

// MARK: - Module container

private struct CCModule<Content: View>: View {
    let content: Content

    init(@ViewBuilder content: () -> Content) {
        self.content = content()
    }

    var body: some View {
        content
            .padding(10)
            .frame(maxWidth: .infinity, maxHeight: .infinity)
            .background(
                RoundedRectangle(cornerRadius: 28, style: .continuous)
                    .fill(Color.white.opacity(0.12))
            )
            .overlay(
                RoundedRectangle(cornerRadius: 28, style: .continuous)
                    .strokeBorder(Color.white.opacity(0.10), lineWidth: 0.5)
            )
    }
}

// MARK: - Connectivity circle

private struct CCConnectivityCircle: View {
    let symbol: String
    let isOn: Bool
    let tint: Color
    var action: () -> Void

    var body: some View {
        Button(action: action) {
            Image(systemName: symbol)
                .font(.system(size: 19, weight: .semibold))
                .foregroundColor(isOn ? .white : Color.white.opacity(0.85))
                .frame(width: 52, height: 52)
                .background(
                    Circle()
                        .fill(isOn ? tint : Color.white.opacity(0.14))
                )
        }
        .buttonStyle(IconButtonStyle())
    }
}

// MARK: - Slider

private struct CCSlider: View {
    let symbolName: String
    let value: Double
    var onChange: (Double) -> Void

    var body: some View {
        GeometryReader { geo in
            ZStack(alignment: .bottom) {
                RoundedRectangle(cornerRadius: 26, style: .continuous)
                    .fill(Color.white.opacity(0.14))

                RoundedRectangle(cornerRadius: 26, style: .continuous)
                    .fill(Color.white.opacity(0.92))
                    .frame(height: max(36, geo.size.height * min(1, max(0, value))))

                VStack {
                    Spacer()
                    Image(systemName: symbolName)
                        .font(.system(size: 19, weight: .semibold))
                        .foregroundColor(Color.black.opacity(0.55))
                        .padding(.bottom, 14)
                }
            }
            .clipShape(RoundedRectangle(cornerRadius: 26, style: .continuous))
            .overlay(
                RoundedRectangle(cornerRadius: 26, style: .continuous)
                    .strokeBorder(Color.white.opacity(0.10), lineWidth: 0.5)
            )
            .contentShape(Rectangle())
            .gesture(
                DragGesture(minimumDistance: 0)
                    .onChanged { gesture in
                        let newValue = 1 - gesture.location.y / geo.size.height
                        onChange(min(1, max(0, newValue)))
                    }
            )
        }
    }
}

// MARK: - System volume

private struct SystemVolumeSlider: UIViewRepresentable {
    func makeUIView(context: Context) -> MPVolumeView {
        let view = MPVolumeView()
        view.showsRouteButton = false
        view.tintColor = .white
        return view
    }

    func updateUIView(_ uiView: MPVolumeView, context: Context) {}
}

// MARK: - Toggle

private struct CCToggle: View {
    let symbolName: String
    let isOn: Bool
    let tint: Color
    var action: () -> Void

    var body: some View {
        Button(action: action) {
            Image(systemName: symbolName)
                .font(.system(size: 21, weight: .semibold))
                .foregroundColor(isOn ? .white : Color.white.opacity(0.85))
                .frame(maxWidth: .infinity, maxHeight: .infinity)
                .background(
                    RoundedRectangle(cornerRadius: 26, style: .continuous)
                        .fill(isOn ? tint.opacity(0.85) : Color.white.opacity(0.14))
                )
                .overlay(
                    RoundedRectangle(cornerRadius: 26, style: .continuous)
                        .strokeBorder(Color.white.opacity(0.10), lineWidth: 0.5)
                )
        }
        .buttonStyle(IconButtonStyle())
    }
}
