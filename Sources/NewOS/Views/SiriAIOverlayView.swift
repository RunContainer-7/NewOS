import SwiftUI
import Foundation

/// The assistant overlay. It shows an iridescent border around the screen
/// and a glass prompt bar. It has no network access: every answer comes
/// from `AssistantEngine`.
struct SiriAIOverlayView: View {
    @EnvironmentObject private var os: NewOSState
    @Environment(\.glassDarkMode) private var darkMode

    @State private var messages: [AssistantMessage] = [
        AssistantMessage(isUser: false,
                         text: "NewOS Intelligence here. I work offline. Ask me to open an app, change the wallpaper, or set a timer.")
    ]
    @State private var input: String = ""
    @State private var isThinking = false
    @State private var showSuggestions = true

    var body: some View {
        ZStack {
            // Dimmed backdrop. A tap closes the assistant.
            Color.black.opacity(0.50)
                .ignoresSafeArea()
                .contentShape(Rectangle())
                .onTapGesture { os.deactivateSiri() }

            RainbowEdgeGlow()

            VStack(spacing: 12) {
                header

                conversation

                if showSuggestions {
                    suggestionRow
                }

                promptBar
            }
            .padding(.horizontal, 20)
            .padding(.top, 56)
            .padding(.bottom, 26)
        }
        .animation(NewOSTheme.panel, value: messages.count)
    }

    // MARK: Header

    private var header: some View {
        HStack(spacing: 12) {
            AIOrbView(size: 38, isActive: true)

            VStack(alignment: .leading, spacing: 2) {
                Text("NewOS Intelligence")
                    .font(.system(size: 15, weight: .semibold))
                    .foregroundColor(.white)
                Text(isThinking ? "Thinking on device…" : os.assistantStatus)
                    .font(.system(size: 10, weight: .regular))
                    .foregroundColor(.white.opacity(0.65))
                    .lineLimit(1)
            }

            Spacer()

            Button(action: { os.deactivateSiri() }) {
                Image(systemName: "xmark")
                    .font(.system(size: 12, weight: .bold))
                    .foregroundColor(.white.opacity(0.85))
                    .frame(width: 32, height: 32)
                    .liquidGlass(cornerRadius: 16, interactive: false)
            }
            .buttonStyle(IconButtonStyle())
        }
    }

    // MARK: Conversation

    private var conversation: some View {
        ScrollViewReader { proxy in
            ScrollView(.vertical, showsIndicators: false) {
                VStack(alignment: .leading, spacing: 9) {
                    ForEach(messages) { message in
                        AssistantBubble(message: message)
                            .id(message.id)
                    }

                    if isThinking {
                        AssistantBubble(message: AssistantMessage(isUser: false, text: "…"))
                            .id("thinking")
                            .opacity(0.7)
                    }
                }
                .padding(.vertical, 4)
            }
            .frame(maxHeight: 320)
            .onChange(of: messages.count) { _ in
                guard let lastID = messages.last?.id else { return }
                withAnimation(NewOSTheme.springy) {
                    proxy.scrollTo(lastID, anchor: .bottom)
                }
            }
        }
    }

    // MARK: Suggestions

    private var suggestionRow: some View {
        ScrollView(.horizontal, showsIndicators: false) {
            HStack(spacing: 8) {
                ForEach(AssistantEngine.suggestions, id: \.self) { suggestion in
                    Button(action: { send(text: suggestion) }) {
                        Text(suggestion)
                            .font(.system(size: 11, weight: .semibold))
                            .foregroundColor(.white.opacity(0.9))
                            .padding(.horizontal, 12)
                            .padding(.vertical, 8)
                            .liquidGlass(cornerRadius: 16, fillOpacity: 0.22, interactive: false)
                    }
                    .buttonStyle(PlainButtonStyle())
                }
            }
            .padding(.vertical, 2)
        }
        .frame(height: 38)
    }

    // MARK: Prompt bar

