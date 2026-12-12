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
                LinearGradient(colors: [Color(red: 0.30, green: 0.60, blue: 0.96),
                                        Color(red: 0.12, green: 0.38, blue: 0.82),
                                        Color(red: 0.05, green: 0.23, blue: 0.60)],
                               startPoint: .topLeading, endPoint: .bottomTrailing)

                RadialGradient(colors: [Color.white.opacity(0.20), Color.white.opacity(0.0)],
                               center: UnitPoint(x: 0.78, y: 0.12),
                               startRadius: 0, endRadius: 120)

                VStack(alignment: .leading, spacing: 2) {
                    HStack {
                        Text(weather.snapshot?.place ?? "Weather")
                            .font(.system(size: 11.5, weight: .semibold))
                            .foregroundColor(.white.opacity(0.92))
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
                            .font(.system(size: 38, weight: .light, design: .rounded))
                            .foregroundColor(.white)
                            .minimumScaleFactor(0.7)
                            .lineLimit(1)

                        Text(WeatherCode.text(snapshot.code))
                            .font(.system(size: 10.5, weight: .medium))
                            .foregroundColor(.white.opacity(0.82))
                            .lineLimit(1)

                        Text("H:\(Int(snapshot.high.rounded()))°  L:\(Int(snapshot.low.rounded()))°")
                            .font(.system(size: 10, weight: .semibold))
                            .foregroundColor(.white.opacity(0.86))
                            .lineLimit(1)
                            .padding(.top, 1)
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
            .overlay(IOS27WidgetRim(radius: 22))
            .overlay(WidgetTopSheen(radius: 22))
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
                        Text("No Events Today")
                            .font(.system(size: 11.5, weight: .medium))
                            .foregroundColor(.white.opacity(0.5))
                            .padding(.top, 4)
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
            .overlay(IOS27WidgetRim(radius: 22))
            .overlay(WidgetTopSheen(radius: 22))
        }
        .buttonStyle(.plain)
    }
}

// MARK: - Extra large widget

/// The extra large Home Screen widget that iOS 27 adds. It fills a full page
/// with the live forecast, on a milky glass panel like Apple's weather widget.
struct ExtraLargeWeatherWidget: View {
    @EnvironmentObject private var os: NewOSState
    @StateObject private var weather = WeatherStore()

    var compact: Bool = false

    private let radius: CGFloat = 30

    private static let weekdayFormatter: DateFormatter = {
        let formatter = DateFormatter()
        formatter.dateFormat = "EEE"
        return formatter
    }()

    private static let hourFormatter: DateFormatter = {
        let formatter = DateFormatter()
        formatter.dateFormat = "ha"
        return formatter
    }()

    var body: some View {
        Button {
            os.open(.weather)
        } label: {
            ZStack(alignment: .topLeading) {
                // iOS 27 weather puts the forecast on light liquid glass so
                // the wallpaper shows through, instead of a solid poster.
                GlassBackground(dark: false)

                LinearGradient(
                    colors: [Color(red: 0.34, green: 0.50, blue: 0.74).opacity(0.38),
                             Color(red: 0.12, green: 0.19, blue: 0.36).opacity(0.30)],
                    startPoint: .topLeading,
                    endPoint: .bottomTrailing
                )

                VStack(alignment: .leading, spacing: compact ? 8 : 11) {
                    header

                    if let snapshot = weather.snapshot {
                        temperatureBlock(snapshot)
                        rule
                        statsBlock(snapshot)
                        rule
                        hourlyBlock(snapshot)
                        rule
                        forecastBlock(snapshot)
                    } else {
                        emptyBlock
                    }
                }
                .padding(compact ? 14 : 18)
                .frame(maxWidth: .infinity, maxHeight: .infinity, alignment: .topLeading)
            }
            .frame(maxWidth: .infinity, maxHeight: .infinity)
            .clipShape(RoundedRectangle(cornerRadius: radius, style: .continuous))
            .overlay(IOS27WidgetRim(radius: radius, strong: true))
            .overlay(WidgetTopSheen(radius: radius, strength: 0.09))
        }
        .buttonStyle(.plain)
        .onAppear { weather.loadIfAuthorized() }
    }

    private var header: some View {
        HStack(spacing: 5) {
            Image(systemName: "location.fill")
                .font(.system(size: compact ? 9 : 10, weight: .bold))

            Text(weather.snapshot?.place ?? "Weather")
                .font(.system(size: compact ? 13 : 15, weight: .semibold))
                .lineLimit(1)

            Spacer(minLength: 6)

            Image(systemName: weather.snapshot.map {
                WeatherCode.symbol($0.code, isDay: $0.isDay)
            } ?? "cloud.sun.fill")
                .font(.system(size: compact ? 24 : 32, weight: .regular))
        }
        .foregroundColor(.white)
        .shadow(color: .black.opacity(0.22), radius: 3, y: 1)
    }

    private func temperatureBlock(_ snapshot: WeatherSnapshot) -> some View {
        HStack(alignment: .center, spacing: 10) {
            Text("\(Int(snapshot.temperature.rounded()))°")
                .font(.system(size: compact ? 46 : 62, weight: .regular, design: .rounded))
                .minimumScaleFactor(0.7)
                .lineLimit(1)

            VStack(alignment: .leading, spacing: 2) {
                Text(WeatherCode.text(snapshot.code))
                    .font(.system(size: compact ? 13 : 16, weight: .semibold))
                Text("H:\(Int(snapshot.high.rounded()))°  L:\(Int(snapshot.low.rounded()))°")
                    .font(.system(size: 11.5, weight: .medium))
                    .opacity(0.78)
            }

            Spacer(minLength: 0)
        }
        .foregroundColor(.white)
    }

