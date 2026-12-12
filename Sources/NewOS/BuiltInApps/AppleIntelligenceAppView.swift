import SwiftUI
import UIKit

/// Apple Intelligence in NewOS: one place for Siri, Writing Tools, the
/// notification summary and Visual Intelligence. Everything runs on the
/// device. There is no model and no network: the tools use clear rules.
struct AppleIntelligenceAppView: View {
    @EnvironmentObject private var os: NewOSState

    @State private var writingText = "The new phone is very fast. the battery lasts all day. i like it a lot."
    @State private var writingResult: String?
    @State private var writingTool: String?
    @State private var showSummary = false

    var body: some View {
        ZStack {
            LinearGradient(colors: [Color(white: 0.06), Color(red: 0.05, green: 0.06, blue: 0.12)],
                           startPoint: .top, endPoint: .bottom)
                .ignoresSafeArea()

            ScrollView(.vertical, showsIndicators: false) {
                VStack(alignment: .leading, spacing: 16) {
                    header
                    siriCard
                    writingCard
                    summaryCard
                    visualCard
                    footer
                }
                .padding(.horizontal, 20)
                .padding(.top, 62)
                .padding(.bottom, 40)
            }

            VStack {
                HStack {
                    Spacer()
                    Button {
                        os.goHome()
                    } label: {
                        Image(systemName: "chevron.down")
                            .font(.system(size: 12, weight: .semibold))
                            .foregroundColor(.white.opacity(0.85))
                            .frame(width: 32, height: 32)
                            .background(Circle().fill(Color.white.opacity(0.14)))
                    }
                    .buttonStyle(IconButtonStyle())
                }
                .padding(.horizontal, 20)
                .padding(.top, 58)
                Spacer()
            }
        }
        .environment(\.colorScheme, .dark)
    }

    // MARK: - Header

    private var header: some View {
        HStack(spacing: 14) {
            AIOrbView(size: 54, isActive: true)

            VStack(alignment: .leading, spacing: 2) {
                Text("Apple Intelligence")
                    .font(.system(size: 27, weight: .bold))
                    .foregroundColor(.white)
                Text(os.appleIntelligence ? "On device, no network" : "Turned off in Settings")
                    .font(.system(size: 12))
                    .foregroundColor(.white.opacity(0.6))
            }
            Spacer(minLength: 0)
        }
    }

    // MARK: - Siri

    private var siriCard: some View {
        Button {
            os.activateSiri()
        } label: {
            HStack(spacing: 12) {
                Image(systemName: "waveform")
                    .font(.system(size: 20, weight: .semibold))
                    .foregroundColor(.white)
                    .frame(width: 44, height: 44)
                    .background(Circle().fill(NewOSTheme.siriGradient))

                VStack(alignment: .leading, spacing: 2) {
                    Text("Siri")
                        .font(.system(size: 16, weight: .semibold))
                        .foregroundColor(.white)
                    Text("Ask by text. Opens apps, sets timers, changes settings.")
                        .font(.system(size: 11))
                        .foregroundColor(.white.opacity(0.62))
                        .lineLimit(2)
                }

                Spacer(minLength: 0)

                Image(systemName: "chevron.right")
                    .font(.system(size: 12, weight: .semibold))
                    .foregroundColor(.white.opacity(0.4))
            }
            .padding(14)
            .liquidGlass(cornerRadius: 24, fillOpacity: 0.16, interactive: false)
        }
        .buttonStyle(.plain)
    }

    // MARK: - Writing tools

