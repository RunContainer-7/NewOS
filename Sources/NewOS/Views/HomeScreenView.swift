import SwiftUI
import UIKit

/// The iOS 27 Home Screen: three pages, a four-column grid of large icons,
/// live widgets, page dots, a clear dock and Spotlight. Page three is the
/// App Library, grouped the way iOS groups apps.
struct HomeScreenView: View {
    @EnvironmentObject private var os: NewOSState

    @State private var showSearch = false
    @State private var searchText = ""
    @State private var page = SmokeTour.initialHomePage
    @State private var drag: CGFloat = 0

    private let iconSize: CGFloat = 66
    private let pageCount = 3

    private var pageOneApps: [NewOSAppID] { Array(NewOSAppID.library.prefix(20)) }

    var body: some View {
        GeometryReader { geo in
            let contentWidth = max(1, geo.size.width - 32)

            VStack(spacing: 0) {
                Color.clear.frame(height: 58)

                pager(width: contentWidth, height: max(320, geo.size.height - 262))

                pageDots
                    .padding(.top, 6)

                // The clear style reference puts Search above the dock.
                IOSSearchPill {
                    withAnimation(NewOSTheme.panel) {
                        searchText = ""
                        showSearch = true
                    }
                }
                .padding(.top, 8)

                dock
                    .padding(.top, 10)

                Color.clear.frame(height: 14)
            }
            .padding(.horizontal, 16)
            .frame(maxWidth: .infinity, maxHeight: .infinity)
        }
        .overlay(alignment: .top) {
            if showSearch {
                searchOverlay
                    .transition(.opacity)
                    .zIndex(6)
            }
        }
    }

    // MARK: - Pager

    private func pager(width: CGFloat, height: CGFloat) -> some View {
        let compact = height < 470
        return HStack(spacing: 0) {
            pageOne(compact: compact)
                .frame(width: width, height: height)
            pageTwo(compact: compact)
                .frame(width: width, height: height)
            libraryPage
                .frame(width: width, height: height)
        }
        .frame(width: width * CGFloat(pageCount), height: height, alignment: .leading)
        .offset(x: -CGFloat(page) * width + drag)
        .frame(width: width, height: height, alignment: .leading)
        .clipped()
        .contentShape(Rectangle())
        .gesture(
            DragGesture(minimumDistance: 16)
                .onChanged { value in
                    guard abs(value.translation.width) > abs(value.translation.height) else { return }
                    var raw = value.translation.width
                    if page == 0 && raw > 0 { raw /= 3 }
                    if page == pageCount - 1 && raw < 0 { raw /= 3 }
                    drag = raw
                }
                .onEnded { value in
                    guard abs(value.translation.width) > abs(value.translation.height) else {
                        withAnimation(NewOSTheme.springy) { drag = 0 }
                        return
                    }
                    var next = page
                    if value.translation.width < -55 || value.predictedEndTranslation.width < -150 {
                        next += 1
                    }
                    if value.translation.width > 55 || value.predictedEndTranslation.width > 150 {
                        next -= 1
                    }
                    next = max(0, min(pageCount - 1, next))
                    withAnimation(NewOSTheme.panel) {
                        page = next
                        drag = 0
                    }
                    Haptics.selection(enabled: os.hapticsEnabled)
                }
        )
    }

    // MARK: - Page one

    private func pageOne(compact: Bool) -> some View {
        // A clean four-column grid, like the clear style reference. Widgets
        // live on page two, so this page has room to breathe.
        let apps = compact ? Array(pageOneApps.prefix(12)) : pageOneApps
        return VStack(spacing: 0) {
            Color.clear.frame(height: compact ? 2 : 16)
            appGrid(apps, compact: compact)
            Spacer(minLength: 0)
        }
        .padding(.horizontal, 4)
    }

    // MARK: - Page two

    private func pageTwo(compact: Bool) -> some View {
        // The widget page: the two small widgets above the extra large one.
        VStack(spacing: 12) {
            HomeWidgetsRow(compact: compact)
            ExtraLargeWeatherWidget(compact: true)
        }
        .padding(.horizontal, 4)
    }

    // MARK: - Grid

    private func appGrid(_ apps: [NewOSAppID], compact: Bool) -> some View {
        LazyVGrid(
            columns: Array(repeating: GridItem(.flexible(), spacing: 8), count: 4),
            spacing: compact ? 12 : 20
        ) {
            ForEach(apps) { app in
                iconCell(app, size: compact ? 54 : iconSize)
            }
        }
    }

    private func iconCell(_ app: NewOSAppID, size: CGFloat) -> some View {
        Button {
            os.open(app)
        } label: {
            VStack(spacing: 5) {
                NewOSAppIcon(app: app, size: size)
                Text(app.shortTitle)
                    .font(.system(size: 10.5, weight: .regular))
                    .foregroundColor(.white)
                    .shadow(color: .black.opacity(0.45), radius: 1.6, y: 1)
                    .lineLimit(1)
                    .minimumScaleFactor(0.72)
            }
            .frame(maxWidth: .infinity)
        }
        .buttonStyle(IconButtonStyle())
    }

