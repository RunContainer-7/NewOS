import SwiftUI
import Combine
import UIKit
import EventKit
import UIKit

/// A month calendar with the real events from the phone.
struct CalendarAppView: View {
    @EnvironmentObject private var os: NewOSState
    @StateObject private var store = CalendarStore()
    @State private var month: Date = {
        let calendar = Calendar.current
        return calendar.date(from: calendar.dateComponents([.year, .month], from: Date())) ?? Date()
    }()

    private let calendar = Calendar.current

    var body: some View {
        AppScaffold(title: "Calendar") {
            Group {
                if store.isAuthorized {
                    calendarContent
                } else if store.isDenied {
                    PermissionNotice(
                        symbol: "calendar",
                        title: "Allow Access to Calendars",
                        message: "NewOS shows your events in its Calendar app. You can change this later in Settings.",
                        isDenied: true
                    ) {}
                } else {
                    PermissionNotice(
                        symbol: "calendar",
                        title: "Calendar",
                        message: "NewOS shows your events in its Calendar app. Your events stay on this phone.",
                        buttonTitle: "Continue"
                    ) {
                        store.requestIfNeeded()
                    }
                }
            }
            .onAppear { store.requestIfNeeded() }
            .onReceive(NotificationCenter.default.publisher(for: UIApplication.didBecomeActiveNotification)) { _ in
                store.requestIfNeeded()
            }
        }
    }

    private var calendarContent: some View {
        ScrollView {
            VStack(spacing: 12) {
                monthHeader
                weekdayHeader
                monthGrid
                Divider().padding(.horizontal, 16)
                eventList
            }
            .padding(.bottom, 40)
        }
    }

    private var monthHeader: some View {
        HStack {
            Text(monthTitle)
                .font(.system(size: 20, weight: .semibold))
            Spacer()
            Button {
                shiftMonth(-1)
            } label: {
                Image(systemName: "chevron.left")
                    .font(.system(size: 14, weight: .semibold))
                    .frame(width: 30, height: 30)
            }
            Button {
                goToday()
            } label: {
                Text("Today")
                    .font(.system(size: 14, weight: .medium))
                    .padding(.horizontal, 10)
                    .padding(.vertical, 6)
                    .background(Capsule().fill(Color.primary.opacity(0.08)))
            }
            Button {
                shiftMonth(1)
            } label: {
                Image(systemName: "chevron.right")
                    .font(.system(size: 14, weight: .semibold))
                    .frame(width: 30, height: 30)
            }
        }
        .foregroundColor(.primary)
        .padding(.horizontal, 18)
    }

    private var weekdayHeader: some View {
        HStack(spacing: 0) {
            ForEach(calendar.veryShortStandaloneWeekdaySymbols, id: \.self) { day in
                Text(day.uppercased())
                    .font(.system(size: 10, weight: .semibold))
                    .foregroundColor(.secondary)
                    .frame(maxWidth: .infinity)
            }
        }
        .padding(.horizontal, 12)
    }

    private var monthGrid: some View {
        LazyVGrid(columns: Array(repeating: GridItem(.flexible(), spacing: 0), count: 7), spacing: 4) {
            ForEach(Array(days.enumerated()), id: \.offset) { _, date in
                if let date = date {
                    dayCell(date)
                } else {
                    Color.clear.frame(height: 44)
                }
            }
        }
        .padding(.horizontal, 10)
    }

    private func dayCell(_ date: Date) -> some View {
        let isSelected = calendar.isDate(date, inSameDayAs: store.selectedDay)
        let isToday = calendar.isDateInToday(date)
        let hasEvents = !store.events(on: date).isEmpty

        return Button {
            store.select(date)
            store.load()
        } label: {
            VStack(spacing: 2) {
                Text("\(calendar.component(.day, from: date))")
                    .font(.system(size: 17, weight: isSelected ? .semibold : .regular))
                    .foregroundColor(isSelected ? .white : (isToday ? Color.red : .primary))
                    .frame(width: 34, height: 34)
                    .background(
                        Circle().fill(isSelected ? Color.red : Color.clear)
                    )
                Circle()
                    .fill(hasEvents ? (isSelected ? Color.white.opacity(0.9) : Color.red) : Color.clear)
                    .frame(width: 4, height: 4)
            }
            .frame(maxWidth: .infinity)
            .frame(height: 44)
        }
        .buttonStyle(.plain)
    }

