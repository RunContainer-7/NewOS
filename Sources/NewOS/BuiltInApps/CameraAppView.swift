import SwiftUI

/// A simulated camera. NewOS does not request camera access, so this view
/// renders a glassy viewfinder and a shutter that behaves like the real one.
struct CameraAppView: View {
    @EnvironmentObject private var os: NewOSState
    @Environment(\.glassDarkMode) private var darkMode

    @State private var zoom: CGFloat = 1
    @State private var isVideoMode = false
    @State private var flashOpacity: Double = 0
    @State private var captureCount: Int = 0
    @State private var isRecording = false
    @State private var recordingSeconds: Int = 0

    var body: some View {
        AppScaffold(title: "Camera", subtitle: "Simulated viewfinder", showsHomeButton: false) {
            ZStack {
                viewfinder

                VStack {
                    topControls
                    Spacer()
                    bottomControls
                }
                .padding(.horizontal, 18)
                .padding(.bottom, 6)

                Color.white
                    .opacity(flashOpacity)
                    .allowsHitTesting(false)
                    .ignoresSafeArea()
            }
        }
    }

    // MARK: Viewfinder

    private var viewfinder: some View {
        ZStack {
            LinearGradient(
                colors: [Color(red: 0.07, green: 0.10, blue: 0.18),
                         Color(red: 0.13, green: 0.18, blue: 0.30),
                         Color(red: 0.04, green: 0.06, blue: 0.12)],
                startPoint: .topLeading,
                endPoint: .bottomTrailing
            )

            Circle()
                .fill(
                    RadialGradient(colors: [Color(red: 1.0, green: 0.72, blue: 0.40).opacity(0.75),
                                            Color(red: 1.0, green: 0.55, blue: 0.35).opacity(0.0)],
                                   center: .center,
                                   startRadius: 0,
                                   endRadius: 160)
                )
                .frame(width: 320, height: 320)
                .blur(radius: 24)
                .offset(x: -80, y: 120)

            Circle()
                .fill(
                    RadialGradient(colors: [Color(red: 0.35, green: 0.60, blue: 1.0).opacity(0.55),
                                            Color(red: 0.35, green: 0.60, blue: 1.0).opacity(0.0)],
                                   center: .center,
                                   startRadius: 0,
                                   endRadius: 140)
                )
                .frame(width: 300, height: 300)
                .blur(radius: 30)
                .offset(x: 90, y: -140)

            gridOverlay

            VStack {
                Spacer()
                focusReticle
                Spacer()
            }
        }
        .clipShape(RoundedRectangle(cornerRadius: 26, style: .continuous))
        .overlay(
            RoundedRectangle(cornerRadius: 26, style: .continuous)
                .strokeBorder(Color.white.opacity(0.14), lineWidth: 1)
        )
        .padding(.horizontal, 12)
        .scaleEffect(zoom)
        .animation(NewOSTheme.springy, value: zoom)
    }

    private var gridOverlay: some View {
        GeometryReader { geo in
            ZStack {
                ForEach(1..<3, id: \.self) { index in
                    Rectangle()
                        .fill(Color.white.opacity(0.10))
                        .frame(width: 1)
                        .offset(x: geo.size.width * CGFloat(index) / 3 - geo.size.width / 2)

                    Rectangle()
                        .fill(Color.white.opacity(0.10))
                        .frame(height: 1)
                        .offset(y: geo.size.height * CGFloat(index) / 3 - geo.size.height / 2)
                }
            }
        }
        .allowsHitTesting(false)
    }

    private var focusReticle: some View {
        RoundedRectangle(cornerRadius: 6, style: .continuous)
            .strokeBorder(Color(red: 1.0, green: 0.85, blue: 0.35), lineWidth: 1.4)
            .frame(width: 74, height: 74)
            .opacity(0.85)
    }

    // MARK: Top controls

