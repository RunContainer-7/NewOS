import SwiftUI
import UIKit

// MARK: - Model

struct Note: Identifiable, Codable, Equatable {
    var id: UUID = UUID()
    var title: String
    var text: String
    var updatedAt: Date = Date()
}

/// Notes are small, so they are saved to `UserDefaults` as JSON.
final class NotesStore: ObservableObject {
    @Published var notes: [Note] = []

    private let storageKey = "newos.notes.v1"

    init() {
        load()
    }

    @discardableResult
    func create() -> Note {
        let note = Note(title: "New Note", text: "")
        notes.insert(note, at: 0)
        save()
        return note
    }

    func note(with id: UUID) -> Note? {
        notes.first { $0.id == id }
    }

    func update(id: UUID, title: String, text: String) {
        guard let index = notes.firstIndex(where: { $0.id == id }) else { return }
        notes[index].title = title
        notes[index].text = text
        notes[index].updatedAt = Date()
        save()
    }

    func delete(id: UUID) {
        notes.removeAll { $0.id == id }
        save()
    }

    func delete(at offsets: IndexSet) {
        notes.remove(atOffsets: offsets)
        save()
    }

    func save() {
        guard let data = try? JSONEncoder().encode(notes) else { return }
        UserDefaults.standard.set(data, forKey: storageKey)
    }

    private func load() {
        if let data = UserDefaults.standard.data(forKey: storageKey),
           let decoded = try? JSONDecoder().decode([Note].self, from: data),
           !decoded.isEmpty {
            notes = decoded
            return
        }

        notes = [
            Note(title: "Welcome to Notes",
                 text: "This note is stored on your device with UserDefaults, so it survives a relaunch.\n\nTap the pencil to write a note. Swipe a row, or use the trash button, to delete it.")
        ]
        save()
    }
}

// MARK: - Notes app

struct NotesAppView: View {
    @EnvironmentObject private var os: NewOSState
    @Environment(\.glassDarkMode) private var darkMode

    @StateObject private var store = NotesStore()
    @State private var editingID: UUID?

    init() {
        // Make the text editor and table views transparent so the glass shows.
        UITextView.appearance().backgroundColor = .clear
        UITableView.appearance().backgroundColor = .clear
    }

    var body: some View {
        AppScaffold(title: "Notes",
                    subtitle: "\(store.notes.count) note\(store.notes.count == 1 ? "" : "s") on device") {
            ZStack {
                if let editingID = editingID, let note = store.note(with: editingID) {
                    editor(for: note)
                        .transition(.move(edge: .trailing).combined(with: .opacity))
                } else {
                    listView
                        .transition(.opacity)
                }
            }
            .animation(NewOSTheme.panel, value: editingID)
        }
    }

    // MARK: List

    private var listView: some View {
        VStack(spacing: 10) {
            HStack(spacing: 10) {
                Button(action: { createNote() }) {
                    HStack(spacing: 6) {
                        Image(systemName: "square.and.pencil")
                            .font(.system(size: 12, weight: .bold))
                        Text("New note")
                            .font(.system(size: 12, weight: .semibold))
                    }
                    .foregroundColor(.white)
                    .padding(.horizontal, 14)
                    .padding(.vertical, 9)
                    .liquidGlass(cornerRadius: 18,
                                 tint: Color(red: 1.0, green: 0.78, blue: 0.30),
                                 tintOpacity: 0.55,
                                 interactive: false)
                }
                .buttonStyle(IconButtonStyle())

                Spacer()

                Text("Saved with UserDefaults")
                    .font(.system(size: 9, weight: .regular))
                    .foregroundColor(NewOSTheme.secondary(darkMode))
            }
            .padding(.horizontal, 20)

            if store.notes.isEmpty {
                emptyState
            } else {
                ScrollView(.vertical, showsIndicators: false) {
                    VStack(spacing: 10) {
                        ForEach(store.notes) { note in
                            noteRow(note)
                        }
                    }
                    .padding(.horizontal, 18)
                    .padding(.vertical, 6)
                }
            }
        }
    }

    private var emptyState: some View {
        VStack(spacing: 10) {
            Image(systemName: "note.text")
                .font(.system(size: 34, weight: .light))
            Text("No notes yet")
                .font(.system(size: 13, weight: .semibold))
        }
        .foregroundColor(NewOSTheme.secondary(darkMode))
        .frame(maxWidth: .infinity, maxHeight: .infinity)
    }

