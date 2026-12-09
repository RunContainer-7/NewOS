import Foundation
import EventKit
import Combine

/// Real reminders from the phone, through EventKit.
final class RemindersStore: ObservableObject {
    @Published var status: EKAuthorizationStatus = EKEventStore.authorizationStatus(for: .reminder)
    @Published var items: [EKReminder] = []
    @Published var errorText: String?

    private let store = EKEventStore()

    var isAuthorized: Bool {
        if #available(iOS 17.0, *) {
            return status == .fullAccess || status == .authorized
        }
        return status == .authorized
    }

    var isDenied: Bool { status == .denied || status == .restricted }

    func requestIfNeeded() {
        if isAuthorized {
            load()
            return
        }
        guard status == .notDetermined else { return }

        if #available(iOS 17.0, *) {
            store.requestFullAccessToReminders { [weak self] granted, _ in
                DispatchQueue.main.async {
                    self?.status = EKEventStore.authorizationStatus(for: .reminder)
                    if granted { self?.load() }
                }
            }
        } else {
            store.requestAccess(to: .reminder) { [weak self] granted, _ in
                DispatchQueue.main.async {
                    self?.status = EKEventStore.authorizationStatus(for: .reminder)
                    if granted { self?.load() }
                }
            }
        }
    }

    func load() {
        guard isAuthorized else { return }
        let predicate = store.predicateForReminders(in: nil)
        store.fetchReminders(matching: predicate) { [weak self] reminders in
            DispatchQueue.main.async {
                self?.items = (reminders ?? []).sorted { first, second in
                    if first.isCompleted != second.isCompleted {
                        return !first.isCompleted
                    }
                    let firstDate = first.dueDateComponents?.date ?? Date.distantFuture
                    let secondDate = second.dueDateComponents?.date ?? Date.distantFuture
                    if firstDate != secondDate { return firstDate < secondDate }
                    return first.title.localizedCaseInsensitiveCompare(second.title) == .orderedAscending
                }
            }
        }
    }

    func add(_ title: String) {
        let trimmed = title.trimmingCharacters(in: .whitespacesAndNewlines)
        guard !trimmed.isEmpty else { return }

        let reminder = EKReminder(eventStore: store)
        reminder.title = trimmed
        reminder.calendar = store.defaultCalendarForNewReminders()

        do {
            try store.save(reminder, commit: true)
            load()
        } catch {
            errorText = error.localizedDescription
        }
    }

    func toggle(_ reminder: EKReminder) {
        reminder.isCompleted.toggle()
        do {
            try store.save(reminder, commit: true)
            load()
        } catch {
            errorText = error.localizedDescription
        }
    }

    func delete(_ reminder: EKReminder) {
        do {
            try store.remove(reminder, commit: true)
            load()
        } catch {
            errorText = error.localizedDescription
        }
    }
}