    private var writingCard: some View {
        VStack(alignment: .leading, spacing: 10) {
            HStack(spacing: 8) {
                Image(systemName: "text.badge.checkmark")
                    .font(.system(size: 15, weight: .semibold))
                    .foregroundColor(Color(red: 0.68, green: 0.74, blue: 1.0))
                Text("Writing Tools")
                    .font(.system(size: 16, weight: .semibold))
                    .foregroundColor(.white)
                Spacer()
            }

            WritingTextView(text: $writingText)
                .frame(height: 92)
                .padding(8)
                .background(
                    RoundedRectangle(cornerRadius: 14, style: .continuous)
                        .fill(Color.white.opacity(0.08))
                )
                .onChange(of: writingText) { _ in
                    writingResult = nil
                    writingTool = nil
                }

            HStack(spacing: 8) {
                writingButton("Proofread", symbol: "checkmark.circle")
                writingButton("Rewrite", symbol: "wand.and.stars")
                writingButton("Summarize", symbol: "text.alignleft")
            }

            if let result = writingResult, let tool = writingTool {
                VStack(alignment: .leading, spacing: 3) {
                    Text(tool.uppercased())
                        .font(.system(size: 9, weight: .bold))
                        .kerning(0.6)
                        .foregroundColor(Color(red: 0.68, green: 0.74, blue: 1.0))
                    Text(result)
                        .font(.system(size: 13))
                        .foregroundColor(.white)
                        .fixedSize(horizontal: false, vertical: true)
                }
                .padding(10)
                .frame(maxWidth: .infinity, alignment: .leading)
                .background(
                    RoundedRectangle(cornerRadius: 12, style: .continuous)
                        .fill(Color(red: 0.30, green: 0.36, blue: 0.70).opacity(0.35))
                )
                .transition(.opacity)
            }

            Text("These tools use simple on-device rules. They are not Apple's models.")
                .font(.system(size: 10))
                .foregroundColor(.white.opacity(0.45))
        }
        .padding(14)
        .liquidGlass(cornerRadius: 24, fillOpacity: 0.14, interactive: false)
    }

    private func writingButton(_ title: String, symbol: String) -> some View {
        Button {
            run(tool: title)
        } label: {
            HStack(spacing: 4) {
                Image(systemName: symbol)
                    .font(.system(size: 10, weight: .semibold))
                Text(title)
                    .font(.system(size: 11, weight: .semibold))
            }
            .foregroundColor(.white)
            .padding(.horizontal, 10)
            .padding(.vertical, 7)
            .background(Capsule().fill(Color.white.opacity(0.14)))
        }
        .buttonStyle(IconButtonStyle())
    }

    private func run(tool: String) {
        withAnimation(NewOSTheme.springy) {
            writingTool = tool
            switch tool {
            case "Proofread":
                var text = writingText.replacingOccurrences(of: "  ", with: " ")
                text = text.trimmingCharacters(in: .whitespacesAndNewlines)
                text = text.replacingOccurrences(of: " i ", with: " I ")
                writingResult = text
            case "Rewrite":
                let sentences = writingText
                    .split(separator: ".", omittingEmptySubsequences: true)
                    .map { $0.trimmingCharacters(in: .whitespacesAndNewlines).capitalized }
                writingResult = sentences.joined(separator: ". ") + "."
            default:
                let first = writingText
                    .split(separator: ".", omittingEmptySubsequences: true)
                    .first
                    .map { $0.trimmingCharacters(in: .whitespacesAndNewlines) } ?? writingText
                let words = writingText.split(separator: " ").count
                writingResult = "\(first). That is the main point. \(words) words in total."
            }
        }
        Haptics.impact(.light, enabled: os.hapticsEnabled)
    }

    // MARK: - Notification summary

