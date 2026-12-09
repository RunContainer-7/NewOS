import SwiftUI
import UIKit

/// The iOS 26/27 Home Screen: an even four-column icon grid, a clear dock and
/// the search pill. Widgets, folders and App Library are not part of NewOS.
struct HomeScreenView: View {
    @EnvironmentObject private var os: NewOSState

    @State private var editing = false
    @State private var showSearch = false
    @State private var searchText = ""
    @State private var jiggle = false

    private var allApps: [NewOSAppID] {
        var seen = Set<String>()
        return (NewOSAppID.library + os.dockApps).filter { app in
            guard !seen.contains(app.rawValue) else { return false }
            seen.insert(app.rawValue)
            return true
        }
    }

    private var results: [NewOSAppID] {
        guard !searchText.isEmpty else { return allApps }
        return allApps.filter { $0.title.localizedCaseInsensitiveContains(searchText) }
    }

    var body: some View {
        GeometryReader { _ in
            VStack(spacing: 0) {
                Color.clear.frame(height: 112)

                grid

                Spacer(minLength: 20)

                dock

                IOSSearchPill {
                    withAnimation(NewOSTheme.panel) {
                        searchText = ""
                        showSearch = true
                    }
                }
                .padding(.top, 14)

                Color.clear.frame(height: 36)
            }
            .padding(.horizontal, 22)
            .frame(maxWidth: .infinity, maxHeight: .infinity)
        }
        .overlay(alignment: .top) {
            if showSearch {
                searchOverlay
                    .transition(.opacity)
                    .zIndex(6)
            }
        }
        .overlay(alignment: .topTrailing) {
            if editing {
                Button {
                    withAnimation(NewOSTheme.springy) { editing = false }
                } label: {
                    Text("Done")
                        .font(.system(size: 15, weight: .semibold))
                        .foregroundColor(.white)
                        .padding(.horizontal, 16)
                        .padding(.vertical, 8)
                        .background(Capsule().fill(Color.white.opacity(0.22)))
                }
                .padding(.top, 62)
                .padding(.trailing, 20)
                .transition(.opacity)
            }
        }
        .onChange(of: editing) { newValue in
            if newValue {
                withAnimation(NewOSTheme.jiggle) { jiggle = true }
            } else {
                jiggle = false
            }
        }
    }

    // MARK: - Grid

    private var grid: some View {
        LazyVGrid(
            columns: Array(repeating: GridItem(.flexible(), spacing: 8), count: 4),
            spacing: 20
        ) {
            ForEach(NewOSAppID.library) { app in
                iconCell(app)
            }
        }
    }

    private func iconCell(_ app: NewOSAppID) -> some View {
        Button {
            guard !editing else { return }
            os.open(app)
        } label: {
            VStack(spacing: 5) {
                ZStack(alignment: .topLeading) {
                    NewOSAppIcon(app: app, size: 60)
                    if editing {
                        Image(systemName: "minus.circle.fill")
                            .font(.system(size: 18))
                            .foregroundStyle(.white, Color(white: 0.25))
                            .offset(x: -5, y: -5)
                            .onTapGesture {
                                withAnimation(NewOSTheme.springy) { editing = false }
                            }
                    }
                }
                Text(app.title)
                    .font(.system(size: 11, weight: .regular))
                    .foregroundColor(.white)
                    .shadow(color: .black.opacity(0.5), radius: 2, y: 1)
                    .lineLimit(1)
            }
            .frame(maxWidth: .infinity)
            .rotationEffect(.degrees(editing ? (jiggle ? 1.4 : -1.4) : 0))
            .animation(editing ? NewOSTheme.jiggle : .default, value: jiggle)
        }
        .buttonStyle(IconButtonStyle())
        .simultaneousGesture(
            LongPressGesture(minimumDuration: 0.55).onEnded { _ in
                withAnimation(NewOSTheme.springy) { editing = true }
                Haptics.impact(.medium, enabled: os.hapticsEnabled)
            }
        )
    }

    // MARK: - Dock

