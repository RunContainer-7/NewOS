import SwiftUI

/// The Compass app: a live dial that follows the phone's real heading.
struct CompassAppView: View {
    @EnvironmentObject private var os: NewOSState
    @StateObject private var store = CompassStore()

    var body: some View {
        ZStack {
            LinearGradient(colors: [Color(white: 0.10), Color.black],
                           startPoint: .top, endPoint: .bottom)
                .ignoresSafeArea()

            VStack(spacing: 0) {
                header

                Spacer()

                if let error = store.error {
                    VStack(spacing: 12) {
                        Image(systemName: "location.slash.fill")
                            .font(.system(size: 34))
                            .foregroundColor(.white.opacity(0.6))
                        Text(error)
                            .font(.system(size: 15))
                            .foregroundColor(.white.opacity(0.7))
                    }
                } else {
                    VStack(spacing: 18) {
                        dial
                        VStack(spacing: 2) {
                            Text(String(format: "%.0f°", store.heading))
                                .font(.system(size: 46, weight: .thin, design: .rounded))
                                .monospacedDigit()
                                .foregroundColor(.white)
                            Text(direction)
                                .font(.system(size: 15, weight: .semibold))
                                .foregroundColor(.white.opacity(0.6))
                        }
                    }
                }

                Spacer()

                Text("Hold the phone flat and move it in a figure eight to calibrate.")
                    .font(.system(size: 12))
                    .foregroundColor(.white.opacity(0.4))
                    .multilineTextAlignment(.center)
                    .padding(.horizontal, 40)
                    .padding(.bottom, 40)
            }
        }
        .environment(\.colorScheme, .dark)
        .onAppear { store.start() }
        .onDisappear { store.stop() }
    }

    private var header: some View {
        HStack {
            Text("Compass")
                .font(.system(size: 34, weight: .bold))
                .foregroundColor(.white)

            Spacer()

            Button {
                os.goHome()
            } label: {
                Image(systemName: "chevron.down")
                    .font(.system(size: 12, weight: .semibold))
                    .foregroundColor(.white.opacity(0.85))
                    .frame(width: 30, height: 30)
                    .background(Circle().fill(Color.white.opacity(0.14)))
            }
            .buttonStyle(IconButtonStyle())
        }
        .padding(.horizontal, 20)
        .padding(.top, 62)
    }

    private var dial: some View {
        ZStack {
            Circle()
                .strokeBorder(Color.white.opacity(0.12), lineWidth: 2)
                .frame(width: 280, height: 280)

            ForEach(0..<72, id: \.self) { index in
                Capsule()
                    .fill(Color.white.opacity(index % 6 == 0 ? 0.75 : 0.25))
                    .frame(width: index % 6 == 0 ? 2 : 1,
                           height: index % 6 == 0 ? 12 : 6)
                    .offset(y: -132)
                    .rotationEffect(.degrees(Double(index) * 5))
            }

            Text("N")
                .font(.system(size: 22, weight: .semibold))
                .foregroundColor(Color(red: 0.94, green: 0.22, blue: 0.20))
                .offset(y: -100)
            Text("E")
                .font(.system(size: 17, weight: .semibold))
                .foregroundColor(.white.opacity(0.7))
                .offset(x: 100)
            Text("S")
                .font(.system(size: 17, weight: .semibold))
                .foregroundColor(.white.opacity(0.7))
                .offset(y: 100)
            Text("W")
                .font(.system(size: 17, weight: .semibold))
                .foregroundColor(.white.opacity(0.7))
                .offset(x: -100)

            ZStack {
                Capsule()
                    .fill(Color(red: 0.94, green: 0.22, blue: 0.20))
                    .frame(width: 8, height: 110)
                    .offset(y: -55)
                Capsule()
                    .fill(Color.white.opacity(0.9))
                    .frame(width: 8, height: 110)
                    .offset(y: 55)
            }
            .rotationEffect(.degrees(-store.heading))

            Circle()
                .fill(Color(white: 0.15))
                .frame(width: 18, height: 18)
            Circle()
                .strokeBorder(Color.white.opacity(0.3), lineWidth: 1)
                .frame(width: 18, height: 18)
        }
        .frame(width: 300, height: 300)
    }

    private var direction: String {
        let labels = ["N", "NE", "E", "SE", "S", "SW", "W", "NW"]
        let index = Int((store.heading / 45).rounded()) % 8
        return labels[(index + 8) % 8]
    }
}
