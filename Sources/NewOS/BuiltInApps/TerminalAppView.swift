import SwiftUI

// MARK: - Lines

struct TerminalLine: Identifiable {
    enum Style {
        case command
        case output
        case success
        case error
    }

    let id = UUID()
    var text: String
    var style: Style
}

// MARK: - Terminal

/// A small interactive shell. It knows a handful of commands and keeps
/// everything on the device.
struct TerminalAppView: View {
    @EnvironmentObject private var os: NewOSState

    @State private var lines: [TerminalLine] = [
        TerminalLine(text: "NewOS Shell \(SystemInfo.shellName)", style: .success),
        TerminalLine(text: "Type \"help\" to see the available commands.", style: .output),
        TerminalLine(text: "", style: .output)
    ]
    @State private var input: String = ""

    private let green = Color(red: 0.44, green: 1.0, blue: 0.62)

    var body: some View {
        AppScaffold(title: "Terminal", subtitle: SystemInfo.shellName) {
            VStack(spacing: 10) {
                console

                quickCommands

                prompt
            }
        }
    }

    // MARK: Console

    private var console: some View {
        ScrollViewReader { proxy in
            ScrollView(.vertical, showsIndicators: false) {
                VStack(alignment: .leading, spacing: 3) {
                    ForEach(lines) { line in
                        Text(line.text.isEmpty ? " " : line.text)
                            .font(.system(size: 11.5, weight: line.style == .command ? .semibold : .regular,
                                          design: .monospaced))
                            .foregroundColor(color(for: line.style))
                            .frame(maxWidth: .infinity, alignment: .leading)
                            .fixedSize(horizontal: false, vertical: true)
                            .id(line.id)
                    }
                }
                .padding(14)
            }
            .onChange(of: lines.count) { _ in
                if let last = lines.last {
                    withAnimation(.easeOut(duration: 0.15)) {
                        proxy.scrollTo(last.id, anchor: .bottom)
                    }
                }
            }
        }
        .background(
            RoundedRectangle(cornerRadius: 22, style: .continuous)
                .fill(Color.black.opacity(0.55))
        )
        .liquidGlass(cornerRadius: 22, fillOpacity: 0.35, interactive: false)
        .padding(.horizontal, 18)
        .frame(maxHeight: .infinity)
    }

    private func color(for style: TerminalLine.Style) -> Color {
        switch style {
        case .command: return Color(red: 0.55, green: 0.82, blue: 1.0)
        case .output: return green.opacity(0.92)
        case .success: return Color(red: 0.95, green: 0.85, blue: 0.45)
        case .error: return Color(red: 1.0, green: 0.52, blue: 0.48)
        }
    }

    // MARK: Quick commands

    private var quickCommands: some View {
        ScrollView(.horizontal, showsIndicators: false) {
            HStack(spacing: 8) {
                ForEach(["help", "neofetch", "ls", "uname", "clear"], id: \.self) { command in
                    Button(action: { run(command) }) {
                        Text(command)
                            .font(.system(size: 11, weight: .semibold, design: .monospaced))
                            .foregroundColor(green)
                            .padding(.horizontal, 12)
                            .padding(.vertical, 7)
                            .liquidGlass(cornerRadius: 14, fillOpacity: 0.12, interactive: false)
                    }
                    .buttonStyle(IconButtonStyle())
                }
            }
            .padding(.horizontal, 18)
            .padding(.vertical, 2)
        }
    }

    // MARK: Prompt

    private var prompt: some View {
        HStack(spacing: 8) {
            Text("newos:~$")
                .font(.system(size: 11.5, weight: .bold, design: .monospaced))
                .foregroundColor(green)

            TextField("enter a command", text: $input)
                .font(.system(size: 11.5, weight: .regular, design: .monospaced))
                .foregroundColor(green)
                .accentColor(green)
                .autocapitalization(.none)
                .disableAutocorrection(true)
                .submitLabel(.send)
                .onSubmit { run(input) }

            Button(action: { run(input) }) {
                Image(systemName: "return")
                    .font(.system(size: 12, weight: .bold))
                    .foregroundColor(green)
                    .frame(width: 28, height: 28)
            }
            .buttonStyle(IconButtonStyle())
        }
        .padding(.horizontal, 14)
        .padding(.vertical, 10)
        .liquidGlass(cornerRadius: 18, fillOpacity: 0.30, interactive: false)
        .padding(.horizontal, 18)
    }