    private var topControls: some View {
        HStack(spacing: 10) {
            if captureCount > 0 {
                Text("\(captureCount) captured")
                    .font(.system(size: 10, weight: .semibold))
                    .foregroundColor(.white)
                    .padding(.horizontal, 10)
                    .padding(.vertical, 6)
                    .liquidGlass(cornerRadius: 14, interactive: false)
            }

            Spacer()

            Button(action: { os.goHome() }) {
                Image(systemName: "chevron.left")
                    .font(.system(size: 12, weight: .bold))
                    .foregroundColor(.white)
                    .frame(width: 32, height: 32)
                    .liquidGlass(cornerRadius: 16, interactive: false)
            }
            .buttonStyle(IconButtonStyle())
        }
        .padding(.top, 8)
    }

    // MARK: Bottom controls

    private var bottomControls: some View {
        VStack(spacing: 14) {
            HStack(spacing: 10) {
                ForEach(zoomOptions, id: \.self) { option in
                    Button(action: {
                        zoom = option
                        Haptics.selection(enabled: os.hapticsEnabled)
                    }) {
                        Text(String(format: "%.0fx", option))
                            .font(.system(size: 11, weight: .semibold))
                            .foregroundColor(zoom == option ? .black : .white.opacity(0.85))
                            .frame(width: 40, height: 26)
                            .background(
                                Capsule().fill(zoom == option ? Color(red: 1.0, green: 0.85, blue: 0.35) : Color.white.opacity(0.12))
                            )
                    }
                    .buttonStyle(PlainButtonStyle())
                }
            }

            HStack(spacing: 26) {
                VStack(spacing: 4) {
                    Image(systemName: "photo.on.rectangle")
                        .font(.system(size: 17, weight: .semibold))
                    Text("Library")
                        .font(.system(size: 9, weight: .medium))
                }
                .foregroundColor(.white.opacity(0.8))

                Button(action: shoot) {
                    ZStack {
                        Circle()
                            .strokeBorder(Color.white.opacity(0.85), lineWidth: 3)
                            .frame(width: 72, height: 72)
                        Circle()
                            .fill(isRecording ? Color(red: 1.0, green: 0.35, blue: 0.35) : Color.white)
                            .frame(width: isRecording ? 32 : 58, height: isRecording ? 32 : 58)
                            .animation(NewOSTheme.springy, value: isRecording)
                    }
                }
                .buttonStyle(IconButtonStyle())

                VStack(spacing: 4) {
                    Image(systemName: "camera.rotate")
                        .font(.system(size: 17, weight: .semibold))
                    Text("Flip")
                        .font(.system(size: 9, weight: .medium))
                }
                .foregroundColor(.white.opacity(0.8))
            }

            HStack(spacing: 22) {
                ForEach(["Photo", "Video", "Portrait"], id: \.self) { mode in
                    Button(action: {
                        isVideoMode = (mode == "Video")
                        Haptics.selection(enabled: os.hapticsEnabled)
                    }) {
                        Text(mode.uppercased())
                            .font(.system(size: 10, weight: .bold))
                            .kerning(1.0)
                            .foregroundColor((isVideoMode && mode == "Video") || (!isVideoMode && mode == "Photo")
                                             ? Color(red: 1.0, green: 0.85, blue: 0.35)
                                             : .white.opacity(0.55))
                    }
                    .buttonStyle(PlainButtonStyle())
                }
            }
        }
        .padding(.vertical, 12)
        .frame(maxWidth: .infinity)
        .liquidGlass(cornerRadius: 30, fillOpacity: 0.24, interactive: false)
    }

    private var zoomOptions: [CGFloat] {
        [1, 2, 3]
    }

    // MARK: Shutter

    private func shoot() {
        Haptics.impact(.medium, enabled: os.hapticsEnabled)
        isRecording = isVideoMode

        withAnimation(.easeOut(duration: 0.05)) {
            flashOpacity = 0.85
        }
        withAnimation(.easeIn(duration: 0.28)) {
            flashOpacity = 0
        }

        captureCount += 1

        if isVideoMode {
            DispatchQueue.main.asyncAfter(deadline: .now() + 1.2) {
                isRecording = false
            }
        }
    }
}
