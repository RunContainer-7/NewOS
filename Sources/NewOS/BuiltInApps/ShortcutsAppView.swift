import SwiftUI
import UIKit

/// Buttons that open the real apps on the phone, using their URL schemes.
/// This is the OldOS trick: NewOS is a shell around your real data.
struct ShortcutsAppView: View {
    @EnvironmentObject private var os: NewOSState
    @State private var missingApp: String?

    private let shortcuts: [ShortcutItem] = [
        ShortcutItem(name: "Maps", detail: "maps.apple.com", symbol: "map.fill",
                     colors: [Color(red: 0.35, green: 0.75, blue: 0.45), Color(red: 0.18, green: 0.55, blue: 0.85)],
                     url: "maps://"),
        ShortcutItem(name: "Messages", detail: "sms:", symbol: "message.fill",
                     colors: [Color(red: 0.35, green: 0.95, blue: 0.42), Color(red: 0.16, green: 0.78, blue: 0.30)],
                     url: "sms:"),
        ShortcutItem(name: "Phone", detail: "tel:", symbol: "phone.fill",
                     colors: [Color(red: 0.40, green: 0.88, blue: 0.42), Color(red: 0.16, green: 0.70, blue: 0.28)],
                     url: "tel:"),
        ShortcutItem(name: "Music", detail: "music:", symbol: "music.note",
                     colors: [Color(red: 0.99, green: 0.31, blue: 0.42), Color(red: 0.93, green: 0.12, blue: 0.36)],
                     url: "music://"),
        ShortcutItem(name: "Weather", detail: "weather:", symbol: "cloud.sun.fill",
                     colors: [Color(red: 0.35, green: 0.68, blue: 1.00), Color(red: 0.16, green: 0.45, blue: 0.90)],
                     url: "weather://"),
        ShortcutItem(name: "YouTube", detail: "youtube:", symbol: "play.rectangle.fill",
                     colors: [Color(red: 1.00, green: 0.25, blue: 0.22), Color(red: 0.85, green: 0.08, blue: 0.08)],
                     url: "youtube://"),
        ShortcutItem(name: "Instagram", detail: "instagram:", symbol: "camera.fill",
                     colors: [Color(red: 0.98, green: 0.45, blue: 0.28), Color(red: 0.72, green: 0.22, blue: 0.78)],
                     url: "instagram://"),
        ShortcutItem(name: "Spotify", detail: "spotify:", symbol: "waveform",
                     colors: [Color(red: 0.25, green: 0.85, blue: 0.38), Color(red: 0.10, green: 0.55, blue: 0.22)],
                     url: "spotify://"),
        ShortcutItem(name: "Discord", detail: "discord:", symbol: "bubble.left.and.bubble.right.fill",
                     colors: [Color(red: 0.45, green: 0.52, blue: 0.98), Color(red: 0.30, green: 0.34, blue: 0.82)],
                     url: "discord://"),
        ShortcutItem(name: "X", detail: "x:", symbol: "xmark",
                     colors: [Color(white: 0.22), Color(red: 0.02, green: 0.02, blue: 0.02)],
                     url: "x://")
    ]

    var body: some View {
        AppScaffold(title: "Shortcuts") {
            ScrollView {
                VStack(spacing: 10) {
                    Text("Open the real apps on your phone.")
                        .font(.system(size: 13))
                        .foregroundColor(.secondary)
                        .frame(maxWidth: .infinity, alignment: .leading)
                        .padding(.horizontal, 20)
                        .padding(.top, 4)

                    ForEach(shortcuts) { shortcut in
                        Button {
                            open(shortcut)
                        } label: {
                            HStack(spacing: 12) {
                                RoundedRectangle(cornerRadius: 10, style: .continuous)
                                    .fill(
                                        LinearGradient(colors: shortcut.colors,
                                                       startPoint: .top, endPoint: .bottom)
                                    )
                                    .frame(width: 42, height: 42)
                                    .overlay(
                                        Image(systemName: shortcut.symbol)
                                            .font(.system(size: 19, weight: .semibold))
                                            .foregroundColor(.white)
                                    )
                                VStack(alignment: .leading, spacing: 1) {
                                    Text(shortcut.name)
                                        .font(.system(size: 16))
                                        .foregroundColor(.primary)
                                    Text(shortcut.detail)
                                        .font(.system(size: 11))
                                        .foregroundColor(.secondary)
                                }
                                Spacer()
                                Image(systemName: "arrow.up.right")
                                    .font(.system(size: 12, weight: .semibold))
                                    .foregroundColor(.secondary)
                            }
                            .padding(.horizontal, 14)
                            .padding(.vertical, 9)
                            .background(
                                RoundedRectangle(cornerRadius: 14, style: .continuous)
                                    .fill(Color.primary.opacity(0.05))
                            )
                            .padding(.horizontal, 16)
                        }
                        .buttonStyle(.plain)
                    }

                    Text("If an app is not installed, iOS shows an error.")
                        .font(.system(size: 11))
                        .foregroundColor(.secondary.opacity(0.7))
                        .padding(.top, 6)
                        .padding(.bottom, 40)
                }
            }
        }
        .alert(isPresented: Binding(
            get: { missingApp != nil },
            set: { if !$0 { missingApp = nil } }
        )) {
            Alert(title: Text("App Not Installed"),
                  message: Text("\(missingApp ?? "This app") is not installed on this phone."),
                  dismissButton: .default(Text("OK")))
        }
    }

    private func open(_ shortcut: ShortcutItem) {
        guard let url = URL(string: shortcut.url) else { return }
        if UIApplication.shared.canOpenURL(url) {
            UIApplication.shared.open(url)
        } else {
            missingApp = shortcut.name
        }
    }
}

struct ShortcutItem: Identifiable {
    let id = UUID()
    let name: String
    let detail: String
    let symbol: String
    let colors: [Color]
    let url: String
}
