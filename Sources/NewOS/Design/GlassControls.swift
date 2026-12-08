import SwiftUI

// MARK: - Circular glass toggle

/// A round glass button, used by Control Center and the lock screen.
struct GlassCircleButton: View {
    @Environment(\.glassDarkMode) private var darkMode

    let symbolName: String
    var size: CGFloat = 56
    var isOn: Bool = false
    var activeColor: Color = Color(red: 0.32, green: 0.62, blue: 1.00)
    var caption: String? = nil
    var action: () -> Void

    var body: some View {
        Button(action: action) {
            VStack(spacing: 6) {
                Image(systemName: symbolName)
                    .font(.system(size: size * 0.38, weight: .semibold))
                    .foregroundColor(isOn ? .white : NewOSTheme.primary(darkMode))
                    .frame(width: size, height: size)
                    .liquidGlass(cornerRadius: size / 2,
                                 tint: isOn ? activeColor : .clear,
                                 tintOpacity: isOn ? 0.72 : 0,
                                 interactive: false,
                                 borderWidth: 1.2)

                if let caption = caption {
                    Text(caption)
                        .font(.system(size: 10, weight: .medium))
                        .foregroundColor(NewOSTheme.secondary(darkMode))
                        .lineLimit(1)
                }
            }
        }
        .buttonStyle(IconButtonStyle())
    }
}

// MARK: - Pill toggle with a label

/// A wide glass pill with an icon, a title and a subtitle.
struct GlassPillToggle: View {
    @Environment(\.glassDarkMode) private var darkMode

    let symbolName: String
    let title: String
    var subtitle: String = ""
    var isOn: Bool = false
    var activeColor: Color = Color(red: 0.32, green: 0.62, blue: 1.00)
    var action: () -> Void

    var body: some View {
        Button(action: action) {
            HStack(spacing: 12) {
                Image(systemName: symbolName)
                    .font(.system(size: 16, weight: .semibold))
                    .foregroundColor(isOn ? .white : NewOSTheme.primary(darkMode))
                    .frame(width: 34, height: 34)
                    .background(
                        Circle()
                            .fill(isOn ? activeColor.opacity(0.95) : Color.white.opacity(darkMode ? 0.12 : 0.35))
                    )

                VStack(alignment: .leading, spacing: 2) {
                    Text(title)
                        .font(.system(size: 13, weight: .semibold))
                        .foregroundColor(NewOSTheme.primary(darkMode))
                    if !subtitle.isEmpty {
                        Text(subtitle)
                            .font(.system(size: 10, weight: .regular))
                            .foregroundColor(NewOSTheme.secondary(darkMode))
                    }
                }

                Spacer(minLength: 0)
            }
            .padding(.horizontal, 12)
            .padding(.vertical, 10)
            .frame(maxWidth: .infinity, alignment: .leading)
            .liquidGlass(cornerRadius: 22,
                         tint: isOn ? activeColor : .clear,
                         tintOpacity: isOn ? 0.22 : 0,
                         interactive: false,
                         borderWidth: 1.1)
        }
        .buttonStyle(IconButtonStyle())
    }
}

// MARK: - Vertical glass slider

/// A tall glass slider. Drag anywhere on it to set the value.
struct VerticalGlassSlider: View {
    @Environment(\.glassDarkMode) private var darkMode

    let symbolName: String
    @Binding var value: Double
    var height: CGFloat = 186
    var width: CGFloat = 74
    var tint: Color = Color(red: 0.95, green: 0.96, blue: 1.00)

    @State private var isDragging = false

