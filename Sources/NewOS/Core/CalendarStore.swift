import Foundation
import EventKit
import UIKit
import Combine

/// Real calendar events from the phone.
final class CalendarStore: ObservableObject {
    @Published var status: EKAuthorizationStatus = EKEventStore.authorizationStatus(for: .event)
    @Published var events: [EKEvent] = []
    @Published var selectedDay: Date = Calendar.current.startOfDay(for: Date())

    private let store = EKEventStore()

    var isAuthorized: Bool {
        if #available(iOS 17.0, *) {
            return status == .fullAccess || status == .authorized
        }
        return status == .authorized
    }

    var isDenied: Bool { status == .denied || status == .restricted }

    func requestIfNeeded() {
        guard status == .notDetermined else {
            if isAuthorized { load() }
            return
        }
        if #available(iOS 17.0, *) {
            store.requestFullAccessToEvents { [weak self] granted, _ in
                DispatchQueue.main.async {
                    self?.status = EKEventStore.authorizationStatus(for: .event)
                    if granted { self?.load() }
                }
            }
        } else {
            store.requestAccess(to: .event) { [weak self] granted, _ in
                DispatchQueue.main.async {
                    self?.status = EKEventStore.authorizationStatus(for: .event)
                    if granted { self?.load() }
                }
            }
        }
    }

    func load() {
        guard isAuthorized else { return }
        let calendar = Calendar.current
        let start = calendar.date(byAdding: .day, value: -31, to: selectedDay) ?? selectedDay
        let end = calendar.date(byAdding: .day, value: 90, to: selectedDay) ?? selectedDay
        let predicate = store.predicateForEvents(withStart: start, end: end, calendars: nil)
        events = store.events(matching: predicate).sorted { $0.startDate < $1.startDate }
        objectWillChange.send()
    }

    func events(on day: Date) -> [EKEvent] {
        let calendar = Calendar.current
        return events.filter { calendar.isDate($0.startDate, inSameDayAs: day) }
            .sorted { $0.startDate < $1.startDate }
    }

    func select(_ day: Date) {
        selectedDay = Calendar.current.startOfDay(for: day)
    }
}
