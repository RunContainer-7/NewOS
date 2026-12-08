import SwiftUI

/// Shared chrome for the built-in apps: a glass header with the app name
/// and a button that returns to the Home Screen.
struct AppScaffold<Content: View>: View {
    @EnvironmentObject private var os: NewOSState
    @Environment(\.glassDarkMode) private var darkMode

    let title: String
    var subtitle: String? = nil
    var showsHomeButton: Bool = true
    let content: Content

    init(title: String,
         subtitle: String? = nil,
         showsHomeButton: Bool = true,
         @ViewBuilder content: () -> Content) {
        self.title = title
        self.subtitle = subtitle
        self.showsHomeButton = showsHomeButton
        self.content = content()
    }

    var body: some View {
        GeometryReader { geo in
            VStack(spacing: 12) {
                header
                content
                    .frame(maxWidth: .infinity, maxHeight: .infinity)
            }
            .padding(.top, max(20, geo.safeAreaInsets.top + 14))
            .padding(.bottom, max(24, geo.safeAreaInsets.bottom + 30))
            .frame(maxWidth: .infinity, maxHeight: .infinity)
        }
    }

    private var header: some View {
        HStack(spacing: 12) {
            VStack(alignment: .leading, spacing: 2) {
                Text(title)
                    .font(.system(size: 24, weight: .bold, design: .rounded))
                    .foregroundColor(NewOSTheme.primary(darkMode))
                if let subtitle = subtitle {
                    Text(subtitle)
                        .font(.system(size: 10, weight: .medium))
                        .foregroundColor(NewOSTheme.secondary(darkMode))
                }
            }

            Spacer()

            if showsHomeButton {
                Button(action: { os.goHome() }) {
                    HStack(spacing: 5) {
                        Image(systemName: "chevron.left")
                            .font(.system(size: 10, weight: .bold))
                        Text("Home")
                            .font(.system(size: 11, weight: .semibold))
                    }
                    .foregroundColor(NewOSTheme.primary(darkMode))
                    .padding(.horizontal, 12)
                    .padding(.vertical, 8)
                    .liquidGlass(cornerRadius: 16, interactive: false)
                }
                .buttonStyle(IconButtonStyle())
            }
        }
        .padding(.horizontal, 20)
    }
}

/// A small heading used inside settings-style pages.
struct SectionLabel: View {
    @Environment(\.glassDarkMode) private var darkMode

    let text: String

    var body: some View {
        HStack(spacing: 6) {
            Text(text.uppercased())
                .font(.system(size: 10, weight: .bold))
                .kerning(1.1)
                .foregroundColor(NewOSTheme.secondary(darkMode))
            Spacer()
        }
        .padding(.horizontal, 6)
        .padding(.top, 4)
    }
}
