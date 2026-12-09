import SwiftUI

/// The Health app: real steps, walking distance and heart rate from HealthKit.
struct HealthAppView: View {
    @EnvironmentObject private var os: NewOSState
    @StateObject private var store = HealthStore()

    var body: some View {
        ZStack {
            Color(red: 0.05, green: 0.05, blue: 0.07).ignoresSafeArea()

            ScrollView(showsIndicators: false) {
                VStack(alignment: .leading, spacing: 16) {
                    header

                    if !store.isAvailable {
                        notice("Health data is not available on this device.")
                    } else if let error = store.error {
                        notice(error)
                    } else {
                        stepsCard

                        HStack(spacing: 12) {
                            metric("Distance",
                                   String(format: "%.2f km", store.distance / 1000),
                                   "figure.walk",
                                   Color(red: 0.30, green: 0.85, blue: 0.52))
                            metric("Heart Rate",
                                   store.heartRate.map { "\(Int($0)) bpm" } ?? "—",
                                   "heart.fill",
                                   Color(red: 0.98, green: 0.24, blue: 0.42))
                        }

                        weeklyCard

                        Text("Data from HealthKit. NewOS only reads it.")
                            .font(.system(size: 11))
                            .foregroundColor(.white.opacity(0.35))
                            .padding(.horizontal, 4)
                    }
                }
                .padding(.horizontal, 16)
                .padding(.bottom, 40)
            }
        }
        .environment(\.colorScheme, .dark)
        .onAppear { store.request() }
    }

    private var header: some View {
        HStack {
            Text("Health")
                .font(.system(size: 34, weight: .bold))
                .foregroundColor(.white)

            Spacer()

            Button {
                store.load()
            } label: {
                Image(systemName: "arrow.clockwise")
                    .font(.system(size: 14, weight: .semibold))
                    .foregroundColor(.white)
                    .frame(width: 32, height: 32)
                    .background(Circle().fill(Color.white.opacity(0.14)))
            }
            .buttonStyle(IconButtonStyle())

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
        .padding(.top, 62)
    }

    private var stepsCard: some View {
        VStack(alignment: .leading, spacing: 6) {
            HStack(spacing: 6) {
                Image(systemName: "figure.walk")
                    .font(.system(size: 12, weight: .semibold))
                Text("STEPS TODAY")
                    .font(.system(size: 10, weight: .semibold))
                    .kerning(0.6)
            }
            .foregroundColor(Color(red: 0.30, green: 0.85, blue: 0.52))

            Text("\(store.steps)")
                .font(.system(size: 52, weight: .thin, design: .rounded))
                .monospacedDigit()
                .foregroundColor(.white)

            Text("About \(String(format: "%.1f", Double(store.steps) * 0.0008)) km walked")
                .font(.system(size: 12))
                .foregroundColor(.white.opacity(0.45))
        }
        .frame(maxWidth: .infinity, alignment: .leading)
        .padding(16)
        .background(
            RoundedRectangle(cornerRadius: 18, style: .continuous)
                .fill(Color.white.opacity(0.07))
        )
    }

    private func metric(_ title: String, _ value: String, _ symbol: String, _ tint: Color) -> some View {
        VStack(alignment: .leading, spacing: 6) {
            HStack(spacing: 5) {
                Image(systemName: symbol)
                    .font(.system(size: 11, weight: .semibold))
                Text(title.uppercased())
                    .font(.system(size: 10, weight: .semibold))
                    .kerning(0.5)
            }
            .foregroundColor(tint)

            Text(value)
                .font(.system(size: 20, weight: .semibold))
                .foregroundColor(.white)
                .lineLimit(1)
                .minimumScaleFactor(0.7)
        }
        .frame(maxWidth: .infinity, alignment: .leading)
        .padding(14)
        .background(
            RoundedRectangle(cornerRadius: 16, style: .continuous)
                .fill(Color.white.opacity(0.07))
        )
    }

    private var weeklyCard: some View {
        VStack(alignment: .leading, spacing: 12) {
            Text("Steps This Week")
                .font(.system(size: 13, weight: .semibold))
                .foregroundColor(.white.opacity(0.55))

            HStack(alignment: .bottom, spacing: 8) {
                ForEach(store.weekly) { day in
                    VStack(spacing: 6) {
                        Text(day.steps >= 1000
                             ? String(format: "%.1fk", Double(day.steps) / 1000)
                             : "\(day.steps)")
                            .font(.system(size: 9, weight: .medium))
                            .foregroundColor(.white.opacity(0.5))

                        RoundedRectangle(cornerRadius: 4, style: .continuous)
                            .fill(Color(red: 0.30, green: 0.85, blue: 0.52).opacity(0.85))
                            .frame(height: max(6, CGFloat(day.steps) / CGFloat(maxSteps) * 90))

                        Text(day.date.formatted(.dateTime.weekday(.narrow)))
                            .font(.system(size: 9, weight: .medium))
                            .foregroundColor(.white.opacity(0.45))
                    }
                    .frame(maxWidth: .infinity)
                }
            }
            .frame(height: 130, alignment: .bottom)
        }
        .padding(14)
        .background(
            RoundedRectangle(cornerRadius: 18, style: .continuous)
                .fill(Color.white.opacity(0.07))
        )
    }

    private var maxSteps: Int {
        max(store.weekly.map(\.steps).max() ?? 1, 1)
    }

    private func notice(_ message: String) -> some View {
        VStack(spacing: 12) {
            Image(systemName: "heart.slash.fill")
                .font(.system(size: 34))
                .foregroundColor(.white.opacity(0.6))

            Text(message)
                .font(.system(size: 15))
                .foregroundColor(.white.opacity(0.7))
                .multilineTextAlignment(.center)

            Button("Try Again") {
                store.request()
            }
            .font(.system(size: 15, weight: .semibold))
            .foregroundColor(.white)
            .padding(.horizontal, 18)
            .padding(.vertical, 9)
            .background(Capsule().fill(Color.white.opacity(0.16)))
        }
        .frame(maxWidth: .infinity)
        .padding(.top, 70)
    }
}
