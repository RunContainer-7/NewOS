import SwiftUI

// MARK: - Motion bits

/// Three little bars that breathe while something is playing.
struct EqualizerBars: View {
    var isActive: Bool = true
    var color: Color = .white
    var barCount: Int = 3

    @State private var animate = false

    var body: some View {
        HStack(alignment: .center, spacing: 2.5) {
            ForEach(0..<barCount, id: \.self) { index in
                Capsule()
                    .fill(color)
                    .frame(width: 3, height: barHeight(index))
                    .scaleEffect(y: animate ? 0.42 : 1.0, anchor: .center)
                    .animation(
                        Animation.easeInOut(duration: 0.42 + Double(index % 3) * 0.13)
                            .repeatForever(autoreverses: true)
                            .delay(Double(index % 3) * 0.07),
                        value: animate
                    )
            }
        }
        .frame(height: 16)
        .onAppear {
            animate = isActive
        }
        .onChange(of: isActive) { active in
            animate = active
        }
    }

    private func barHeight(_ index: Int) -> CGFloat {
        switch index % 4 {
        case 0: return 12
        case 1: return 16
        case 2: return 9
        default: return 14
        }
    }
}

/// The glowing assistant orb. It spins slowly and pulses.
struct AIOrbView: View {
    var size: CGFloat = 44
    var isActive: Bool = false

    @State private var spin = false
    @State private var pulse = false

    var body: some View {
        ZStack {
            Circle()
                .fill(NewOSTheme.siriGradient)
                .blur(radius: isActive ? 12 : 7)
                .scaleEffect(pulse ? 1.10 : 0.94)
                .opacity(0.9)

            Circle()
                .fill(NewOSTheme.siriGradient)
                .opacity(0.92)
                .rotationEffect(.degrees(spin ? 360 : 0))

            Circle()
                .fill(
                    RadialGradient(
                        colors: [Color.white.opacity(0.75), Color.white.opacity(0.0)],
                        center: UnitPoint(x: 0.32, y: 0.28),
                        startRadius: 0,
                        endRadius: size * 0.5
                    )
                )

            Image(systemName: "sparkles")
                .font(.system(size: size * 0.40, weight: .semibold))
                .foregroundColor(.white)
                .shadow(color: Color.black.opacity(0.25), radius: 2, y: 1)
        }
        .frame(width: size, height: size)
        .overlay(
            Circle()
                .strokeBorder(Color.white.opacity(0.5), lineWidth: 1)
        )
        .shadow(color: Color(red: 0.55, green: 0.65, blue: 1.0).opacity(0.55), radius: 14, y: 4)
        .onAppear {
            withAnimation(.linear(duration: 7).repeatForever(autoreverses: false)) {
                spin = true
            }
            withAnimation(.easeInOut(duration: 2.1).repeatForever(autoreverses: true)) {
                pulse = true
            }
        }
    }
}

/// A soft, slow shimmer line used under titles.
struct ShimmerLine: View {
    var color: Color = .white
    @State private var shift: CGFloat = -1

    var body: some View {
        GeometryReader { geo in
            LinearGradient(
                colors: [color.opacity(0.0), color.opacity(0.55), color.opacity(0.0)],
                startPoint: .leading,
                endPoint: .trailing
            )
            .frame(width: geo.size.width * 0.6, height: 2)
            .offset(x: shift * geo.size.width)
            .onAppear {
                withAnimation(.linear(duration: 2.6).repeatForever(autoreverses: false)) {
                    shift = 1.6
                }
            }
        }
        .frame(height: 2)
        .clipped()
    }
}
