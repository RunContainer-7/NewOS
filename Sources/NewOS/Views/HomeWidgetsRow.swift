import SwiftUI
import EventKit

/// Two Home Screen widgets: live weather and today's calendar. The weather
/// widget also has the extra large size that iOS 27 added for iPhone.
struct HomeWidgetsRow: View {
    @EnvironmentObject private var os: NewOSState
    @StateObject private var weather = WeatherStore()
    @StateObject private var calendar = CalendarWidgetStore()

    var compact: Bool = false

    var body: some View {
        HStack(spacing: 12) {
            weatherWidget
            calendarWidget
        }
        .frame(height: compact ? 124 : 148)
        .onAppear {
            weather.loadIfAuthorized()
            calendar.loadIfAuthorized()
        }
    }

    private var weatherWidget: some View {
        Button {
            os.open(.weather)
        } label: {
            ZStack(alignment: .topLeading) {
                LinearGradient(colors: [Color(red: 0.22, green: 0.54, blue: 0.94),
                                        Color(red: 0.06, green: 0.20, blue: 0.58)],
                               startPoint: .topLeading, endPoint: .bottomTrailing)

                VStack(alignment: .leading, spacing: 3) {
                    HStack {
                        Text(weather.snapshot?.place ?? "Weather")
                            .font(.system(size: 11.5, weight: .semibold))
                            .foregroundColor(.white.opacity(0.88))
                            .lineLimit(1)
                        Spacer(minLength: 2)
                        Image(systemName: weather.snapshot.map {
                            WeatherCode.symbol($0.code, isDay: $0.isDay)
                        } ?? "cloud.sun.fill")
                            .font(.system(size: 15))
                            .foregroundColor(.white)
                    }

                    Spacer(minLength: 0)

                    if let snapshot = weather.snapshot {
                        Text("\(Int(snapshot.temperature.rounded()))°")
                            .font(.system(size: 36, weight: .light, design: .rounded))
                            .foregroundColor(.white)
                            .minimumScaleFactor(0.7)
                            .lineLimit(1)

                        Text(WeatherCode.text(snapshot.code))
                            .font(.system(size: 10.5, weight: .medium))
                            .foregroundColor(.white.opacity(0.78))
                            .lineLimit(1)
                    } else {
                        Text("Tap for the forecast")
                            .font(.system(size: 13, weight: .semibold))
                            .foregroundColor(.white)
                            .lineLimit(1)
                            .minimumScaleFactor(0.8)

                        Text("Local weather")
                            .font(.system(size: 10.5, weight: .medium))
                            .foregroundColor(.white.opacity(0.72))
                            .lineLimit(1)
                    }
                }
                .padding(11)
            }
            .frame(maxWidth: .infinity, maxHeight: .infinity)
            .clipShape(RoundedRectangle(cornerRadius: 22, style: .continuous))
            .overlay(
                RoundedRectangle(cornerRadius: 22, style: .continuous)
                    .strokeBorder(Color.white.opacity(0.16), lineWidth: 0.8)
            )
            .overlay(
                RoundedRectangle(cornerRadius: 22, style: .continuous)
                    .strokeBorder(
                        LinearGradient(
                            colors: [Color.white.opacity(0.42), Color.white.opacity(0.04), Color.white.opacity(0.22)],
                            startPoint: .topLeading,
                            endPoint: .bottomTrailing
                        ),
                        lineWidth: 1
                    )
                    .allowsHitTesting(false)
            )
            .overlay(
                RoundedRectangle(cornerRadius: 22, style: .continuous)
                    .fill(
                        LinearGradient(colors: [Color.white.opacity(0.14), Color.white.opacity(0.0)],
                                       startPoint: .top,
                                       endPoint: .center)
                    )
                    .allowsHitTesting(false)
            )
        }
        .buttonStyle(.plain)
    }

