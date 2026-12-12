import SwiftUI
import MediaPlayer
import AVKit
import AVFoundation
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

                    CCVolumeSlider()
                        .frame(width: 80)

                    VStack(spacing: 10) {
                        HStack(spacing: 10) {
                            CCToggle(symbolName: "moon.fill",
                                     isOn: os.isDarkMode,
                                     tint: Color(red: 0.34, green: 0.38, blue: 1.00)) {
                                os.toggleDarkMode()
                            }
                            CCToggle(symbolName: "flashlight.off.fill",
                                     isOn: os.isFlashlightOn,
                                     tint: Color(white: 0.90)) {
                                os.toggleFlashlight()
                                Torch.set(os.isFlashlightOn)
                            }
                        }
                        HStack(spacing: 10) {
                            CCToggle(symbolName: "timer",
                                     isOn: os.timerIsRunning,
                                     tint: Color(red: 1.00, green: 0.58, blue: 0.12)) {
                                os.open(.clock)
                            }
                            CCToggle(symbolName: "plus.forwardslash.minus",
                                     isOn: false,
                                     tint: Color(red: 1.00, green: 0.58, blue: 0.12)) {
                                os.open(.calculator)
                            }
                        }
                    }
                    .frame(maxWidth: .infinity)
                }
                .frame(height: 200)

                mirroringPill

                Spacer(minLength: 0)

                IOSHomeIndicator()
                    .padding(.bottom, 2)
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
            Color.black.opacity(0.50)
        }
        .ignoresSafeArea()
    }

    // MARK: - Connectivity

    private var connectivityModule: some View {
        CCModule {
            VStack(spacing: 8) {
                                HStack(spacing: 8) {
                    CCConnectivityCircle(symbol: "airplane") {
                        openSettings()
                    }
                    CCConnectivityCircle(symbol: "antenna.radiowaves.left.and.right") {
                        openSettings()
                    }
                }
                HStack(spacing: 8) {
                    CCConnectivityCircle(symbol: "wifi") {
                        openSettings()
                    }
                    CCConnectivityCircle(symbol: "bluetooth") {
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

    /// The real AirPlay route picker. It lists the devices that iOS reports.
    private var mirroringPill: some View {
        HStack(spacing: 10) {
            Image(systemName: "airplayvideo")
                .font(.system(size: 17, weight: .semibold))
                .foregroundColor(.white)
            Text("AirPlay")
                .font(.system(size: 13, weight: .medium))
                .foregroundColor(.white)
            Spacer()
            RoutePickerView()
                .frame(width: 44, height: 30)
        }
        .padding(.leading, 14)
        .padding(.trailing, 6)
        .frame(height: 54)
        .background(
            RoundedRectangle(cornerRadius: 26, style: .continuous)
                .fill(Color.white.opacity(0.12))
        )
        .overlay(
            RoundedRectangle(cornerRadius: 26, style: .continuous)
                .strokeBorder(Color.white.opacity(0.10), lineWidth: 0.5)
        )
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
            .background(Color.white.opacity(0.10))
            .background(GlassBackground(dark: true))
            .clipShape(RoundedRectangle(cornerRadius: 30, style: .continuous))
            .overlay(
                RoundedRectangle(cornerRadius: 30, style: .continuous)
                    .strokeBorder(Color.black.opacity(0.26), lineWidth: 1.4)
            )
            .overlay(
                RoundedRectangle(cornerRadius: 30, style: .continuous)
                    .strokeBorder(
                        LinearGradient(
                            colors: [Color.white.opacity(0.26),
                                     Color.white.opacity(0.03),
                                     Color.white.opacity(0.14)],
                            startPoint: .topLeading,
                            endPoint: .bottomTrailing
                        ),
                        lineWidth: 0.8
                    )
            )
    }
}

// MARK: - Connectivity circle

/// iOS does not let an app read the Wi-Fi or Bluetooth power state, so these
/// circles are honest shortcuts: they open Settings and never show a fake state.
private struct CCConnectivityCircle: View {
    let symbol: String
    var action: () -> Void

    var body: some View {
        Button(action: action) {
            Group {
                if symbol == "bluetooth" {
                    BluetoothRune()
                        .stroke(Color.white.opacity(0.9),
                                style: StrokeStyle(lineWidth: 2, lineCap: .round, lineJoin: .round))
                        .frame(width: 16, height: 25)
                } else {
                    Image(systemName: symbol)
                        .font(.system(size: 19, weight: .semibold))
                        .foregroundColor(Color.white.opacity(0.9))
                }
            }
            .frame(width: 52, height: 52)
            .background(
                Circle()
                    .fill(Color.white.opacity(0.14))
            )
        }
        .buttonStyle(IconButtonStyle())
    }
}

/// SF Symbols has no Bluetooth mark on iOS 15, so draw the rune by hand.
private struct BluetoothRune: Shape {
    func path(in rect: CGRect) -> Path {
        let w = rect.width
        let h = rect.height
        var path = Path()
        path.move(to: CGPoint(x: rect.minX + w * 0.18, y: rect.minY + h * 0.26))
        path.addLine(to: CGPoint(x: rect.minX + w * 0.82, y: rect.minY + h * 0.68))
        path.addLine(to: CGPoint(x: rect.minX + w * 0.50, y: rect.minY + h * 0.94))
        path.addLine(to: CGPoint(x: rect.minX + w * 0.50, y: rect.minY + h * 0.06))
        path.addLine(to: CGPoint(x: rect.minX + w * 0.82, y: rect.minY + h * 0.32))
        path.addLine(to: CGPoint(x: rect.minX + w * 0.18, y: rect.minY + h * 0.74))
        return path
    }
}

/// The real AirPlay route picker.
private struct RoutePickerView: UIViewRepresentable {
    func makeUIView(context: Context) -> AVRoutePickerView {
        let view = AVRoutePickerView()
        view.tintColor = .white
        view.activeTintColor = UIColor(red: 0.35, green: 0.62, blue: 1.0, alpha: 1.0)
        view.prioritizesVideoDevices = true
        return view
    }

    func updateUIView(_ uiView: AVRoutePickerView, context: Context) {}
}

// MARK: - Slider

private struct CCSlider: View {
    let symbolName: String
    let value: Double
    var onChange: (Double) -> Void

    var body: some View {
        GeometryReader { geo in
            let inset: CGFloat = 5
            let usable = max(1, geo.size.height - inset * 2)
            let fill = usable * CGFloat(min(1, max(0, value)))

            ZStack(alignment: .bottom) {
                RoundedRectangle(cornerRadius: 26, style: .continuous)
                    .fill(Color.white.opacity(0.12))

                RoundedRectangle(cornerRadius: 21, style: .continuous)
                    .fill(
                        LinearGradient(colors: [Color.white, Color(white: 0.88)],
                                       startPoint: .top, endPoint: .bottom)
                    )
                    .frame(height: max(0, fill))
                    .padding(inset)

                VStack {
                    Spacer()
                    Image(systemName: symbolName)
                        .font(.system(size: 19, weight: .semibold))
                        .foregroundColor(fill > usable * 0.34
                                         ? Color.black.opacity(0.55)
                                         : Color.white.opacity(0.88))
                        .padding(.bottom, 15)
                }
            }
            .clipShape(RoundedRectangle(cornerRadius: 26, style: .continuous))
            .overlay(
                RoundedRectangle(cornerRadius: 26, style: .continuous)
                    .strokeBorder(Color.white.opacity(0.12), lineWidth: 0.6)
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

// MARK: - Volume

/// A vertical volume slider. It reads the real system volume and writes it
/// back through the media player slider, so it matches the hardware buttons.
final class SystemVolume: ObservableObject {
    @Published private(set) var value: Double = 0.5

    private let writer = MPVolumeView(frame: CGRect(x: 0, y: 0, width: 200, height: 32))
    private var observation: NSKeyValueObservation?

    init() {
        let session = AVAudioSession.sharedInstance()
        try? session.setActive(true)
        value = Double(session.outputVolume)
        observation = session.observe(\.outputVolume, options: [.new]) { [weak self] session, _ in
            let level = Double(session.outputVolume)
            DispatchQueue.main.async {
                self?.value = level
            }
        }
        attachWriter()
    }

    deinit {
        writer.removeFromSuperview()
    }

    /// The media player only exists when it is in a window, so park it off
    /// screen. The system slider then accepts our writes.
    private func attachWriter() {
        guard let scene = UIApplication.shared.connectedScenes.first as? UIWindowScene,
              let window = scene.windows.first else { return }
        writer.frame = CGRect(x: -3000, y: -3000, width: 200, height: 32)
        window.addSubview(writer)
    }

    func set(_ newValue: Double) {
        let clamped = min(1, max(0, newValue))
        value = clamped
        if let slider = volumeSlider {
            slider.value = Float(clamped)
        }
    }

    private var volumeSlider: UISlider? {
        writer.layoutIfNeeded()
        return writer.subviews.compactMap { $0 as? UISlider }.first
    }
}

private struct CCVolumeSlider: View {
    @StateObject private var volume = SystemVolume()

    var body: some View {
        GeometryReader { geo in
            let inset: CGFloat = 5
            let usable = max(1, geo.size.height - inset * 2)
            let fill = usable * CGFloat(min(1, max(0, volume.value)))

            ZStack(alignment: .bottom) {
                RoundedRectangle(cornerRadius: 26, style: .continuous)
                    .fill(Color.white.opacity(0.12))

                RoundedRectangle(cornerRadius: 21, style: .continuous)
                    .fill(
                        LinearGradient(colors: [Color.white, Color(white: 0.86)],
                                       startPoint: .top, endPoint: .bottom)
                    )
                    .frame(height: max(0, fill))
                    .padding(inset)

                VStack {
                    Spacer()
                    Image(systemName: "speaker.wave.2.fill")
                        .font(.system(size: 17, weight: .semibold))
                        .foregroundColor(fill > usable * 0.34
                                         ? Color.black.opacity(0.55)
                                         : Color.white.opacity(0.88))
                        .padding(.bottom, 16)
                }
            }
            .clipShape(RoundedRectangle(cornerRadius: 26, style: .continuous))
            .overlay(
                RoundedRectangle(cornerRadius: 26, style: .continuous)
                    .strokeBorder(Color.white.opacity(0.12), lineWidth: 0.6)
            )
            .contentShape(Rectangle())
            .gesture(
                DragGesture(minimumDistance: 0)
                    .onChanged { gesture in
                        volume.set(1 - Double(gesture.location.y / max(1, geo.size.height)))
                    }
            )
        }
    }
}

// MARK: - Toggle

private struct CCToggle: View {
    let symbolName: String
    let isOn: Bool
    let tint: Color
    var action: () -> Void

    var body: some View {
        Button(action: action) {
            ZStack {
                RoundedRectangle(cornerRadius: 26, style: .continuous)
                    .fill(Color.white.opacity(0.10))

                Image(systemName: symbolName)
                    .font(.system(size: 20, weight: .semibold))
                    .foregroundColor(isOn ? .white : Color.white.opacity(0.92))
                    .frame(width: 46, height: 46)
                    .background(
                        Circle()
                            .fill(isOn ? tint.opacity(0.95) : Color.white.opacity(0.14))
                    )
            }
            .overlay(
                RoundedRectangle(cornerRadius: 26, style: .continuous)
                    .strokeBorder(Color.black.opacity(0.24), lineWidth: 1.2)
            )
            .overlay(
                RoundedRectangle(cornerRadius: 26, style: .continuous)
                    .strokeBorder(
                        LinearGradient(
                            colors: [Color.white.opacity(0.24),
                                     Color.white.opacity(0.03),
                                     Color.white.opacity(0.12)],
                            startPoint: .topLeading,
                            endPoint: .bottomTrailing
                        ),
                        lineWidth: 0.7
                    )
            )
            .frame(maxWidth: .infinity, maxHeight: .infinity)
        }
        .buttonStyle(IconButtonStyle())
    }
}