    // MARK: - Page dots

    private var pageDots: some View {
        HStack(spacing: 7) {
            ForEach(0..<pageCount, id: \.self) { index in
                Button {
                    withAnimation(NewOSTheme.panel) { page = index }
                    Haptics.selection(enabled: os.hapticsEnabled)
                } label: {
                    Circle()
                        .fill(Color.white.opacity(index == page ? 0.95 : 0.35))
                        .frame(width: 7, height: 7)
                }
                .buttonStyle(.plain)
            }
        }
        .frame(height: 10)
    }

    // MARK: - Dock

    private var dock: some View {
        HStack(spacing: 0) {
            ForEach(os.dockApps) { app in
                Button {
                    os.open(app)
                } label: {
                    NewOSAppIcon(app: app, size: 62)
                }
                .buttonStyle(IconButtonStyle())
                .frame(maxWidth: .infinity)
            }
        }
        .padding(.horizontal, 12)
        .frame(height: 88)
        .background(
            Capsule()
                .fill(.ultraThinMaterial)
                .environment(\.colorScheme, .dark)
                .opacity(0.40)
        )
        .overlay(
            Capsule().strokeBorder(Color.white.opacity(0.10), lineWidth: 0.6)
        )
        .overlay(
            Capsule().strokeBorder(Color.black.opacity(0.08), lineWidth: 1.0)
        )
        .shadow(color: .black.opacity(0.12), radius: 14, y: 6)
    }

    // MARK: - App Library

    private var libraryPage: some View {
        VStack(alignment: .leading, spacing: 12) {
            HStack(spacing: 8) {
                Image(systemName: "square.grid.2x2.fill")
                    .font(.system(size: 15, weight: .semibold))
                    .foregroundColor(.white.opacity(0.9))
                Text("App Library")
                    .font(.system(size: 21, weight: .bold))
                    .foregroundColor(.white)
                    .shadow(color: .black.opacity(0.35), radius: 4, y: 1)
                Spacer()
            }
            .padding(.horizontal, 6)
            .padding(.top, 2)

            ScrollView(.vertical, showsIndicators: false) {
                VStack(spacing: 12) {
                    ForEach(AppCategory.all) { category in
                        libraryCard(category)
                    }
                }
                .padding(.bottom, 10)
            }
        }
        .padding(.horizontal, 4)
    }

    private func libraryCard(_ category: AppCategory) -> some View {
        VStack(alignment: .leading, spacing: 10) {
            Text(category.title)
                .font(.system(size: 13, weight: .semibold))
                .foregroundColor(.white.opacity(0.72))

            LazyVGrid(
                columns: Array(repeating: GridItem(.flexible(), spacing: 6), count: 4),
                spacing: 12
            ) {
                ForEach(category.apps) { app in
                    Button {
                        os.open(app)
                    } label: {
                        VStack(spacing: 5) {
                            NewOSAppIcon(app: app, size: 50)
                            Text(app.shortTitle)
                                .font(.system(size: 10, weight: .regular))
                                .foregroundColor(.white.opacity(0.92))
                                .lineLimit(1)
                                .minimumScaleFactor(0.7)
                        }
                        .frame(maxWidth: .infinity)
                    }
                    .buttonStyle(IconButtonStyle())
                }
            }
        }
        .padding(12)
        .background(
            RoundedRectangle(cornerRadius: 26, style: .continuous)
                .fill(.ultraThinMaterial)
                .environment(\.colorScheme, .dark)
                .opacity(0.62)
        )
        .overlay(
            RoundedRectangle(cornerRadius: 26, style: .continuous)
                .strokeBorder(Color.white.opacity(0.14), lineWidth: 0.7)
        )
    }

    // MARK: - Spotlight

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

    private var results: [NewOSAppID] {
        guard !searchText.isEmpty else { return NewOSAppID.allApps }
        return NewOSAppID.allApps.filter { $0.title.localizedCaseInsensitiveContains(searchText) }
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

// MARK: - App Library categories

/// One App Library group: a name and the apps inside it.
struct AppCategory: Identifiable {
    let id: String
    let title: String
    let apps: [NewOSAppID]

    static let all: [AppCategory] = [
        AppCategory(id: "communication",
                    title: "Communication",
                    apps: [.phone, .messages, .mail, .facetime, .contacts]),
        AppCategory(id: "creativity",
                    title: "Creativity",
                    apps: [.photos, .camera, .notes, .voiceMemos, .music]),
        AppCategory(id: "information",
                    title: "Information",
                    apps: [.weather, .maps, .calendar, .reminders, .stocks, .health]),
        AppCategory(id: "utilities",
                    title: "Utilities",
                    apps: [.clock, .calculator, .files, .compass, .shortcuts, .terminal]),
        AppCategory(id: "system",
                    title: "System",
                    apps: [.safari, .appleIntelligence, .settings])
    ]
}

// MARK: - Button style

/// A small press scale that suits icon buttons.
struct IconButtonStyle: ButtonStyle {
    func makeBody(configuration: Configuration) -> some View {
        configuration.label
            .scaleEffect(configuration.isPressed ? 0.90 : 1)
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