    private var dock: some View {
        HStack(spacing: 0) {
            ForEach(os.dockApps) { app in
                Button {
                    os.open(app)
                } label: {
                    NewOSAppIcon(app: app, size: 60)
                }
                .buttonStyle(IconButtonStyle())
                .frame(maxWidth: .infinity)
            }
        }
        .padding(.horizontal, 14)
        .frame(height: 88)
        .background(
            Capsule()
                .fill(.ultraThinMaterial)
                .environment(\.colorScheme, .dark)
                .opacity(0.78)
        )
        .overlay(
            Capsule().strokeBorder(Color.white.opacity(0.10), lineWidth: 0.6)
        )
    }

    // MARK: - Search

    private var searchOverlay: some View {
        ZStack {
            Color.black.opacity(0.35)
                .background(.ultraThinMaterial)
                .environment(\.colorScheme, .dark)
                .ignoresSafeArea()
                .onTapGesture { closeSearch() }

            VStack(spacing: 16) {
                HStack(spacing: 10) {
                    HStack(spacing: 6) {
                        Image(systemName: "magnifyingglass")
                            .font(.system(size: 15, weight: .semibold))
                            .foregroundColor(Color.white.opacity(0.5))
                        TextField("Search", text: $searchText)
                            .font(.system(size: 17))
                            .foregroundColor(.white)
                            .textInputAutocapitalization(.never)
                            .disableAutocorrection(true)
                    }
                    .padding(.horizontal, 10)
                    .frame(height: 38)
                    .background(
                        RoundedRectangle(cornerRadius: 10, style: .continuous)
                            .fill(Color.white.opacity(0.16))
                    )

                    Button("Cancel") { closeSearch() }
                        .font(.system(size: 16))
                        .foregroundColor(.white)
                }

                ScrollView {
                    VStack(spacing: 8) {
                        ForEach(results) { app in
                            Button {
                                closeSearch()
                                os.open(app)
                            } label: {
                                HStack(spacing: 12) {
                                    NewOSAppIcon(app: app, size: 42)
                                    Text(app.title)
                                        .font(.system(size: 16))
                                        .foregroundColor(.white)
                                    Spacer()
                                    Image(systemName: "chevron.right")
                                        .font(.system(size: 12, weight: .semibold))
                                        .foregroundColor(Color.white.opacity(0.35))
                                }
                                .padding(10)
                                .background(
                                    RoundedRectangle(cornerRadius: 14, style: .continuous)
                                        .fill(Color.white.opacity(0.10))
                                )
                            }
                            .buttonStyle(.plain)
                        }
                    }
                    .padding(.bottom, 40)
                }
            }
            .padding(.horizontal, 16)
            .padding(.top, 58)
        }
        .transition(.opacity)
    }

    private func closeSearch() {
        withAnimation(NewOSTheme.panel) {
            showSearch = false
            hideKeyboard()
        }
    }

    private func hideKeyboard() {
        UIApplication.shared.sendAction(#selector(UIResponder.resignFirstResponder),
                                        to: nil, from: nil, for: nil)
    }
}

// MARK: - Button style

/// A small press scale that suits icon buttons.
struct IconButtonStyle: ButtonStyle {
    func makeBody(configuration: Configuration) -> some View {
        configuration.label
            .scaleEffect(configuration.isPressed ? 0.93 : 1)
            .opacity(configuration.isPressed ? 0.86 : 1)
            .animation(.spring(response: 0.28, dampingFraction: 0.72), value: configuration.isPressed)
    }
}

// MARK: - Progress bar

/// A thin progress bar, shared by Safari and other apps.
struct GlassProgressBar: View {
    @Environment(\.glassDarkMode) private var darkMode

    var value: Double
    var height: CGFloat = 4
    var tint: Color = .white

    var body: some View {
        GeometryReader { geo in
            ZStack(alignment: .leading) {
                Capsule()
                    .fill(Color.white.opacity(darkMode ? 0.16 : 0.35))
                Capsule()
                    .fill(tint)
                    .frame(width: max(0, min(1, value)) * geo.size.width)
            }
        }
        .frame(height: height)
    }
}