    private var calendarWidget: some View {
        Button {
            os.open(.calendar)
        } label: {
            ZStack(alignment: .topLeading) {
                LinearGradient(colors: [Color(white: 0.17), Color(white: 0.07)],
                               startPoint: .top, endPoint: .bottom)

                VStack(alignment: .leading, spacing: 4) {
                    HStack {
                        Text("TODAY")
                            .font(.system(size: 10, weight: .bold))
                            .kerning(0.6)
                            .foregroundColor(Color(red: 0.98, green: 0.33, blue: 0.30))
                        Spacer()
                        Text(Date().formatted(.dateTime.day()))
                            .font(.system(size: 12, weight: .semibold))
                            .foregroundColor(.white.opacity(0.7))
                    }

                    if calendar.events.isEmpty {
                        Spacer()
                        Text("No events today")
                            .font(.system(size: 11.5, weight: .medium))
                            .foregroundColor(.white.opacity(0.5))
                        Spacer()
                    } else {
                        Spacer(minLength: 4)
                        ForEach(calendar.events.prefix(3), id: \.eventIdentifier) { event in
                            HStack(spacing: 6) {
                                RoundedRectangle(cornerRadius: 1.5)
                                    .fill(Color(red: 0.98, green: 0.33, blue: 0.30))
                                    .frame(width: 3, height: 22)
                                VStack(alignment: .leading, spacing: 1) {
                                    Text(event.title ?? "Event")
                                        .font(.system(size: 10.5, weight: .semibold))
                                        .foregroundColor(.white)
                                        .lineLimit(1)
                                    Text(event.startDate.formatted(date: .omitted, time: .shortened))
                                        .font(.system(size: 9))
                                        .foregroundColor(.white.opacity(0.5))
                                }
                            }
                        }
                        Spacer(minLength: 0)
                    }
                }
                .padding(11)
            }
            .frame(maxWidth: .infinity, maxHeight: .infinity)
            .clipShape(RoundedRectangle(cornerRadius: 22, style: .continuous))
            .overlay(
                RoundedRectangle(cornerRadius: 22, style: .continuous)
                    .strokeBorder(Color.white.opacity(0.10), lineWidth: 0.8)
            )
            .overlay(
                RoundedRectangle(cornerRadius: 22, style: .continuous)
                    .strokeBorder(
                        LinearGradient(
                            colors: [Color.white.opacity(0.34), Color.white.opacity(0.03), Color.white.opacity(0.16)],
                            startPoint: .topLeading,
                            endPoint: .bottomTrailing
                        ),
                        lineWidth: 1
                    )
                    .allowsHitTesting(false)
            )
            .overlay(
                RoundedRectangle(cornerRadius: 22, style: .continuous)
                    .fill(
                        LinearGradient(colors: [Color.white.opacity(0.10), Color.white.opacity(0.0)],
                                       startPoint: .top,
                                       endPoint: .center)
                    )
                    .allowsHitTesting(false)
            )
        }
        .buttonStyle(.plain)
    }
}

// MARK: - Extra large widget

/// The extra large Home Screen widget that iOS 27 adds. It fills a full row
/// and shows the live forecast from the phone's location.
struct ExtraLargeWeatherWidget: View {
    @EnvironmentObject private var os: NewOSState
    @StateObject private var weather = WeatherStore()

    var compact: Bool = false

