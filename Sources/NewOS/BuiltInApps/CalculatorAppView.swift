import SwiftUI

// MARK: - Keys

private enum CalcKeyKind {
    case digit
    case operation
    case function
    case equals
}

private struct CalcKey: Identifiable {
    let id = UUID()
    let label: String
    let kind: CalcKeyKind
    var symbolName: String? = nil
}

// MARK: - Calculator

struct CalculatorAppView: View {
    @EnvironmentObject private var os: NewOSState
    @Environment(\.glassDarkMode) private var darkMode

    @State private var display: String = "0"
    @State private var accumulator: Double? = nil
    @State private var pendingOperation: String? = nil
    @State private var startsNewEntry: Bool = true
    @State private var historyLine: String = "Ready"

    private let columns = Array(repeating: GridItem(.flexible(), spacing: 10), count: 4)

    private let keys: [CalcKey] = [
        CalcKey(label: "AC", kind: .function),
        CalcKey(label: "", kind: .function, symbolName: "plus.forwardslash.minus"),
        CalcKey(label: "", kind: .function, symbolName: "percent"),
        CalcKey(label: "÷", kind: .operation),

        CalcKey(label: "7", kind: .digit),
        CalcKey(label: "8", kind: .digit),
        CalcKey(label: "9", kind: .digit),
        CalcKey(label: "×", kind: .operation),

        CalcKey(label: "4", kind: .digit),
        CalcKey(label: "5", kind: .digit),
        CalcKey(label: "6", kind: .digit),
        CalcKey(label: "−", kind: .operation),

        CalcKey(label: "1", kind: .digit),
        CalcKey(label: "2", kind: .digit),
        CalcKey(label: "3", kind: .digit),
        CalcKey(label: "+", kind: .operation),

        CalcKey(label: "0", kind: .digit),
        CalcKey(label: ".", kind: .digit),
        CalcKey(label: "±", kind: .function),
        CalcKey(label: "=", kind: .equals)
    ]

    var body: some View {
        AppScaffold(title: "Calculator", subtitle: "Backported arithmetic") {
            VStack(spacing: 14) {
                displayCard

                LazyVGrid(columns: columns, spacing: 10) {
                    ForEach(keys) { key in
                        button(for: key)
                    }
                }
                .padding(.horizontal, 20)

                Spacer(minLength: 0)
            }
        }
    }

    // MARK: Display

    private var displayCard: some View {
        VStack(alignment: .trailing, spacing: 6) {
            Text(historyLine)
                .font(.system(size: 11, weight: .medium))
                .foregroundColor(NewOSTheme.secondary(darkMode))
                .lineLimit(1)

            Text(display)
                .font(.system(size: 54, weight: .light, design: .rounded).monospacedDigit())
                .foregroundColor(NewOSTheme.primary(darkMode))
                .minimumScaleFactor(0.35)
                .lineLimit(1)
                .frame(maxWidth: .infinity, alignment: .trailing)
        }
        .padding(18)
        .frame(maxWidth: .infinity)
        .liquidGlass(cornerRadius: 28, fillOpacity: 0.16, interactive: false)
        .padding(.horizontal, 20)
    }

    // MARK: Keys

    private func button(for key: CalcKey) -> some View {
        Button(action: { press(key) }) {
            ZStack {
                if let symbol = key.symbolName {
                    Image(systemName: symbol)
                        .font(.system(size: 19, weight: .semibold))
                } else {
                    Text(key.label)
                        .font(.system(size: 22, weight: key.kind == .digit ? .regular : .semibold, design: .rounded))
                }
            }
            .foregroundColor(foreground(for: key))
            .frame(maxWidth: .infinity)
            .frame(height: 62)
            .liquidGlass(cornerRadius: 20,
                         tint: tint(for: key),
                         tintOpacity: tintOpacity(for: key),
                         interactive: false)
        }
        .buttonStyle(IconButtonStyle())
    }

    private func foreground(for key: CalcKey) -> Color {
        switch key.kind {
        case .digit: return NewOSTheme.primary(darkMode)
        case .operation: return Color(red: 1.0, green: 0.72, blue: 0.32)
        case .function: return Color(red: 0.68, green: 0.80, blue: 1.0)
        case .equals: return .white
        }
    }

    private func tint(for key: CalcKey) -> Color {
        switch key.kind {
        case .operation: return Color(red: 1.0, green: 0.62, blue: 0.24)
        case .equals: return Color(red: 0.36, green: 0.60, blue: 1.0)
        case .function: return Color(red: 0.50, green: 0.58, blue: 1.0)
        case .digit: return .clear
        }
    }

    private func tintOpacity(for key: CalcKey) -> Double {
        switch key.kind {
        case .digit: return 0
        case .equals: return 0.75
        default: return 0.28
        }
    }

    // MARK: Logic

    private func press(_ key: CalcKey) {
        Haptics.selection(enabled: os.hapticsEnabled)

        if let symbol = key.symbolName {
            if symbol == "plus.forwardslash.minus" {
                toggleSign()
            } else if symbol == "percent" {
                percent()
            }
            return
        }

        switch key.kind {
        case .digit:
            append(key.label)
        case .operation:
            chooseOperation(key.label)
        case .equals:
            equals()
        case .function:
            clearAll()
        }
    }

    private func append(_ character: String) {
        if startsNewEntry {
            display = character == "." ? "0." : character
            startsNewEntry = false
        } else if character == "." {
            if !display.contains(".") {
                display += "."
            }
        } else if display == "0" {
            display = character
        } else if display.count < 12 {
            display += character
        }
    }

    private func chooseOperation(_ symbol: String) {
        let current = Double(display) ?? 0
        if let pending = pendingOperation, let stored = accumulator, !startsNewEntry {
            let result = calculate(stored, current, pending)
            accumulator = result
            display = format(result)
            historyLine = "\(format(result)) \(symbol)"
        } else {
            accumulator = current
            historyLine = "\(format(current)) \(symbol)"
        }
        pendingOperation = symbol
        startsNewEntry = true
    }

    private func equals() {
        guard let pending = pendingOperation, let stored = accumulator else { return }
        let current = Double(display) ?? 0
        let result = calculate(stored, current, pending)
        historyLine = "\(format(stored)) \(pending) \(format(current)) ="
        display = format(result)
        accumulator = result
        pendingOperation = nil
        startsNewEntry = true
    }

    private func calculate(_ left: Double, _ right: Double, _ symbol: String) -> Double {
        switch symbol {
        case "+": return left + right
        case "−": return left - right
        case "×": return left * right
        case "÷": return right == 0 ? 0 : left / right
        default: return right
        }
    }

    private func toggleSign() {
        if display.hasPrefix("-") {
            display.removeFirst()
        } else if display != "0" {
            display = "-" + display
        }
    }

    private func percent() {
        let value = (Double(display) ?? 0) / 100
        display = format(value)
        startsNewEntry = false
    }

    private func clearAll() {
        display = "0"
        accumulator = nil
        pendingOperation = nil
        startsNewEntry = true
        historyLine = "Ready"
    }

    private func format(_ value: Double) -> String {
        if value.isNaN || value.isInfinite { return "0" }
        if value.rounded() == value && abs(value) < 1_000_000_000 {
            return String(Int(value))
        }
        return String(format: "%.6g", value)
    }
}
