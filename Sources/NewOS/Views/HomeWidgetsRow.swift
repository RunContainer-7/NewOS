import SwiftUI
import EventKit

/// Two medium Home Screen widgets: live weather and today's calendar.
struct HomeWidgetsRow: View {
    @EnvironmentObject private var os: NewOSState
    @StateObject private var weather = WeatherStore()
    @StateObject private var calendar = CalendarWidgetStore()

    var body: some View {
        HStack(spacing: 14) {
            weatherWidget
            calendarWidget
        }
        .frame(height: 150)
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
                LinearGradient(colors: [Color(red: 0.20, green: 0.52, blue: 0.92),
                                        Color(red: 0.06, green: 0.22, blue: 0.60)],
                               startPoint: .topLeading, endPoint: .bottomTrailing)

                VStack(alignment: .leading, spacing: 4) {
                    HStack {
                        Text(weather.snapshot?.place ?? "Weather")
                            .font(.system(size: 12, weight: .semibold))
                            .foregroundColor(.white.opacity(0.85))
                            .lineLimit(1)
                        Spacer()
                        Image(systemName: weather.snapshot.map {
                            WeatherCode.symbol($0.code, isDay: $0.isDay)
                        } ?? "cloud.sun.fill")
                            .font(.system(size: 16))
                            .foregroundColor(.white)
                    }

                    Spacer()

                    Text(weather.snapshot.map { "\(Int($0.temperature.rounded()))°" } ?? "—")
                        .font(.system(size: 38, weight: .light, design: .rounded))
                        .foregroundColor(.white)

                    Text(weather.snapshot.map { WeatherCode.text($0.code) } ?? "Tap to open")
                        .font(.system(size: 11, weight: .medium))
                        .foregroundColor(.white.opacity(0.75))
                        .lineLimit(1)
                }
                .padding(12)
            }
            .frame(maxWidth: .infinity, maxHeight: .infinity)
            .clipShape(RoundedRectangle(cornerRadius: 20, style: .continuous))
        }
        .buttonStyle(.plain)
    }

    private var calendarWidget: some View {
        Button {
            os.open(.calendar)
        } label: {
            ZStack(alignment: .topLeading) {
                Color(white: 0.12)

                VStack(alignment: .leading, spacing: 5) {
                    HStack {
                        Text("TODAY")
                            .font(.system(size: 10, weight: .bold))
                            .kerning(0.6)
                            .foregroundColor(Color(red: 0.96, green: 0.25, blue: 0.21))
                        Spacer()
                        Text(Date().formatted(.dateTime.day()))
                            .font(.system(size: 13, weight: .semibold))
                            .foregroundColor(.white.opacity(0.7))
                    }

                    if calendar.events.isEmpty {
                        Spacer()
                        Text("No events today")
                            .font(.system(size: 12, weight: .medium))
                            .foregroundColor(.white.opacity(0.5))
                        Spacer()
                    } else {
                        ForEach(calendar.events.prefix(3), id: \.eventIdentifier) { event in
                            HStack(spacing: 6) {
                                RoundedRectangle(cornerRadius: 1.5)
                                    .fill(Color(red: 0.96, green: 0.25, blue: 0.21))
                                    .frame(width: 3, height: 24)

                                VStack(alignment: .leading, spacing: 1) {
                                    Text(event.title ?? "Event")
                                        .font(.system(size: 11, weight: .semibold))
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
                .padding(12)
            }
            .frame(maxWidth: .infinity, maxHeight: .infinity)
            .clipShape(RoundedRectangle(cornerRadius: 20, style: .continuous))
        }
        .buttonStyle(.plain)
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
