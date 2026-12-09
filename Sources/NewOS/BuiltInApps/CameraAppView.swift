import SwiftUI
import AVFoundation
import UIKit
import Combine

/// The real camera, with a live preview and a shutter that saves to Photos.
struct CameraAppView: View {
    @EnvironmentObject private var os: NewOSState
    @StateObject private var model = CameraModel()
    @State private var lastShot: UIImage?
    @State private var showSaved = false

    var body: some View {
        ZStack {
            Color.black.ignoresSafeArea()

            if model.status == .authorized {
                CameraPreviewView(session: model.session)
                    .ignoresSafeArea()
            } else if model.status == .denied || model.status == .restricted {
                PermissionNotice(
                    symbol: "camera.fill",
                    title: "Allow Access to the Camera",
                    message: "NewOS uses the camera for its Camera app. You can change this later in Settings.",
                    isDenied: true
                ) {}
                    .background(Color.black)
            } else {
                PermissionNotice(
                    symbol: "camera.fill",
                    title: "Camera",
                    message: "NewOS uses your camera for the Camera app. Photos stay on this phone.",
                    buttonTitle: "Continue"
                ) {
                    model.start()
                }
                .background(Color.black)
            }

            VStack {
                topBar
                Spacer()
                if model.status == .authorized {
                    bottomBar
                }
            }
        }
        .environment(\.colorScheme, .dark)
        .onAppear { model.start() }
        .onReceive(NotificationCenter.default.publisher(for: UIApplication.didBecomeActiveNotification)) { _ in
            model.start()
        }
        .onReceive(model.$captured) { image in
            guard let image = image else { return }
            lastShot = image
            PhotoLibraryStore.save(image) {
                withAnimation(NewOSTheme.springy) { showSaved = true }
                DispatchQueue.main.asyncAfter(deadline: .now() + 1.4) {
                    withAnimation(.easeOut(duration: 0.3)) { showSaved = false }
                }
            }
        }
        .overlay(alignment: .top) {
            if showSaved {
                Text("Saved to Photos")
                    .font(.system(size: 12, weight: .semibold))
                    .foregroundColor(.black)
                    .padding(.horizontal, 14)
                    .padding(.vertical, 7)
                    .background(Capsule().fill(Color.white.opacity(0.92)))
                    .padding(.top, 104)
                    .transition(.opacity)
            }
        }
    }

    private var topBar: some View {
        HStack {
            Button(action: { os.goHome() }) {
                Image(systemName: "chevron.down")
                    .font(.system(size: 15, weight: .semibold))
                    .foregroundColor(.white)
                    .frame(width: 34, height: 34)
                    .background(Circle().fill(Color.black.opacity(0.35)))
            }
            .buttonStyle(IconButtonStyle())

            Spacer()

            if model.status == .authorized {
                Text("PHOTO")
                    .font(.system(size: 11, weight: .semibold))
                    .kerning(1.2)
                    .foregroundColor(Color(red: 1.0, green: 0.84, blue: 0.25))
            }

            Spacer()

            Color.clear.frame(width: 34, height: 34)
        }
        .padding(.horizontal, 18)
        .padding(.top, 58)
    }

    private var bottomBar: some View {
        VStack(spacing: 18) {
            if model.isReady {
                HStack {
                    Button {
                        os.open(.photos)
                    } label: {
                        Group {
                            if let lastShot = lastShot {
                                Image(uiImage: lastShot)
                                    .resizable()
                                    .scaledToFill()
                            } else {
                                RoundedRectangle(cornerRadius: 10, style: .continuous)
                                    .fill(Color.white.opacity(0.16))
                                    .overlay(Image(systemName: "photo")
                                        .font(.system(size: 18))
                                        .foregroundColor(.white.opacity(0.6)))
                            }
                        }
                        .frame(width: 48, height: 48)
                        .clipShape(RoundedRectangle(cornerRadius: 10, style: .continuous))
                        .overlay(
                            RoundedRectangle(cornerRadius: 10, style: .continuous)
                                .strokeBorder(Color.white.opacity(0.25), lineWidth: 1)
                        )
                    }
                    .buttonStyle(IconButtonStyle())

                    Spacer()

                    Button(action: model.capture) {
                        ZStack {
                            Circle().stroke(Color.white, lineWidth: 4).frame(width: 74, height: 74)
                            Circle().fill(Color.white).frame(width: 62, height: 62)
                        }
                    }
                    .buttonStyle(IconButtonStyle())

                    Spacer()

                    Button(action: model.flip) {
                        Image(systemName: "arrow.triangle.2.circlepath.camera")
                            .font(.system(size: 19))
                            .foregroundColor(.white.opacity(0.85))
                            .frame(width: 48, height: 48)
                    }
                    .buttonStyle(IconButtonStyle())
                }
                .padding(.horizontal, 34)
            } else {
                ProgressView().tint(.white).padding(.bottom, 40)
            }

            Text("Swipe up to go Home")
                .font(.system(size: 11))
                .foregroundColor(Color.white.opacity(0.55))
                .padding(.bottom, 14)
        }
    }
}

