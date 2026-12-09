import SwiftUI
import UIKit

/// Shared chrome for the built-in apps, built like a real iOS app:
/// a large title, an opaque system background and a small Home control.
struct AppScaffold<Content: View>: View {
    @EnvironmentObject private var os: NewOSState

    let title: String
    var subtitle: String? = nil
    var showsHomeButton: Bool = true
    var background: Color = Color(uiColor: UIColor.systemBackground)
    let content: Content

    init(title: String,
         subtitle: String? = nil,
         showsHomeButton: Bool = true,
         background: Color = Color(uiColor: UIColor.systemBackground),
         @ViewBuilder content: () -> Content) {
        self.title = title
        self.subtitle = subtitle
        self.showsHomeButton = showsHomeButton
        self.background = background
        self.content = content()
    }

    var body: some View {
        VStack(alignment: .leading, spacing: 0) {
            header
                .padding(.top, 68)
                .padding(.horizontal, 20)
                .padding(.bottom, 10)

            content
                .frame(maxWidth: .infinity, maxHeight: .infinity)
        }
        .frame(maxWidth: .infinity, maxHeight: .infinity)
        .background(background.ignoresSafeArea())
    }

    private var header: some View {
        HStack(alignment: .center, spacing: 12) {
            VStack(alignment: .leading, spacing: 1) {
                Text(title)
                    .font(.system(size: 32, weight: .bold))
                    .foregroundColor(.primary)
                if let subtitle = subtitle {
                    Text(subtitle)
                        .font(.system(size: 13))
                        .foregroundColor(.secondary)
                }
            }

            Spacer(minLength: 0)

            if showsHomeButton {
                Button(action: { os.goHome() }) {
                    Image(systemName: "chevron.down")
                        .font(.system(size: 12, weight: .semibold))
                        .foregroundColor(.primary.opacity(0.75))
                        .frame(width: 30, height: 30)
                        .background(Circle().fill(Color.primary.opacity(0.08)))
                }
                .buttonStyle(IconButtonStyle())
            }
        }
    }
}

/// A small section heading, used by Settings and other list pages.
struct SectionLabel: View {
    let text: String

    var body: some View {
        HStack(spacing: 6) {
            Text(text.uppercased())
                .font(.system(size: 12, weight: .regular))
                .foregroundColor(.secondary)
            Spacer()
        }
        .padding(.horizontal, 4)
        .padding(.top, 14)
    }
}