    private func noteRow(_ note: Note) -> some View {
        Button(action: { editingID = note.id }) {
            VStack(alignment: .leading, spacing: 4) {
                Text(note.title.isEmpty ? "Untitled" : note.title)
                    .font(.system(size: 14, weight: .semibold))
                    .foregroundColor(NewOSTheme.primary(darkMode))
                    .lineLimit(1)
                Text(note.text.isEmpty ? "No additional text" : note.text)
                    .font(.system(size: 11, weight: .regular))
                    .foregroundColor(NewOSTheme.secondary(darkMode))
                    .lineLimit(2)
                    .multilineTextAlignment(.leading)
                Text(dateText(note.updatedAt))
                    .font(.system(size: 9, weight: .regular))
                    .foregroundColor(NewOSTheme.secondary(darkMode).opacity(0.8))
                    .padding(.top, 2)
            }
            .frame(maxWidth: .infinity, alignment: .leading)
            .padding(14)
            .liquidGlass(cornerRadius: 22, fillOpacity: 0.12, interactive: false)
        }
        .buttonStyle(IconButtonStyle())
    }

    // MARK: Editor

    private func editor(for note: Note) -> some View {
        NoteEditorView(note: note,
                       store: store,
                       onClose: {
                           withAnimation(NewOSTheme.panel) { editingID = nil }
                       },
                       onDelete: {
                           store.delete(id: note.id)
                           withAnimation(NewOSTheme.panel) { editingID = nil }
                       })
    }

    private func createNote() {
        let note = store.create()
        editingID = note.id
        Haptics.impact(.light, enabled: os.hapticsEnabled)
    }

    private func dateText(_ date: Date) -> String {
        let formatter = DateFormatter()
        formatter.dateFormat = "MMM d, h:mm a"
        return formatter.string(from: date)
    }
}

// MARK: - Editor

struct NoteEditorView: View {
    @Environment(\.glassDarkMode) private var darkMode

    let note: Note
    @ObservedObject var store: NotesStore
    var onClose: () -> Void
    var onDelete: () -> Void

    @State private var title: String = ""
    @State private var noteText: String = ""

    var body: some View {
        VStack(spacing: 10) {
            HStack(spacing: 10) {
                Button(action: saveAndClose) {
                    HStack(spacing: 5) {
                        Image(systemName: "chevron.left")
                            .font(.system(size: 10, weight: .bold))
                        Text("Notes")
                            .font(.system(size: 12, weight: .semibold))
                    }
                    .foregroundColor(NewOSTheme.primary(darkMode))
                    .padding(.horizontal, 12)
                    .padding(.vertical, 8)
                    .liquidGlass(cornerRadius: 16, interactive: false)
                }
                .buttonStyle(IconButtonStyle())

                Spacer()

                Button(action: onDelete) {
                    Image(systemName: "trash")
                        .font(.system(size: 12, weight: .semibold))
                        .foregroundColor(Color(red: 1.0, green: 0.45, blue: 0.45))
                        .padding(9)
                        .liquidGlass(cornerRadius: 16, interactive: false)
                }
                .buttonStyle(IconButtonStyle())
            }
            .padding(.horizontal, 20)

            VStack(alignment: .leading, spacing: 10) {
                TextField("Title", text: $title)
                    .font(.system(size: 18, weight: .semibold))
                    .foregroundColor(NewOSTheme.primary(darkMode))
                    .accentColor(NewOSTheme.primary(darkMode))
                    .onChange(of: title) { _ in persist() }

                GlassDivider()

                TextEditor(text: $noteText)
                    .font(.system(size: 13, weight: .regular))
                    .foregroundColor(NewOSTheme.primary(darkMode))
                    .accentColor(NewOSTheme.primary(darkMode))
                    .frame(maxWidth: .infinity, maxHeight: .infinity)
                    .onChange(of: noteText) { _ in persist() }
            }
            .padding(16)
            .liquidGlass(cornerRadius: 24, fillOpacity: 0.15, interactive: false)
            .padding(.horizontal, 18)
            .padding(.bottom, 6)
        }
        .onAppear {
            title = note.title
            noteText = note.text
        }
    }

    private func persist() {
        store.update(id: note.id, title: title, text: noteText)
    }

    private func saveAndClose() {
        persist()
        store.save()
        onClose()
    }
}
