import SwiftUI
import Combine
import UIKit
import EventKit

/// The Reminders app, with the real reminders from the phone.
struct RemindersAppView: View {
    @EnvironmentObject private var os: NewOSState
    @StateObject private var store = RemindersStore()

    @State private var newTitle = ""

    private var incomplete: [EKReminder] {
        store.items.filter { !$0.isCompleted }
    }

    private var completed: [EKReminder] {
        store.items.filter { $0.isCompleted }
    }

    var body: some View {
        AppScaffold(title: "Reminders") {
            Group {
                if store.isAuthorized {
                    content
                } else if store.isDenied {
                    PermissionNotice(
                        symbol: "list.bullet",
                        title: "Allow Access to Reminders",
                        message: "NewOS shows your reminders in its Reminders app. You can change this later in Settings.",
                        isDenied: true
                    ) {}
                } else {
                    PermissionNotice(
                        symbol: "list.bullet",
                        title: "Reminders",
                        message: "NewOS shows your reminders in its Reminders app. Your reminders stay on this phone.",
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

    private var content: some View {
        VStack(spacing: 0) {
            addBar

            List {
                if !incomplete.isEmpty {
                    Section("Incomplete") {
                        ForEach(incomplete, id: \.calendarItemIdentifier) { reminder in
                            row(reminder)
                        }
                    }
                }

                if !completed.isEmpty {
                    Section("Completed") {
                        ForEach(completed, id: \.calendarItemIdentifier) { reminder in
                            row(reminder)
                        }
                    }
                }

                if store.items.isEmpty {
                    Text("No Reminders")
                        .font(.system(size: 15))
                        .foregroundColor(.secondary)
                        .frame(maxWidth: .infinity, alignment: .center)
                        .padding(.vertical, 30)
                        .listRowBackground(Color.clear)
                }
            }
            .listStyle(.insetGrouped)
        }
    }

    private var addBar: some View {
        HStack(spacing: 10) {
            Image(systemName: "plus.circle.fill")
                .font(.system(size: 20))
                .foregroundColor(.blue)

            TextField("New Reminder", text: $newTitle)
                .font(.system(size: 16))
                .textInputAutocapitalization(.sentences)
                .onSubmit(add)

            if !newTitle.isEmpty {
                Button(action: add) {
                    Text("Add")
                        .font(.system(size: 15, weight: .semibold))
                }
            }
        }
        .padding(.horizontal, 16)
        .frame(height: 46)
        .background(Color(uiColor: .secondarySystemGroupedBackground))
        .clipShape(RoundedRectangle(cornerRadius: 12, style: .continuous))
        .padding(.horizontal, 16)
        .padding(.bottom, 6)
    }

    private func add() {
        store.add(newTitle)
        newTitle = ""
    }

    private func row(_ reminder: EKReminder) -> some View {
        HStack(spacing: 12) {
            Button {
                store.toggle(reminder)
            } label: {
                Image(systemName: reminder.isCompleted ? "checkmark.circle.fill" : "circle")
                    .font(.system(size: 22))
                    .foregroundColor(reminder.isCompleted ? .blue : Color.secondary)
            }
            .buttonStyle(.plain)

            VStack(alignment: .leading, spacing: 2) {
                Text(reminder.title)
                    .font(.system(size: 16))
                    .foregroundColor(.primary)
                    .strikethrough(reminder.isCompleted)

                if let date = reminder.dueDateComponents?.date {
                    Text(date.formatted(date: .abbreviated, time: .shortened))
                        .font(.system(size: 12))
                        .foregroundColor(.secondary)
                }
            }

            Spacer()
        }
        .padding(.vertical, 2)
        .swipeActions {
            Button(role: .destructive) {
                store.delete(reminder)
            } label: {
                Label("Delete", systemImage: "trash")
            }
        }
    }
}
