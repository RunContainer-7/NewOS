import SwiftUI
import UIKit

/// The iOS 27 Home Screen. One clean page of large clear icons, a glass dock
/// and the Search pill. A left swipe opens the App Library. There are no icon
/// labels, widgets or page dots, so the page matches the clear style reference.
struct HomeScreenView: View {
    @EnvironmentObject private var os: NewOSState

    @State private var showSearch = false
    @State private var searchText = ""
    @State private var page = SmokeTour.initialHomePage
    @State private var drag: CGFloat = 0
    @State private var libraryQuery = ""

    private let pageCount = 2

    /// Terminal is not a real iOS app. Keep it in the App Library, out of the
    /// clean Home Screen grid.
    private var homeApps: [NewOSAppID] {
        NewOSAppID.library.filter { $0 != .terminal }
    }

    var body: some View {
        GeometryReader { geo in
            let compact = geo.size.height < 740
            let iconSize: CGFloat = compact ? 54 : 72
            let rowGap: CGFloat = compact ? 10 : 20
            let pagerHeight = max(300, geo.size.height - 64)

            ZStack(alignment: .bottom) {
                VStack(spacing: 0) {
                    Color.clear.frame(height: 56)

                    pager(width: geo.size.width,
                          height: pagerHeight,
                          iconSize: iconSize,
                          rowGap: rowGap,
                          compact: compact)

                    Spacer(minLength: 0)
                }

                if page == 0 {
                    bottomChrome(iconSize: compact ? 56 : 72)
                        .padding(.bottom, 16)
                }
            }
            .frame(width: geo.size.width, height: geo.size.height)
            .contentShape(Rectangle())
            .simultaneousGesture(pageGesture)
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

    private func pager(width: CGFloat,
                       height: CGFloat,
                       iconSize: CGFloat,
                       rowGap: CGFloat,
                       compact: Bool) -> some View {
        HStack(spacing: 0) {
            homePage(iconSize: iconSize, rowGap: rowGap, compact: compact)
                .frame(width: width, height: height)
            libraryPage
                .frame(width: width, height: height)
        }
        .frame(width: width * CGFloat(pageCount), height: height, alignment: .leading)
        .offset(x: -CGFloat(page) * width + drag)
        .frame(width: width, height: height, alignment: .leading)
        .clipped()
    }

    /// A short, clearly horizontal drag changes the page. The threshold is low
    /// so the page turns before the phone's own edge swipe takes over.
    private var pageGesture: some Gesture {
        DragGesture(minimumDistance: 5)
            .onChanged { value in
                guard abs(value.translation.width) > abs(value.translation.height) else { return }
                var raw = value.translation.width
                if (page == 0 && raw > 0) || (page == pageCount - 1 && raw < 0) {
                    raw /= 3
                }
                drag = raw
            }
            .onEnded { value in
                let horizontal = abs(value.translation.width) > abs(value.translation.height)
                guard horizontal else {
                    withAnimation(NewOSTheme.springy) { drag = 0 }
                    return
                }

                let dx = value.translation.width
                let predicted = value.predictedEndTranslation.width
                var next = page
                if dx < -16 || predicted < -52 { next += 1 }
                if dx > 16 || predicted > 52 { next -= 1 }
                next = max(0, min(pageCount - 1, next))

                let changed = next != page
                withAnimation(.spring(response: 0.28, dampingFraction: 0.88)) {
                    page = next
                    drag = 0
                }
                if changed {
                    Haptics.selection(enabled: os.hapticsEnabled)
                }
            }
    }

    // MARK: - Page one

    private func homePage(iconSize: CGFloat,
                          rowGap: CGFloat,
                          compact: Bool) -> some View {
        VStack(spacing: 0) {
            Color.clear.frame(height: compact ? 32 : 72)

            LazyVGrid(
                columns: Array(repeating: GridItem(.flexible(), spacing: 8), count: 4),
                spacing: rowGap
            ) {
                ForEach(homeApps) { app in
                    Button {
                        os.open(app)
                    } label: {
                        NewOSAppIcon(app: app, size: iconSize)
                            .frame(maxWidth: .infinity)
                    }
                    .buttonStyle(IconButtonStyle())
                }
            }
            .padding(.horizontal, 4)

            Spacer(minLength: 0)
        }
    }

    // MARK: - App Library

    private var libraryPage: some View {
        VStack(alignment: .leading, spacing: 12) {
            HStack(spacing: 7) {
                Image(systemName: "magnifyingglass")
                    .font(.system(size: 15, weight: .semibold))
                TextField("App Library", text: $libraryQuery)
                    .font(.system(size: 16))
                    .textInputAutocapitalization(.never)
                    .disableAutocorrection(true)
            }
            .foregroundColor(.white.opacity(0.92))
            .environment(\.colorScheme, .dark)
            .padding(.horizontal, 12)
            .frame(height: 38)
            .background(
                Capsule()
                    .fill(.ultraThinMaterial)
                    .environment(\.colorScheme, .dark)
            )
            .overlay(
                Capsule()
                    .strokeBorder(Color.white.opacity(0.14), lineWidth: 0.6)
            )
            .padding(.horizontal, 8)
            .padding(.top, 4)

            ScrollView(.vertical, showsIndicators: false) {
                LazyVGrid(
                    columns: [GridItem(.flexible(), spacing: 12),
                              GridItem(.flexible(), spacing: 12)],
                    spacing: 12
                ) {
                    ForEach(filteredCategories) { category in
                        libraryCard(category)
                    }
                }
                .padding(.horizontal, 8)
                .padding(.bottom, 28)
            }
        }
        .frame(maxWidth: .infinity, maxHeight: .infinity, alignment: .top)
    }

    private var filteredCategories: [AppCategory] {
        let query = libraryQuery.trimmingCharacters(in: .whitespaces)
        guard !query.isEmpty else { return AppCategory.all }
        return AppCategory.all.compactMap { category in
            let matches = category.apps.filter {
                $0.title.localizedCaseInsensitiveContains(query)
            }
            guard !matches.isEmpty else { return nil }
            return AppCategory(id: category.id, title: category.title, apps: matches)
        }
    }

    private func libraryCard(_ category: AppCategory) -> some View {
        VStack(alignment: .leading, spacing: 8) {
            Text(category.title)
                .font(.system(size: 12.5, weight: .semibold))
                .foregroundColor(.white.opacity(0.88))
                .lineLimit(1)

            LazyVGrid(
                columns: Array(repeating: GridItem(.flexible(), spacing: 4), count: 3),
                spacing: 8
            ) {
                ForEach(category.apps) { app in
                    Button {
                        os.open(app)
                    } label: {
                        NewOSAppIcon(app: app, size: 42)
                    }
                    .buttonStyle(IconButtonStyle())
                    .frame(maxWidth: .infinity)
                }
            }
        }
        .frame(height: 150, alignment: .top)
        .padding(11)
        .background(
            ZStack {
                RoundedRectangle(cornerRadius: 26, style: .continuous)
                    .fill(.ultraThinMaterial)
                    .environment(\.colorScheme, .dark)
                RoundedRectangle(cornerRadius: 26, style: .continuous)
                    .fill(Color.black.opacity(0.22))
            }
        )
        .overlay(
            RoundedRectangle(cornerRadius: 26, style: .continuous)
                .strokeBorder(Color.white.opacity(0.10), lineWidth: 0.6)
        )
    }

    // MARK: - Bottom chrome

    private func bottomChrome(iconSize: CGFloat) -> some View {
        VStack(spacing: 9) {
            IOSSearchPill {
                withAnimation(NewOSTheme.panel) {
                    searchText = ""
                    showSearch = true
                }
            }

            dock(iconSize: iconSize)
        }
    }

    private func dock(iconSize: CGFloat) -> some View {
        let height = iconSize + 16
        return HStack(spacing: 0) {
            ForEach(os.dockApps) { app in
                Button {
                    os.open(app)
                } label: {
                    NewOSAppIcon(app: app, size: iconSize)
                }
                .buttonStyle(IconButtonStyle())
                .frame(maxWidth: .infinity)
            }
        }
        .padding(.horizontal, 12)
        .frame(height: height)
        .background(
            RoundedRectangle(cornerRadius: height * 0.36, style: .continuous)
                .fill(.ultraThinMaterial)
                .environment(\.colorScheme, .dark)
        )
        .overlay(
            RoundedRectangle(cornerRadius: height * 0.36, style: .continuous)
                .fill(Color.white.opacity(0.05))
                .allowsHitTesting(false)
        )
        .overlay(
            RoundedRectangle(cornerRadius: height * 0.36, style: .continuous)
                .strokeBorder(Color.black.opacity(0.32), lineWidth: 1)
                .allowsHitTesting(false)
        )
        .overlay(
            RoundedRectangle(cornerRadius: height * 0.36, style: .continuous)
                .strokeBorder(
                    LinearGradient(
                        colors: [Color.white.opacity(0.34),
                                 Color.white.opacity(0.05),
                                 Color.white.opacity(0.16)],
                        startPoint: .topLeading,
                        endPoint: .bottomTrailing
                    ),
                    lineWidth: 0.8
                )
                .allowsHitTesting(false)
        )
        .shadow(color: Color.black.opacity(0.12), radius: 12, y: 5)
        .padding(.horizontal, 2)
    }

    // MARK: - Spotlight

    private var searchOverlay: some View {
        ZStack {
            Color.black.opacity(0.30)
                .background(.ultraThinMaterial)
                .environment(\.colorScheme, .dark)
                .ignoresSafeArea()
                .onTapGesture { closeSearch() }

            VStack(spacing: 14) {
                HStack(spacing: 10) {
                    HStack(spacing: 7) {
                        Image(systemName: "magnifyingglass")
                            .font(.system(size: 15, weight: .semibold))
                            .foregroundColor(.white.opacity(0.5))
                        TextField("Search", text: $searchText)
                            .font(.system(size: 17))
                            .foregroundColor(.white)
                            .textInputAutocapitalization(.never)
                            .disableAutocorrection(true)
                    }
                    .padding(.horizontal, 12)
                    .frame(height: 40)
                    .background(
                        RoundedRectangle(cornerRadius: 20, style: .continuous)
                            .fill(.ultraThinMaterial)
                            .environment(\.colorScheme, .dark)
                    )
                    .overlay(
                        RoundedRectangle(cornerRadius: 20, style: .continuous)
                            .strokeBorder(Color.white.opacity(0.14), lineWidth: 0.6)
                    )

                    Button("Cancel") { closeSearch() }
                        .font(.system(size: 16))
                        .foregroundColor(.white)
                }

                ScrollView(.vertical, showsIndicators: false) {
                    VStack(spacing: 2) {
                        ForEach(results) { app in
                            Button {
                                closeSearch()
                                os.open(app)
                            } label: {
                                HStack(spacing: 12) {
                                    NewOSAppIcon(app: app, size: 40)
                                    Text(app.title)
                                        .font(.system(size: 17))
                                        .foregroundColor(.white)
                                    Spacer(minLength: 0)
                                    Image(systemName: "chevron.right")
                                        .font(.system(size: 12, weight: .semibold))
                                        .foregroundColor(.white.opacity(0.28))
                                }
                                .padding(.horizontal, 12)
                                .frame(height: 54)
                                .background(
                                    RoundedRectangle(cornerRadius: 14, style: .continuous)
                                        .fill(Color.white.opacity(0.06))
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
        return NewOSAppID.allApps.filter {
            $0.title.localizedCaseInsensitiveContains(searchText)
        }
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
                    apps: [.photos, .camera, .music, .notes, .voiceMemos]),
        AppCategory(id: "information",
                    title: "Information",
                    apps: [.weather, .maps, .calendar, .reminders, .stocks, .health]),
        AppCategory(id: "utilities",
                    title: "Utilities",
                    apps: [.clock, .calculator, .files, .compass, .shortcuts, .terminal]),
        AppCategory(id: "other",
                    title: "Other",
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