// MARK: - Camera model

final class CameraModel: NSObject, ObservableObject, AVCapturePhotoCaptureDelegate {
    let session = AVCaptureSession()
    private let output = AVCapturePhotoOutput()
    private var isConfigured = false

    @Published var status: AVAuthorizationStatus = AVCaptureDevice.authorizationStatus(for: .video)
    @Published var captured: UIImage?
    @Published var isReady = false

    func start() {
        switch status {
        case .authorized:
            configure()
        case .notDetermined:
            AVCaptureDevice.requestAccess(for: .video) { [weak self] granted in
                DispatchQueue.main.async {
                    self?.status = granted ? .authorized : .denied
                    if granted { self?.configure() }
                }
            }
        default:
            break
        }
    }

    private func configure() {
        if isConfigured {
            startRunningIfNeeded()
            return
        }
        isConfigured = true
        DispatchQueue.global(qos: .userInitiated).async {
            self.session.beginConfiguration()
            self.session.sessionPreset = .photo
            if let device = AVCaptureDevice.default(.builtInWideAngleCamera, for: .video, position: .back),
               let input = try? AVCaptureDeviceInput(device: device),
               self.session.canAddInput(input) {
                self.session.addInput(input)
            }
            if self.session.canAddOutput(self.output) {
                self.session.addOutput(self.output)
            }
            self.session.commitConfiguration()
            self.session.startRunning()
            DispatchQueue.main.async {
                self.isReady = self.session.isRunning
            }
        }
    }

    private func startRunningIfNeeded() {
        guard !session.isRunning else { return }
        DispatchQueue.global(qos: .userInitiated).async {
            self.session.startRunning()
            DispatchQueue.main.async { self.isReady = self.session.isRunning }
        }
    }

    func capture() {
        guard session.isRunning else { return }
        let settings = AVCapturePhotoSettings()
        output.capturePhoto(with: settings, delegate: self)
    }

    /// Switches between the back and front camera.
    func flip() {
        guard let currentInput = session.inputs.compactMap({ $0 as? AVCaptureDeviceInput }).first else { return }
        let newPosition: AVCaptureDevice.Position = currentInput.device.position == .front ? .back : .front
        guard let device = AVCaptureDevice.default(.builtInWideAngleCamera, for: .video, position: newPosition),
              let input = try? AVCaptureDeviceInput(device: device) else { return }
        session.beginConfiguration()
        session.removeInput(currentInput)
        if session.canAddInput(input) {
            session.addInput(input)
        } else {
            session.addInput(currentInput)
        }
        session.commitConfiguration()
    }

    func photoOutput(_ output: AVCapturePhotoOutput,
                     didFinishProcessingPhoto photo: AVCapturePhoto,
                     error: Error?) {
        guard error == nil,
              let data = photo.fileDataRepresentation(),
              let image = UIImage(data: data) else { return }
        DispatchQueue.main.async {
            self.captured = image
        }
    }
}

// MARK: - Preview

struct CameraPreviewView: UIViewRepresentable {
    let session: AVCaptureSession

    func makeUIView(context: Context) -> PreviewView {
        let view = PreviewView()
        view.videoPreviewLayer.session = session
        view.videoPreviewLayer.videoGravity = .resizeAspectFill
        return view
    }

    func updateUIView(_ uiView: PreviewView, context: Context) {}

    final class PreviewView: UIView {
        override class var layerClass: AnyClass { AVCaptureVideoPreviewLayer.self }
        var videoPreviewLayer: AVCaptureVideoPreviewLayer {
            layer as! AVCaptureVideoPreviewLayer
        }
    }
}
