import SwiftUI
import WebKit

/// A compact glass browser built on `WKWebView`.
struct BrowserAppView: View {
    @EnvironmentObject private var os: NewOSState

    @StateObject private var model = BrowserModel()
    @State private var addressText: String = "https://www.apple.com"

    private let homeURL = URL(string: "https://www.apple.com")!

    var body: some View {
        AppScaffold(title: "Browser", subtitle: "WKWebView on legacy silicon") {
            ZStack(alignment: .bottom) {
                WebView(initialURL: homeURL, model: model)
                    .clipShape(RoundedRectangle(cornerRadius: 22, style: .continuous))
                    .overlay(
                        RoundedRectangle(cornerRadius: 22, style: .continuous)
                            .strokeBorder(Color.white.opacity(0.16), lineWidth: 1)
                    )
                    .padding(.horizontal, 12)
                    .padding(.bottom, 6)

                urlBar
                    .padding(.horizontal, 14)
                    .padding(.bottom, 8)
            }
        }
    }

    // MARK: URL bar

    private var urlBar: some View {
        VStack(spacing: 8) {
            if model.isLoading {
                GlassProgressBar(value: model.progress, height: 2, tint: Color(red: 0.45, green: 0.75, blue: 1.0))
            }

            HStack(spacing: 8) {
                Button(action: { model.goBack() }) {
                    Image(systemName: "chevron.left")
                        .font(.system(size: 12, weight: .bold))
                        .foregroundColor(model.canGoBack ? .white : .white.opacity(0.3))
                        .frame(width: 28, height: 28)
                }
                .buttonStyle(IconButtonStyle())
                .disabled(!model.canGoBack)

                Button(action: { model.goForward() }) {
                    Image(systemName: "chevron.right")
                        .font(.system(size: 12, weight: .bold))
                        .foregroundColor(model.canGoForward ? .white : .white.opacity(0.3))
                        .frame(width: 28, height: 28)
                }
                .buttonStyle(IconButtonStyle())
                .disabled(!model.canGoForward)

                TextField("Search or enter address", text: $addressText)
                    .font(.system(size: 12, weight: .medium))
                    .foregroundColor(.white)
                    .accentColor(.white)
                    .autocapitalization(.none)
                    .disableAutocorrection(true)
                    .keyboardType(.URL)
                    .submitLabel(.go)
                    .onSubmit { open(addressText) }

                if model.isLoading {
                    Button(action: { model.stop() }) {
                        Image(systemName: "xmark")
                            .font(.system(size: 11, weight: .bold))
                            .foregroundColor(.white)
                            .frame(width: 28, height: 28)
                    }
                    .buttonStyle(IconButtonStyle())
                } else {
                    Button(action: { model.reload() }) {
                        Image(systemName: "arrow.clockwise")
                            .font(.system(size: 12, weight: .bold))
                            .foregroundColor(.white)
                            .frame(width: 28, height: 28)
                    }
                    .buttonStyle(IconButtonStyle())
                }
            }
        }
        .padding(.horizontal, 12)
        .padding(.vertical, 10)
        .liquidGlass(cornerRadius: 24, fillOpacity: 0.38, interactive: false)
    }

    // MARK: Navigation

    private func open(_ raw: String) {
        var text = raw.trimmingCharacters(in: .whitespacesAndNewlines)
        guard !text.isEmpty else { return }

        if !text.contains("://") {
            let looksLikeHost = text.contains(".") && !text.contains(" ")
            if looksLikeHost {
                text = "https://" + text
            } else {
                let query = text.addingPercentEncoding(withAllowedCharacters: .urlQueryAllowed) ?? text
                text = "https://duckduckgo.com/?q=" + query
            }
        }

        guard let url = URL(string: text) else { return }
        addressText = text
        model.load(url)
        Haptics.impact(.light, enabled: os.hapticsEnabled)
    }
}

// MARK: - Browser model

/// Holds the web view and publishes its navigation state to SwiftUI.
final class BrowserModel: ObservableObject {
    @Published var isLoading: Bool = false
    @Published var progress: Double = 0
    @Published var canGoBack: Bool = false
    @Published var canGoForward: Bool = false

    weak var webView: WKWebView?

    func load(_ url: URL) {
        webView?.load(URLRequest(url: url))
    }

    func reload() {
        webView?.reload()
    }

    func stop() {
        webView?.stopLoading()
    }

    func goBack() {
        webView?.goBack()
    }

    func goForward() {
        webView?.goForward()
    }
}

// MARK: - WKWebView bridge

struct WebView: UIViewRepresentable {
    let initialURL: URL
    @ObservedObject var model: BrowserModel

    func makeCoordinator() -> Coordinator {
        Coordinator(model: model)
    }

    func makeUIView(context: Context) -> WKWebView {
        let configuration = WKWebViewConfiguration()
        configuration.allowsInlineMediaPlayback = true

        let webView = WKWebView(frame: .zero, configuration: configuration)
        webView.navigationDelegate = context.coordinator
        webView.allowsBackForwardNavigationGestures = true
        webView.isOpaque = false
        webView.backgroundColor = .clear
        webView.scrollView.backgroundColor = .clear
        webView.scrollView.contentInsetAdjustmentBehavior = .never

        model.webView = webView
        context.coordinator.startObserving(webView)
        webView.load(URLRequest(url: initialURL))

        return webView
    }

    func updateUIView(_ webView: WKWebView, context: Context) {
        // The model drives all navigation, so there is nothing to push.
    }

    static func dismantleUIView(_ webView: WKWebView, coordinator: Coordinator) {
        coordinator.stopObserving()
    }

    final class Coordinator: NSObject, WKNavigationDelegate {
        private let model: BrowserModel
        private var progressObservation: NSKeyValueObservation?

        init(model: BrowserModel) {
            self.model = model
        }

        func startObserving(_ webView: WKWebView) {
            progressObservation = webView.observe(\.estimatedProgress, options: [.new]) { [weak self] view, _ in
                let value = view.estimatedProgress
                DispatchQueue.main.async {
                    self?.model.progress = value
                }
            }
        }

        func stopObserving() {
            progressObservation?.invalidate()
            progressObservation = nil
        }

        func webView(_ webView: WKWebView, didStartProvisionalNavigation navigation: WKNavigation!) {
            sync(webView, loading: true)
        }

        func webView(_ webView: WKWebView, didFinish navigation: WKNavigation!) {
            sync(webView, loading: false)
        }

        func webView(_ webView: WKWebView, didFail navigation: WKNavigation!, withError error: Error) {
            sync(webView, loading: false)
        }

        func webView(_ webView: WKWebView, didFailProvisionalNavigation navigation: WKNavigation!, withError error: Error) {
            sync(webView, loading: false)
        }

        private func sync(_ webView: WKWebView, loading: Bool) {
            let canGoBack = webView.canGoBack
            let canGoForward = webView.canGoForward
            DispatchQueue.main.async {
                self.model.isLoading = loading
                self.model.canGoBack = canGoBack
                self.model.canGoForward = canGoForward
                if !loading {
                    self.model.progress = 1
                }
            }
        }
    }
}