    private var promptBar: some View {
        HStack(spacing: 10) {
            EqualizerBars(isActive: true, color: Color(red: 0.65, green: 0.78, blue: 1.0))

            TextField("Ask NewOS anything…", text: $input)
                .font(.system(size: 14, weight: .regular))
                .foregroundColor(.white)
                .accentColor(.white)
                .submitLabel(.go)
                .onSubmit { send(text: input) }

            Button(action: { send(text: input) }) {
                Image(systemName: "arrow.up")
                    .font(.system(size: 13, weight: .bold))
                    .foregroundColor(.white)
                    .frame(width: 32, height: 32)
                    .background(
                        Circle().fill(
                            LinearGradient(colors: [Color(red: 0.42, green: 0.62, blue: 1.0),
                                                    Color(red: 0.72, green: 0.42, blue: 1.0)],
                                           startPoint: .topLeading,
                                           endPoint: .bottomTrailing)
                        )
                    )
            }
            .buttonStyle(IconButtonStyle())
        }
        .padding(.horizontal, 14)
        .padding(.vertical, 10)
        .liquidGlass(cornerRadius: 26, fillOpacity: 0.30, interactive: false)
    }

    // MARK: Sending

    private func send(text: String) {
        let trimmed = text.trimmingCharacters(in: .whitespacesAndNewlines)
        guard !trimmed.isEmpty, !isThinking else { return }

        input = ""
        showSuggestions = false
        messages.append(AssistantMessage(isUser: true, text: trimmed))
        os.assistantStatus = "Thinking"
        isThinking = true
        Haptics.impact(.light, enabled: os.hapticsEnabled)

        let reply = AssistantEngine.respond(to: trimmed)

        DispatchQueue.main.asyncAfter(deadline: .now() + 0.45) {
            isThinking = false

            var text = reply.text
            if let action = reply.action {
                let outcome = os.apply(action)
                text = outcome
            }

            messages.append(AssistantMessage(isUser: false, text: text))
            os.assistantStatus = "Ask me anything, on device."
            Haptics.impact(.light, enabled: os.hapticsEnabled)
        }
    }
}

// MARK: - Bubble

struct AssistantBubble: View {
    let message: AssistantMessage
    @Environment(\.glassDarkMode) private var darkMode

    var body: some View {
        HStack {
            if message.isUser { Spacer(minLength: 40) }

            Text(message.text)
                .font(.system(size: 12.5, weight: .regular))
                .foregroundColor(message.isUser ? .white : NewOSTheme.primary(darkMode))
                .fixedSize(horizontal: false, vertical: true)
                .padding(.horizontal, 13)
                .padding(.vertical, 9)
                .liquidGlass(cornerRadius: 18,
                             tint: message.isUser ? Color(red: 0.38, green: 0.58, blue: 1.0) : .clear,
                             tintOpacity: message.isUser ? 0.55 : 0,
                             fillOpacity: message.isUser ? 0 : 0.18,
                             interactive: false)

            if !message.isUser { Spacer(minLength: 40) }
        }
    }
}

// MARK: - Iridescent edge

/// An animated rainbow border around the whole screen.
/// An `AngularGradient` is rotated behind a rounded-rect stroke mask,
/// with a second blurred copy for the glow.
struct RainbowEdgeGlow: View {
    @State private var angle: Double = 0

    var body: some View {
        GeometryReader { geo in
            let diagonal = sqrt(pow(geo.size.width, 2) + pow(geo.size.height, 2))

            ZStack {
                Rectangle()
                    .fill(NewOSTheme.siriGradient)
                    .frame(width: diagonal, height: diagonal)
                    .rotationEffect(.degrees(angle))
                    .blur(radius: 26)
                    .frame(width: geo.size.width, height: geo.size.height)
                    .mask(
                        RoundedRectangle(cornerRadius: 46, style: .continuous)
                            .strokeBorder(lineWidth: 14)
                            .padding(6)
                    )
                    .opacity(0.85)

                Rectangle()
                    .fill(NewOSTheme.siriGradient)
                    .frame(width: diagonal, height: diagonal)
                    .rotationEffect(.degrees(angle + 90))
                    .blur(radius: 1.5)
                    .frame(width: geo.size.width, height: geo.size.height)
                    .mask(
                        RoundedRectangle(cornerRadius: 46, style: .continuous)
                            .strokeBorder(lineWidth: 3.5)
                            .padding(7)
                    )
            }
            .onAppear {
                withAnimation(.linear(duration: 6).repeatForever(autoreverses: false)) {
                    angle = 360
                }
            }
        }
        .ignoresSafeArea()
        .allowsHitTesting(false)
    }
}