    private var eventList: some View {
        VStack(alignment: .leading, spacing: 10) {
            Text(dayTitle)
                .font(.system(size: 17, weight: .semibold))
                .padding(.horizontal, 18)

            let events = store.events(on: store.selectedDay)
            if events.isEmpty {
                VStack(spacing: 6) {
                    Text("No Events")
                        .font(.system(size: 15, weight: .medium))
                        .foregroundColor(.secondary)
                    Text("There are no events on this day.")
                        .font(.system(size: 12))
                        .foregroundColor(.secondary.opacity(0.7))
                }
                .frame(maxWidth: .infinity)
                .padding(.vertical, 26)
            } else {
                ForEach(events, id: \.eventIdentifier) { event in
                    eventRow(event)
                }
            }
        }
    }

    private func eventRow(_ event: EKEvent) -> some View {
        HStack(alignment: .top, spacing: 10) {
            Rectangle()
                .fill(Color(UIColor(cgColor: event.calendar.cgColor) ?? .systemRed))
                .frame(width: 3)
                .clipShape(Capsule())

            VStack(alignment: .leading, spacing: 2) {
                Text(event.title ?? "Event")
                    .font(.system(size: 15, weight: .semibold))
                    .foregroundColor(.primary)
                Text(timeText(event))
                    .font(.system(size: 12))
                    .foregroundColor(.secondary)
                if let location = event.location, !location.isEmpty {
                    Text(location)
                        .font(.system(size: 12))
                        .foregroundColor(.secondary.opacity(0.8))
                }
            }

            Spacer()
        }
        .padding(.horizontal, 18)
        .padding(.vertical, 8)
        .background(
            RoundedRectangle(cornerRadius: 12, style: .continuous)
                .fill(Color.primary.opacity(0.04))
                .padding(.horizontal, 14)
        )
    }

    // MARK: - Helpers

    private var monthTitle: String {
        let formatter = DateFormatter()
        formatter.dateFormat = "MMMM yyyy"
        return formatter.string(from: month)
    }

    private var dayTitle: String {
        let formatter = DateFormatter()
        formatter.dateFormat = "EEEE d MMMM"
        return formatter.string(from: store.selectedDay)
    }

    private func timeText(_ event: EKEvent) -> String {
        let formatter = DateFormatter()
        formatter.dateFormat = "h:mm a"
        if event.isAllDay { return "All day" }
        return "\(formatter.string(from: event.startDate)) – \(formatter.string(from: event.endDate))"
    }

    private var days: [Date?] {
        guard let first = calendar.date(from: calendar.dateComponents([.year, .month], from: month)),
              let range = calendar.range(of: .day, in: .month, for: first) else { return [] }
        var result: [Date?] = Array(repeating: nil, count: max(0, calendar.component(.weekday, from: first) - 1))
        for day in range {
            result.append(calendar.date(byAdding: .day, value: day - 1, to: first))
        }
        while result.count % 7 != 0 { result.append(nil) }
        return result
    }

    private func shiftMonth(_ value: Int) {
        guard let newMonth = calendar.date(byAdding: .month, value: value, to: month) else { return }
        month = newMonth
        if let first = calendar.date(from: calendar.dateComponents([.year, .month], from: newMonth)) {
            store.select(first)
            store.load()
        }
    }

    private func goToday() {
        let now = Date()
        month = calendar.date(from: calendar.dateComponents([.year, .month], from: now)) ?? now
        store.select(now)
        store.load()
    }
}