    var body: some View {
        Button {
            os.open(.weather)
        } label: {
            ZStack(alignment: .topLeading) {
                LinearGradient(colors: [Color(red: 0.24, green: 0.56, blue: 0.98),
                                        Color(red: 0.10, green: 0.26, blue: 0.70),
                                        Color(red: 0.04, green: 0.14, blue: 0.42)],
                               startPoint: .topLeading, endPoint: .bottomTrailing)

                Circle()
                    .fill(Color(red: 1.0, green: 0.82, blue: 0.35).opacity(0.32))
                    .frame(width: 150, height: 150)
                    .blur(radius: 30)
                    .offset(x: 210, y: -50)

                HStack(alignment: .top, spacing: 14) {
                    VStack(alignment: .leading, spacing: 2) {
                        Text(weather.snapshot?.place ?? "Weather")
                            .font(.system(size: 15, weight: .semibold))
                            .foregroundColor(.white)

                        if let snapshot = weather.snapshot {
                            Text("\(Int(snapshot.temperature.rounded()))°")
                                .font(.system(size: 64, weight: .thin, design: .rounded))
                                .foregroundColor(.white)
                                .minimumScaleFactor(0.6)
                                .lineLimit(1)
                        } else {
                            Text("Weather")
                                .font(.system(size: 44, weight: .light, design: .rounded))
                                .foregroundColor(.white)
                                .lineLimit(1)
                        }

                        Text(weather.snapshot.map { WeatherCode.text($0.code) } ?? "Tap to open Weather")
                            .font(.system(size: 13, weight: .semibold))
                            .foregroundColor(.white.opacity(0.88))
                            .lineLimit(1)
                    }

                    Spacer(minLength: 0)

                    VStack(alignment: .trailing, spacing: 8) {
                        Image(systemName: weather.snapshot.map {
                            WeatherCode.symbol($0.code, isDay: $0.isDay)
                        } ?? "cloud.sun.fill")
                            .font(.system(size: 40, weight: .light))
                            .foregroundColor(.white)

                        if let snapshot = weather.snapshot {
                            Text("H \(Int(snapshot.high.rounded()))°  L \(Int(snapshot.low.rounded()))°")
                                .font(.system(size: 12, weight: .semibold))
                                .foregroundColor(.white.opacity(0.8))
                            Text("Feels \(Int(snapshot.apparent.rounded()))°")
                                .font(.system(size: 11))
                                .foregroundColor(.white.opacity(0.65))
                        } else {
                            Text("Live location")
                                .font(.system(size: 11))
                                .foregroundColor(.white.opacity(0.65))
                        }
                    }
                }
                .padding(16)
            }
            .frame(maxWidth: .infinity)
            .frame(height: compact ? 136 : 168)
            .clipShape(RoundedRectangle(cornerRadius: 28, style: .continuous))
            .overlay(
                RoundedRectangle(cornerRadius: 28, style: .continuous)
                    .strokeBorder(Color.white.opacity(0.18), lineWidth: 0.8)
            )
            .overlay(
                RoundedRectangle(cornerRadius: 28, style: .continuous)
                    .strokeBorder(Color.black.opacity(0.20), lineWidth: 1.8)
            )
            .overlay(
                RoundedRectangle(cornerRadius: 28, style: .continuous)
                    .fill(
                        LinearGradient(colors: [Color.white.opacity(0.16), Color.white.opacity(0.0)],
                                       startPoint: .top,
                                       endPoint: .center)
                    )
                    .allowsHitTesting(false)
            )
        }
        .buttonStyle(.plain)
        .onAppear { weather.loadIfAuthorized() }
    }
}

/// Reads today's events only when Calendar access is already allowed, so the
/// Home Screen never shows a permission alert by itself.
final class CalendarWidgetStore: ObservableObject {
    @Published var events: [EKEvent] = []

    private let store = EKEventStore()

    func loadIfAuthorized() {
        guard hasAccess else { return }
        let start = Date()
        guard let end = Calendar.current.date(byAdding: .day, value: 1, to: start) else { return }
        let predicate = store.predicateForEvents(withStart: start, end: end, calendars: nil)
        events = store.events(matching: predicate).sorted { $0.startDate < $1.startDate }
    }

    private var hasAccess: Bool {
        let status = EKEventStore.authorizationStatus(for: .event)
        if #available(iOS 17.0, *) {
            return status == .fullAccess || status == .authorized
        }
        return status == .authorized
    }
}
