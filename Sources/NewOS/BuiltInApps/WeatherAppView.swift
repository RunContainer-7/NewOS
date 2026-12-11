import SwiftUI

/// The Weather app: current conditions and a seven-day forecast from Open-Meteo,
/// for the phone's real location.
struct WeatherAppView: View {
    @EnvironmentObject private var os: NewOSState
    @StateObject private var store = WeatherStore()

    var body: some View {
        ZStack {
            background

            ScrollView(showsIndicators: false) {
                VStack(spacing: 18) {
                    header

                    if let snapshot = store.snapshot {
                        current(snapshot)
                        details(snapshot)
                        forecast(snapshot)
                    } else if let error = store.error {
                        errorView(error)
                    } else {
                        locationView
                    }
                }
                .padding(.bottom, 40)
            }
        }
        .environment(\.colorScheme, .dark)
        .onAppear { store.load() }
    }

    /// Shown until the first snapshot arrives. It explains the permission
    /// instead of leaving the screen on an endless spinner.
    private var locationView: some View {
        VStack(spacing: 14) {
            Image(systemName: "location.circle.fill")
                .font(.system(size: 46, weight: .light))
                .foregroundColor(.white.opacity(0.9))

            Text("Local weather")
                .font(.system(size: 22, weight: .semibold))
                .foregroundColor(.white)

            Text("Weather uses your location to show the forecast.\nYour location stays on this phone.")
                .font(.system(size: 14))
                .foregroundColor(.white.opacity(0.72))
                .multilineTextAlignment(.center)
                .lineSpacing(2)

            Button {
                store.load()
            } label: {
                Text("Use My Location")
                    .font(.system(size: 15, weight: .semibold))
                    .foregroundColor(.black.opacity(0.85))
                    .padding(.horizontal, 22)
                    .padding(.vertical, 11)
                    .background(Capsule().fill(Color.white.opacity(0.92)))
            }
            .buttonStyle(IconButtonStyle())

            if store.isLoading {
                ProgressView()
                    .tint(.white)
                    .padding(.top, 2)
            }
        }
        .padding(.horizontal, 28)
        .padding(.top, 84)
    }

    private var background: some View {
        LinearGradient(colors: [Color(red: 0.10, green: 0.30, blue: 0.60),
                                Color(red: 0.03, green: 0.06, blue: 0.16)],
                       startPoint: .top, endPoint: .bottom)
            .ignoresSafeArea()
    }

    private var header: some View {
        HStack(spacing: 10) {
            Text("Weather")
                .font(.system(size: 34, weight: .bold))
                .foregroundColor(.white)

            Spacer()

            Button {
                store.refresh()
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
        .padding(.horizontal, 20)
        .padding(.top, 62)
    }

    private func current(_ snapshot: WeatherSnapshot) -> some View {
        VStack(spacing: 4) {
            Text(snapshot.place)
                .font(.system(size: 18, weight: .semibold))
                .foregroundColor(.white.opacity(0.85))

            Text("\(Int(snapshot.temperature.rounded()))°")
                .font(.system(size: 88, weight: .thin, design: .rounded))
                .foregroundColor(.white)

            Text(WeatherCode.text(snapshot.code))
                .font(.system(size: 18, weight: .medium))
                .foregroundColor(.white.opacity(0.85))

            Text("H:\(Int(snapshot.high.rounded()))°  L:\(Int(snapshot.low.rounded()))°")
                .font(.system(size: 14, weight: .medium))
                .foregroundColor(.white.opacity(0.6))
        }
        .padding(.top, 6)
    }

    private func details(_ snapshot: WeatherSnapshot) -> some View {
        LazyVGrid(columns: [GridItem(.flexible()), GridItem(.flexible())], spacing: 10) {
            detail("Feels Like", "\(Int(snapshot.apparent.rounded()))°", "thermometer")
            detail("Humidity", "\(snapshot.humidity)%", "humidity.fill")
            detail("Wind", String(format: "%.0f km/h", snapshot.wind), "wind")
            detail("Rain", String(format: "%.1f mm", snapshot.precipitation), "drop.fill")
        }
        .padding(.horizontal, 16)
    }

    private func detail(_ title: String, _ value: String, _ symbol: String) -> some View {
        VStack(alignment: .leading, spacing: 6) {
            HStack(spacing: 5) {
                Image(systemName: symbol)
                    .font(.system(size: 11, weight: .semibold))
                Text(title.uppercased())
                    .font(.system(size: 10, weight: .semibold))
                    .kerning(0.5)
            }
            .foregroundColor(.white.opacity(0.55))

            Text(value)
                .font(.system(size: 22, weight: .semibold))
                .foregroundColor(.white)
        }
        .frame(maxWidth: .infinity, alignment: .leading)
        .padding(12)
        .background(
            RoundedRectangle(cornerRadius: 14, style: .continuous)
                .fill(Color.white.opacity(0.10))
        )
    }

    private func forecast(_ snapshot: WeatherSnapshot) -> some View {
        VStack(alignment: .leading, spacing: 0) {
            Text("7-Day Forecast")
                .font(.system(size: 13, weight: .semibold))
                .foregroundColor(.white.opacity(0.55))
                .padding(.horizontal, 14)
                .padding(.bottom, 8)

            ForEach(snapshot.daily) { day in
                HStack(spacing: 12) {
                    Text(day.date.formatted(.dateTime.weekday(.abbreviated)))
                        .font(.system(size: 15, weight: .medium))
                        .foregroundColor(.white)
                        .frame(width: 44, alignment: .leading)

                    Image(systemName: WeatherCode.symbol(day.code, isDay: true))
                        .font(.system(size: 16))
                        .foregroundColor(.white.opacity(0.85))
                        .frame(width: 26)

                    Spacer()

                    Text("\(Int(day.low.rounded()))°")
                        .font(.system(size: 15))
                        .foregroundColor(.white.opacity(0.5))
                        .frame(width: 34, alignment: .trailing)

                    Text("\(Int(day.high.rounded()))°")
                        .font(.system(size: 15, weight: .semibold))
                        .foregroundColor(.white)
                        .frame(width: 34, alignment: .trailing)
                }
                .padding(.horizontal, 14)
                .padding(.vertical, 9)

                if day.id != snapshot.daily.last?.id {
                    Divider()
                        .background(Color.white.opacity(0.10))
                        .padding(.leading, 14)
                }
            }
        }
        .padding(.vertical, 8)
        .background(
            RoundedRectangle(cornerRadius: 16, style: .continuous)
                .fill(Color.white.opacity(0.08))
        )
        .padding(.horizontal, 16)
    }

    private func errorView(_ message: String) -> some View {
        VStack(spacing: 12) {
            Image(systemName: "location.slash.fill")
                .font(.system(size: 34))
                .foregroundColor(.white.opacity(0.6))

            Text(message)
                .font(.system(size: 15))
                .foregroundColor(.white.opacity(0.7))
                .multilineTextAlignment(.center)

            Button("Try Again") {
                store.load()
            }
            .font(.system(size: 15, weight: .semibold))
            .foregroundColor(.white)
            .padding(.horizontal, 18)
            .padding(.vertical, 9)
            .background(Capsule().fill(Color.white.opacity(0.16)))
        }
        .padding(.horizontal, 30)
        .padding(.top, 60)
    }
}