    private var rule: some View {
        Rectangle()
            .fill(Color.white.opacity(0.22))
            .frame(height: 0.7)
    }

    private func statsBlock(_ snapshot: WeatherSnapshot) -> some View {
        HStack(spacing: 0) {
            stat(symbol: "thermometer",
                 label: "Feels Like",
                 value: "\(Int(snapshot.apparent.rounded()))°")
            stat(symbol: "drop.fill",
                 label: "Humidity",
                 value: "\(snapshot.humidity)%")
            stat(symbol: "wind",
                 label: "Wind",
                 value: "\(Int(snapshot.wind.rounded())) km/h")
        }
    }

    private func stat(symbol: String, label: String, value: String) -> some View {
        VStack(spacing: 3) {
            HStack(spacing: 4) {
                Image(systemName: symbol)
                    .font(.system(size: 9, weight: .semibold))
                Text(label)
                    .font(.system(size: 9.5, weight: .medium))
                    .lineLimit(1)
            }
            .opacity(0.72)

            Text(value)
                .font(.system(size: compact ? 12 : 14, weight: .semibold))
                .lineLimit(1)
                .minimumScaleFactor(0.7)
        }
        .foregroundColor(.white)
        .frame(maxWidth: .infinity)
    }

    private func hourlyBlock(_ snapshot: WeatherSnapshot) -> some View {
        let hours = Array(snapshot.hourly.prefix(compact ? 6 : 8))
        return HStack(spacing: 0) {
            ForEach(Array(hours.enumerated()), id: \.element.id) { index, hour in
                VStack(spacing: compact ? 3 : 4) {
                    Text(index == 0 ? "Now" : Self.hourFormatter.string(from: hour.date))
                        .font(.system(size: 9, weight: .medium))
                        .opacity(0.72)
                    Image(systemName: WeatherCode.symbol(hour.code, isDay: isDay(hour.date)))
                        .font(.system(size: compact ? 10 : 12, weight: .medium))
                    Text("\(Int(hour.temperature.rounded()))°")
                        .font(.system(size: compact ? 10.5 : 12, weight: .semibold))
                }
                .foregroundColor(.white)
                .frame(maxWidth: .infinity)
            }
        }
    }

    private func isDay(_ date: Date) -> Bool {
        let hour = Calendar.current.component(.hour, from: date)
        return hour >= 6 && hour < 19
    }

    private func forecastBlock(_ snapshot: WeatherSnapshot) -> some View {
        let days = Array(snapshot.daily.prefix(compact ? 4 : 7))
        return VStack(spacing: 0) {
            ForEach(Array(days.enumerated()), id: \.element.id) { index, day in
                HStack(spacing: 6) {
                    Text(Self.weekdayFormatter.string(from: day.date))
                        .frame(width: 34, alignment: .leading)

                    Image(systemName: WeatherCode.symbol(day.code, isDay: true))
                        .font(.system(size: 12, weight: .medium))
                        .frame(width: 24)

                    Spacer(minLength: 0)

                    Text("\(Int(day.low.rounded()))°")
                        .opacity(0.62)
                        .frame(width: 30, alignment: .trailing)
                    Text("\(Int(day.high.rounded()))°")
                        .fontWeight(.semibold)
                        .frame(width: 32, alignment: .trailing)
                }
                .font(.system(size: compact ? 11 : 12.5))
                .foregroundColor(.white)
                .frame(minHeight: compact ? 22 : 26, maxHeight: .infinity)

                if index < days.count - 1 {
                    Rectangle()
                        .fill(Color.white.opacity(0.10))
                        .frame(height: 0.6)
                }
            }
        }
        .frame(maxHeight: .infinity)
    }

    private var emptyBlock: some View {
        VStack(alignment: .leading, spacing: 6) {
            Text("Weather")
                .font(.system(size: compact ? 30 : 38, weight: .semibold))
            Text("Tap to open Weather and allow location access.")
                .font(.system(size: 12.5, weight: .medium))
                .opacity(0.75)
                .fixedSize(horizontal: false, vertical: true)
            Spacer(minLength: 0)
        }
        .foregroundColor(.white)
        .padding(.top, 4)
    }
}

// MARK: - Glass rim

/// The iOS 27 widget edge: a darker outer rim and a brighter inner highlight
/// at the top and bottom. This keeps the glass from looking like a sticker.
struct IOS27WidgetRim: View {
    let radius: CGFloat
    var strong: Bool = false

    var body: some View {
        ZStack {
            RoundedRectangle(cornerRadius: radius, style: .continuous)
                .strokeBorder(Color.black.opacity(strong ? 0.30 : 0.24),
                              lineWidth: strong ? 1.6 : 1.2)

            RoundedRectangle(cornerRadius: radius, style: .continuous)
                .strokeBorder(
                    LinearGradient(
                        colors: [Color.white.opacity(0.34),
                                 Color.white.opacity(0.03),
                                 Color.white.opacity(0.16)],
                        startPoint: .topLeading,
                        endPoint: .bottomTrailing
                    ),
                    lineWidth: 0.9
                )
        }
        .allowsHitTesting(false)
    }
}

struct WidgetTopSheen: View {
    let radius: CGFloat
    var strength: Double = 0.07

    var body: some View {
        RoundedRectangle(cornerRadius: radius, style: .continuous)
            .fill(
                LinearGradient(
                    colors: [Color.white.opacity(strength), Color.white.opacity(0)],
                    startPoint: .top,
                    endPoint: .center
                )
            )
            .allowsHitTesting(false)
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