    private var summaryCard: some View {
        VStack(alignment: .leading, spacing: 10) {
            HStack(spacing: 8) {
                Image(systemName: "bell.badge")
                    .font(.system(size: 15, weight: .semibold))
                    .foregroundColor(Color(red: 1.0, green: 0.72, blue: 0.32))
                Text("Notification Summary")
                    .font(.system(size: 16, weight: .semibold))
                    .foregroundColor(.white)
                Spacer()
                Text("\(os.notifications.count)")
                    .font(.system(size: 12, weight: .semibold))
                    .foregroundColor(.white.opacity(0.6))
            }

            if os.notifications.isEmpty {
                Text("No new notifications. A timer or a permission alert will show here.")
                    .font(.system(size: 12))
                    .foregroundColor(.white.opacity(0.55))
            } else if showSummary {
                let titles = os.notifications.prefix(3).map { $0.title }
                Text("\(os.notifications.count) notifications: " + titles.joined(separator: ", ") + ".")
                    .font(.system(size: 12))
                    .foregroundColor(.white.opacity(0.8))
                    .fixedSize(horizontal: false, vertical: true)
            }

            Button {
                withAnimation(NewOSTheme.springy) { showSummary.toggle() }
            } label: {
                Text(showSummary ? "Hide summary" : "Summarize my notifications")
                    .font(.system(size: 12, weight: .semibold))
                    .foregroundColor(.white)
                    .padding(.horizontal, 12)
                    .padding(.vertical, 7)
                    .background(Capsule().fill(Color.white.opacity(0.14)))
            }
            .buttonStyle(IconButtonStyle())
        }
        .padding(14)
        .liquidGlass(cornerRadius: 24, fillOpacity: 0.14, interactive: false)
    }

    // MARK: - Visual Intelligence

    private var visualCard: some View {
        Button {
            os.open(.camera)
        } label: {
            HStack(spacing: 12) {
                Image(systemName: "viewfinder")
                    .font(.system(size: 20, weight: .semibold))
                    .foregroundColor(.white)
                    .frame(width: 44, height: 44)
                    .background(
                        LinearGradient(colors: [Color(red: 0.36, green: 0.56, blue: 1.0),
                                                Color(red: 0.62, green: 0.36, blue: 0.96)],
                                       startPoint: .topLeading, endPoint: .bottomTrailing)
                    )
                    .clipShape(RoundedRectangle(cornerRadius: 13, style: .continuous))

                VStack(alignment: .leading, spacing: 2) {
                    Text("Visual Intelligence")
                        .font(.system(size: 16, weight: .semibold))
                        .foregroundColor(.white)
                    Text("Open the camera to look at the world.")
                        .font(.system(size: 11))
                        .foregroundColor(.white.opacity(0.6))
                }

                Spacer(minLength: 0)

                Image(systemName: "chevron.right")
                    .font(.system(size: 12, weight: .semibold))
                    .foregroundColor(.white.opacity(0.4))
            }
            .padding(14)
            .liquidGlass(cornerRadius: 24, fillOpacity: 0.14, interactive: false)
        }
        .buttonStyle(.plain)
    }

    private var footer: some View {
        Text("Apple Intelligence in NewOS is a recreation. It runs fully on this phone. It does not send your text anywhere, and it is not Apple's software.")
            .font(.system(size: 10))
            .foregroundColor(.white.opacity(0.4))
            .fixedSize(horizontal: false, vertical: true)
            .padding(.top, 4)
    }
}

/// A clear, dark text view for Writing Tools. `TextEditor` on iOS 15 always
/// paints a white background, so this small bridge keeps the glass readable.
struct WritingTextView: UIViewRepresentable {
    @Binding var text: String

    func makeUIView(context: Context) -> UITextView {
        let view = UITextView()
        view.backgroundColor = .clear
        view.textColor = .white
        view.tintColor = .white
        view.font = UIFont.systemFont(ofSize: 13)
        view.textContainerInset = .zero
        view.delegate = context.coordinator
        view.text = text
        return view
    }

    func updateUIView(_ uiView: UITextView, context: Context) {
        if uiView.text != text { uiView.text = text }
    }

    func makeCoordinator() -> Coordinator { Coordinator(text: $text) }

    final class Coordinator: NSObject, UITextViewDelegate {
        let text: Binding<String>
        init(text: Binding<String>) { self.text = text }
        func textViewDidChange(_ textView: UITextView) {
            text.wrappedValue = textView.text
        }
    }
}