    // MARK: Command handling

    private func run(_ raw: String) {
        let trimmed = raw.trimmingCharacters(in: .whitespacesAndNewlines)
        guard !trimmed.isEmpty else { return }

        input = ""
        Haptics.selection(enabled: os.hapticsEnabled)

        append("newos:~$ \(trimmed)", style: .command)

        let parts = trimmed.split(separator: " ").map { String($0) }
        let command = parts[0].lowercased()

        switch command {
        case "help":
            append("Commands:", style: .success)
            append("  help              show this list", style: .output)
            append("  neofetch          simulated system information", style: .output)
            append("  clear             clear the screen", style: .output)
            append("  echo <text>       print text back", style: .output)
            append("  date              current date and time", style: .output)
            append("  whoami            current user", style: .output)
            append("  ls                list the NewOS file system", style: .output)
            append("  uname -a          kernel information", style: .output)
            append("  open <app>        open settings, notes, calculator, terminal, browser or camera", style: .output)
            append("  wallpaper [1-3]   change the wallpaper", style: .output)
            append("  battery           battery level", style: .output)
            append("  lock              lock NewOS", style: .output)

        case "neofetch":
            for line in SystemInfo.neofetchLines {
                append(line, style: .output)
            }
            append("", style: .output)

        case "clear":
            lines.removeAll()
            append("NewOS Shell \(SystemInfo.shellName)", style: .success)

        case "echo":
            let text = parts.dropFirst().joined(separator: " ")
            append(text.isEmpty ? "" : text, style: .output)

        case "date":
            let formatter = DateFormatter()
            formatter.dateFormat = "EEEE, MMMM d, yyyy 'at' HH:mm:ss"
            append(formatter.string(from: Date()), style: .output)

        case "whoami":
            append("mobile", style: .output)

        case "ls":
            append("Applications  Library  System  Users  var  tmp", style: .output)

        case "uname":
            append("Darwin-LG 27.0 NewOS arm64 (simulated) \(SystemInfo.build)", style: .output)

        case "open":
            guard parts.count > 1 else {
                append("usage: open <settings|browser|notes|calculator|terminal|camera>", style: .error)
                return
            }
            let name = parts[1].lowercased()
            let app: NewOSAppID?
            switch name {
            case "settings", "setting": app = .settings
            case "browser", "safari", "web": app = .safari
            case "notes", "note": app = .notes
            case "calculator", "calc": app = .calculator
            case "terminal", "shell": app = .terminal
            case "camera", "photos": app = .camera
            default: app = nil
            }
            if let app = app {
                append("Opening \(app.title)…", style: .success)
                os.open(app)
            } else {
                append("open: \(name): app not found", style: .error)
            }

        case "wallpaper":
            if parts.count > 1, let number = Int(parts[1]), number >= 1, number <= WallpaperStyle.all.count {
                os.setWallpaper(number - 1)
                append("Wallpaper set to \(os.wallpaperStyle.name).", style: .success)
            } else {
                os.nextWallpaper()
                append("Wallpaper changed to \(os.wallpaperStyle.name).", style: .success)
            }

        case "battery":
            if os.hasBatteryReading {
                append("Battery: \(Int(os.batteryLevel * 100))%", style: .output)
            } else {
                append("Battery: not reported by this device", style: .output)
            }

        case "lock":
            append("Locking NewOS…", style: .success)
            os.lock()

        default:
            append("newsh: \(command): command not found. Type \"help\".", style: .error)
        }
    }

    private func append(_ text: String, style: TerminalLine.Style) {
        lines.append(TerminalLine(text: text, style: style))
    }
}
