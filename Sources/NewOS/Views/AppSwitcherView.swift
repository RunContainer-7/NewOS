import SwiftUI

/// The iOS 27 app switcher. Swipe up from the bottom edge and hold to open it.
/// Cards show the recent apps; swipe a card up to close that app.
struct AppSwitcherView: View {
    @EnvironmentObject private var os: NewOSState
    @Environment(\.glassDarkMode) private var darkMode

    @State private var dragUp: CGFloat = 0

    private var cards: [NewOSAppID] { os.recents.isEmpty ? [.settings] : os.recents }

    var body: some View {
        ZStack {
            Color.black.opacity(0.55)
                .ignoresSafeArea()
                .onTapGesture { os.setAppSwitcher(false) }

            VStack(spacing: 14) {
                Spacer(minLength: 40)

                ScrollView(.horizontal, showsIndicators: false) {
                    HStack(spacing: 16) {
                        homeCard

                        ForEach(cards) { app in
                            appCard(app)
                        }
                    }
                    .padding(.horizontal, 26)
                    .padding(.vertical, 10)
                }

                Text("Swipe up a card to close it")
                    .font(.system(size: 11, weight: .medium))
                    .foregroundColor(.white.opacity(0.55))

                Spacer(minLength: 40)
            }
            .offset(y: dragUp)
        }
        .contentShape(Rectangle())
        .gesture(
            DragGesture(minimumDistance: 24)
                .onChanged { value in
                    dragUp = min(0, value.translation.height)
                }
                .onEnded { value in
                    let swipeUp = value.translation.height < -70 || value.predictedEndTranslation.height < -150
                    withAnimation(NewOSTheme.panel) {
                        dragUp = 0
                        if swipeUp { os.setAppSwitcher(false) }
                    }
                }
        )
    }

    // MARK: - Cards

    private var homeCard: some View {
        Button {
            os.goHome()
        } label: {
            VStack(spacing: 8) {
                ZStack {
                    MeshWallpaperView(style: os.wallpaperStyle, animationEnabled: false)
                    Color.black.opacity(0.12)
                    Text("Home")
                        .font(.system(size: 15, weight: .semibold))
                        .foregroundColor(.white)
                        .padding(.horizontal, 14)
                        .padding(.vertical, 8)
                        .background(Capsule().fill(Color.black.opacity(0.28)))
                }
                .frame(width: 148, height: 300)
                .clipShape(RoundedRectangle(cornerRadius: 30, style: .continuous))
                .overlay(
                    RoundedRectangle(cornerRadius: 30, style: .continuous)
                        .strokeBorder(Color.white.opacity(0.20), lineWidth: 0.8)
                )

                Text("Home Screen")
                    .font(.system(size: 10, weight: .medium))
                    .foregroundColor(.white.opacity(0.65))
            }
        }
        .buttonStyle(IconButtonStyle())
    }

    private func appCard(_ app: NewOSAppID) -> some View {
        VStack(spacing: 8) {
            ZStack(alignment: .topTrailing) {
                Button {
                    os.open(app)
                } label: {
                    VStack(spacing: 12) {
                        NewOSAppIcon(app: app, size: 54)
                            .padding(.top, 26)
                        Text(app.title)
                            .font(.system(size: 15, weight: .semibold))
                            .foregroundColor(.white)
                        Spacer()
                        RoundedRectangle(cornerRadius: 2)
                            .fill(Color.white.opacity(0.35))
                            .frame(width: 70, height: 4)
                            .padding(.bottom, 10)
                    }
                    .frame(width: 170, height: 330)
                    .background(
                        ZStack {
                            Color(white: 0.12)
                            LinearGradient(colors: [app.accentColor.opacity(0.30), Color.clear],
                                           startPoint: .topLeading,
                                           endPoint: .center)
                        }
                    )
                    .clipShape(RoundedRectangle(cornerRadius: 32, style: .continuous))
                    .overlay(
                        RoundedRectangle(cornerRadius: 32, style: .continuous)
                            .strokeBorder(Color.white.opacity(0.18), lineWidth: 0.8)
                    )
                }
                .buttonStyle(.plain)

                Button {
                    withAnimation(NewOSTheme.panel) { os.closeRecent(app) }
                } label: {
                    Image(systemName: "xmark")
                        .font(.system(size: 10, weight: .bold))
                        .foregroundColor(.white.opacity(0.9))
                        .frame(width: 24, height: 24)
                        .background(Circle().fill(Color.white.opacity(0.20)))
                }
                .buttonStyle(IconButtonStyle())
                .padding(8)
            }
        }
    }
}