    var body: some View {
        ZStack(alignment: .bottom) {
            // Empty track.
            Capsule()
                .fill(Color.white.opacity(darkMode ? 0.10 : 0.25))
                .padding(5)

            // Filled track.
            Capsule()
                .fill(
                    LinearGradient(colors: [tint.opacity(0.98), tint.opacity(0.72)],
                                   startPoint: .bottom,
                                   endPoint: .top)
                )
                .frame(height: fillHeight)
                .padding(5)
                .animation(isDragging ? nil : NewOSTheme.springy, value: value)

            VStack {
                Spacer()
                Image(systemName: symbolName)
                    .font(.system(size: 18, weight: .semibold))
                    .foregroundColor(darkMode ? .white : .black.opacity(0.8))
                    .padding(.bottom, 16)
            }
        }
        .frame(width: width, height: height)
        .liquidGlass(cornerRadius: width / 2,
                     intensity: 1.15,
                     interactive: false,
                     borderWidth: 1.2)
        .contentShape(Capsule())
        .gesture(
            DragGesture(minimumDistance: 0)
                .onChanged { gesture in
                    isDragging = true
                    update(to: gesture.location.y)
                }
                .onEnded { _ in
                    isDragging = false
                }
        )
    }

    private var fillHeight: CGFloat {
        let usable = height - 10
        return max(18, CGFloat(max(0, min(1, value))) * usable)
    }

    private func update(to y: CGFloat) {
        let usable = max(1, height - 10)
        let raw = 1 - ((y - 5) / usable)
        value = Double(max(0, min(1, raw)))
    }
}

// MARK: - Horizontal glass slider

/// A horizontal glass slider, used by Settings.
struct GlassSlider: View {
    @Environment(\.glassDarkMode) private var darkMode

    let title: String
    let symbolName: String
    @Binding var value: Double
    var range: ClosedRange<Double> = 0...1
    var readout: String

    var body: some View {
        VStack(alignment: .leading, spacing: 10) {
            HStack {
                Image(systemName: symbolName)
                    .font(.system(size: 13, weight: .semibold))
                Text(title)
                    .font(.system(size: 13, weight: .semibold))
                Spacer()
                Text(readout)
                    .font(.system(size: 12, weight: .medium).monospacedDigit())
                    .foregroundColor(NewOSTheme.secondary(darkMode))
            }
            .foregroundColor(NewOSTheme.primary(darkMode))

            GeometryReader { geo in
                let span = range.upperBound - range.lowerBound
                let fraction = span == 0 ? 0 : (value - range.lowerBound) / span
                ZStack(alignment: .leading) {
                    Capsule()
                        .fill(Color.white.opacity(darkMode ? 0.14 : 0.30))
                        .frame(height: 10)
                    Capsule()
                        .fill(NewOSTheme.accentGradient)
                        .frame(width: max(12, CGFloat(fraction) * geo.size.width), height: 10)
                    Circle()
                        .fill(Color.white)
                        .frame(width: 22, height: 22)
                        .shadow(color: Color.black.opacity(0.35), radius: 4, y: 2)
                        .offset(x: max(0, min(geo.size.width - 22, CGFloat(fraction) * geo.size.width - 11)))
                }
                .frame(height: 24)
                .contentShape(Rectangle())
                .gesture(
                    DragGesture(minimumDistance: 0)
                        .onChanged { gesture in
                            let raw = Double(max(0, min(1, gesture.location.x / max(1, geo.size.width))))
                            value = range.lowerBound + raw * span
                        }
                )
            }
            .frame(height: 24)
        }
    }
}

// MARK: - Text button in a glass pill

struct GlassTextButton: View {
    @Environment(\.glassDarkMode) private var darkMode

    let title: String
    var symbolName: String? = nil
    var tint: Color = .clear
    var action: () -> Void

    var body: some View {
        Button(action: action) {
            HStack(spacing: 6) {
                if let symbolName = symbolName {
                    Image(systemName: symbolName)
                        .font(.system(size: 11, weight: .bold))
                }
                Text(title)
                    .font(.system(size: 12, weight: .semibold))
            }
            .foregroundColor(NewOSTheme.primary(darkMode))
            .padding(.horizontal, 14)
            .padding(.vertical, 9)
            .liquidGlass(cornerRadius: 20,
                         tint: tint,
                         tintOpacity: tint == .clear ? 0 : 0.25,
                         interactive: false,
                         borderWidth: 1.0)
        }
        .buttonStyle(IconButtonStyle())
    }
}
