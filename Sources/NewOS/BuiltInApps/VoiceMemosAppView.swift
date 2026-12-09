import SwiftUI
import Combine
import UIKit
import AVFoundation

/// The Voice Memos app: real recording, playback and deletion.
struct VoiceMemosAppView: View {
    @EnvironmentObject private var os: NewOSState
    @StateObject private var store = VoiceMemoStore()

    var body: some View {
        ZStack {
            Color.black.ignoresSafeArea()

            VStack(spacing: 0) {
                header

                if store.permission == .denied {
                    deniedView
                } else {
                    list
                }

                recordBar
            }
        }
        .environment(\.colorScheme, .dark)
        .onAppear { store.requestPermission() }
        .onReceive(NotificationCenter.default.publisher(for: UIApplication.didBecomeActiveNotification)) { _ in
            store.requestPermission()
            store.load()
        }
    }

    private var header: some View {
        HStack {
            Text("Voice Memos")
                .font(.system(size: 34, weight: .bold))
                .foregroundColor(.white)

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
        .padding(.bottom, 10)
    }

    private var list: some View {
        ScrollView {
            VStack(spacing: 0) {
                if store.memos.isEmpty {
                    VStack(spacing: 8) {
                        Image(systemName: "waveform")
                            .font(.system(size: 40, weight: .light))
                            .foregroundColor(.white.opacity(0.25))
                        Text("No Recordings")
                            .font(.system(size: 15, weight: .medium))
                            .foregroundColor(.white.opacity(0.45))
                    }
                    .frame(maxWidth: .infinity)
                    .padding(.top, 90)
                } else {
                    ForEach(store.memos) { memo in
                        row(memo)
                        Divider()
                            .background(Color.white.opacity(0.10))
                            .padding(.leading, 20)
                    }
                }
            }
            .padding(.top, 6)
        }
    }

    private func row(_ memo: VoiceMemo) -> some View {
        HStack(spacing: 14) {
            Button {
                store.play(memo)
            } label: {
                Image(systemName: store.playingID == memo.id ? "pause.fill" : "play.fill")
                    .font(.system(size: 16, weight: .semibold))
                    .foregroundColor(.white)
                    .frame(width: 40, height: 40)
                    .background(Circle().fill(Color.white.opacity(0.12)))
            }
            .buttonStyle(IconButtonStyle())

            VStack(alignment: .leading, spacing: 3) {
                Text(title(for: memo.date))
                    .font(.system(size: 16, weight: .medium))
                    .foregroundColor(.white)
                Text(durationText(memo.duration))
                    .font(.system(size: 12))
                    .foregroundColor(.white.opacity(0.45))
            }

            Spacer()
        }
        .padding(.horizontal, 20)
        .padding(.vertical, 10)
        .contextMenu {
            Button(role: .destructive) {
                store.delete(memo)
            } label: {
                Label("Delete", systemImage: "trash")
            }
        }
    }

    private var deniedView: some View {
        VStack(spacing: 12) {
            Image(systemName: "mic.slash.fill")
                .font(.system(size: 40))
                .foregroundColor(.white.opacity(0.5))
            Text("Microphone Access Is Off")
                .font(.system(size: 18, weight: .semibold))
                .foregroundColor(.white)
            Text("Allow the microphone in Settings to record voice memos.")
                .font(.system(size: 13))
                .foregroundColor(.white.opacity(0.55))
                .multilineTextAlignment(.center)
                .padding(.horizontal, 40)
            Button {
                guard let url = URL(string: UIApplication.openSettingsURLString) else { return }
                UIApplication.shared.open(url)
            } label: {
                Text("Open Settings")
                    .font(.system(size: 14, weight: .semibold))
                    .foregroundColor(.white)
                    .padding(.horizontal, 18)
                    .padding(.vertical, 9)
                    .background(Capsule().fill(Color.white.opacity(0.16)))
            }
            .buttonStyle(.plain)
        }
        .frame(maxWidth: .infinity, maxHeight: .infinity)
    }

    private var recordBar: some View {
        VStack(spacing: 8) {
            if store.isRecording {
                Text(durationText(store.elapsed))
                    .font(.system(size: 14, weight: .medium))
                    .monospacedDigit()
                    .foregroundColor(.red)
            }

            Button {
                if store.isRecording {
                    store.stop()
                } else {
                    store.start()
                }
            } label: {
                ZStack {
                    Circle()
                        .stroke(Color.white.opacity(0.25), lineWidth: 4)
                        .frame(width: 74, height: 74)

                    if store.isRecording {
                        RoundedRectangle(cornerRadius: 6, style: .continuous)
                            .fill(Color.red)
                            .frame(width: 30, height: 30)
                    } else {
                        Circle()
                            .fill(Color.red)
                            .frame(width: 62, height: 62)
                    }
                }
            }
            .buttonStyle(IconButtonStyle())
        }
        .padding(.bottom, 26)
        .padding(.top, 8)
    }

    private func title(for date: Date) -> String {
        if Calendar.current.isDateInToday(date) {
            return "Today, " + date.formatted(date: .omitted, time: .shortened)
        }
        if Calendar.current.isDateInYesterday(date) {
            return "Yesterday, " + date.formatted(date: .omitted, time: .shortened)
        }
        return date.formatted(date: .abbreviated, time: .shortened)
    }

    private func durationText(_ value: TimeInterval) -> String {
        let total = Int(max(0, value).rounded())
        return String(format: "%d:%02d", total / 60, total % 60)
    }
}
