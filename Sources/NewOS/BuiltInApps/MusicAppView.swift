import SwiftUI
import Combine
import UIKit

/// Now Playing, driven by the real system music player.
struct MusicAppView: View {
    @EnvironmentObject private var os: NewOSState
    @EnvironmentObject private var music: MusicStore

    var body: some View {
        ZStack {
            background
            VStack(spacing: 0) {
                header

                Spacer(minLength: 8)

                artwork
                    .padding(.horizontal, 34)

                VStack(spacing: 5) {
                    Text(music.title)
                        .font(.system(size: 21, weight: .semibold))
                        .foregroundColor(.white)
                        .lineLimit(1)
                    Text(music.artist.isEmpty ? " " : music.artist)
                        .font(.system(size: 17))
                        .foregroundColor(Color.white.opacity(0.62))
                        .lineLimit(1)
                }
                .padding(.top, 22)
                .padding(.horizontal, 30)

                progress
                    .padding(.horizontal, 30)
                    .padding(.top, 18)

                controls
                    .padding(.top, 16)

                volume
                    .padding(.horizontal, 34)
                    .padding(.top, 20)

                Spacer(minLength: 16)

                Button {
                    MusicStore.openMusicApp()
                } label: {
                    Text("Open Apple Music")
                        .font(.system(size: 13, weight: .semibold))
                        .foregroundColor(.white.opacity(0.85))
                        .padding(.horizontal, 18)
                        .padding(.vertical, 9)
                        .background(Capsule().fill(Color.white.opacity(0.14)))
                }
                .buttonStyle(IconButtonStyle())

                Text(music.authorized ? "Controls the Music app on this phone." : "Allow Media & Apple Music access in Settings.")
                    .font(.system(size: 10))
                    .foregroundColor(Color.white.opacity(0.4))
                    .padding(.top, 8)
                    .padding(.bottom, 28)
            }
        }
        .environment(\.colorScheme, .dark)
        .onAppear {
            music.requestAccess()
        }
        .onReceive(NotificationCenter.default.publisher(for: UIApplication.didBecomeActiveNotification)) { _ in
            music.requestAccess()
        }
    }

    private var background: some View {
        ZStack {
            Color.black
            if let artwork = music.artwork {
                Image(uiImage: artwork)
                    .resizable()
                    .scaledToFill()
                    .blur(radius: 60, opaque: true)
                    .opacity(0.35)
                    .ignoresSafeArea()
            } else {
                LinearGradient(colors: [Color(red: 0.28, green: 0.06, blue: 0.12),
                                        Color.black],
                               startPoint: .top, endPoint: .bottom)
                    .ignoresSafeArea()
            }
        }
        .ignoresSafeArea()
    }

    private var header: some View {
        HStack {
            Button(action: { os.goHome() }) {
                Image(systemName: "chevron.down")
                    .font(.system(size: 15, weight: .semibold))
                    .foregroundColor(.white.opacity(0.9))
                    .frame(width: 32, height: 32)
                    .background(Circle().fill(Color.white.opacity(0.12)))
            }
            .buttonStyle(IconButtonStyle())

            Spacer()

            Text("Now Playing")
                .font(.system(size: 12, weight: .semibold))
                .foregroundColor(.white.opacity(0.55))

            Spacer()

            Color.clear.frame(width: 32, height: 32)
        }
        .padding(.horizontal, 18)
        .padding(.top, 58)
    }

    private var artwork: some View {
        ZStack {
            RoundedRectangle(cornerRadius: 18, style: .continuous)
                .fill(Color.white.opacity(0.08))

            if let artwork = music.artwork {
                Image(uiImage: artwork)
                    .resizable()
                    .scaledToFill()
            } else {
                LinearGradient(colors: [Color(red: 0.94, green: 0.20, blue: 0.36),
                                        Color(red: 0.52, green: 0.08, blue: 0.34)],
                               startPoint: .topLeading, endPoint: .bottomTrailing)
                    .overlay(
                        Image(systemName: "music.note")
                            .font(.system(size: 64, weight: .light))
                            .foregroundColor(.white.opacity(0.85))
                    )
            }
        }
        .aspectRatio(1, contentMode: .fit)
        .clipShape(RoundedRectangle(cornerRadius: 18, style: .continuous))
        .overlay(
            RoundedRectangle(cornerRadius: 18, style: .continuous)
                .strokeBorder(Color.white.opacity(0.12), lineWidth: 0.6)
        )
        .shadow(color: .black.opacity(0.5), radius: 24, y: 14)
    }

    private var progress: some View {
        VStack(spacing: 6) {
            GeometryReader { geo in
                ZStack(alignment: .leading) {
                    Capsule().fill(Color.white.opacity(0.18))
                    Capsule()
                        .fill(Color.white.opacity(0.85))
                        .frame(width: geo.size.width * CGFloat(music.progress))
                }
            }
            .frame(height: 4)

            HStack {
                Text(NewOSState.timeText(seconds: music.elapsed))
                Spacer()
                Text(music.duration > 0
                     ? "-" + NewOSState.timeText(seconds: max(0, music.duration - music.elapsed))
                     : "--:--")
            }
            .font(.system(size: 10, weight: .medium))
            .foregroundColor(Color.white.opacity(0.45))
        }
    }

    private var controls: some View {
        HStack(spacing: 46) {
            Button(action: music.previous) {
                Image(systemName: "backward.fill")
                    .font(.system(size: 26))
            }
            Button(action: music.playPause) {
                Image(systemName: music.isPlaying ? "pause.fill" : "play.fill")
                    .font(.system(size: 34))
            }
            Button(action: music.next) {
                Image(systemName: "forward.fill")
                    .font(.system(size: 26))
            }
        }
        .foregroundColor(.white)
        .opacity(music.hasItem ? 1 : 0.35)
        .disabled(!music.hasItem)
    }

    private var volume: some View {
        HStack(spacing: 8) {
            Image(systemName: "speaker.fill")
                .font(.system(size: 10))
                .foregroundColor(.white.opacity(0.4))
            GeometryReader { geo in
                ZStack(alignment: .leading) {
                    Capsule().fill(Color.white.opacity(0.16))
                    Capsule()
                        .fill(Color.white.opacity(0.7))
                        .frame(width: geo.size.width * CGFloat(os.volume))
                }
            }
            .frame(height: 4)
            Image(systemName: "speaker.wave.3.fill")
                .font(.system(size: 10))
                .foregroundColor(.white.opacity(0.4))
        }
    }
}
