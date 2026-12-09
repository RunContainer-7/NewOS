import SwiftUI
import UIKit
import UniformTypeIdentifiers
import QuickLook

/// The Files app: import real documents, list them and preview them.
struct FilesAppView: View {
    @EnvironmentObject private var os: NewOSState
    @StateObject private var store = FilesStore()

    @State private var showPicker = false
    @State private var preview: PreviewItem?

    var body: some View {
        AppScaffold(title: "Files") {
            VStack(spacing: 0) {
                HStack {
                    Button {
                        showPicker = true
                    } label: {
                        Label("Browse", systemImage: "folder.badge.plus")
                            .font(.system(size: 14, weight: .semibold))
                            .foregroundColor(.white)
                            .padding(.horizontal, 14)
                            .padding(.vertical, 8)
                            .background(Capsule().fill(Color.blue))
                    }
                    .buttonStyle(.plain)

                    Spacer()

                    Text("\(store.files.count) item\(store.files.count == 1 ? "" : "s")")
                        .font(.system(size: 12))
                        .foregroundColor(.secondary)
                }
                .padding(.horizontal, 20)
                .padding(.bottom, 10)

                if store.files.isEmpty {
                    emptyView
                } else {
                    list
                }
            }
            .sheet(isPresented: $showPicker) {
                DocumentPicker { url in
                    store.importFile(url)
                }
            }
            .sheet(item: $preview) { item in
                QuickLookView(url: item.url)
            }
        }
    }

    private var emptyView: some View {
        VStack(spacing: 10) {
            Image(systemName: "folder")
                .font(.system(size: 46, weight: .light))
                .foregroundColor(.secondary.opacity(0.5))
            Text("No Files")
                .font(.system(size: 17, weight: .semibold))
            Text("Tap Browse to import a document from this phone.")
                .font(.system(size: 13))
                .foregroundColor(.secondary)
                .multilineTextAlignment(.center)
                .padding(.horizontal, 40)
        }
        .frame(maxWidth: .infinity, maxHeight: .infinity)
    }

    private var list: some View {
        ScrollView {
            VStack(spacing: 0) {
                ForEach(store.files) { file in
                    Button {
                        preview = PreviewItem(url: file.url)
                    } label: {
                        HStack(spacing: 12) {
                            Image(systemName: iconName(for: file.url))
                                .font(.system(size: 18, weight: .medium))
                                .foregroundColor(.blue)
                                .frame(width: 38, height: 38)
                                .background(
                                    RoundedRectangle(cornerRadius: 9, style: .continuous)
                                        .fill(Color.blue.opacity(0.12))
                                )

                            VStack(alignment: .leading, spacing: 2) {
                                Text(file.url.lastPathComponent)
                                    .font(.system(size: 15, weight: .medium))
                                    .foregroundColor(.primary)
                                    .lineLimit(1)
                                Text("\(sizeText(file.size)) · \(file.date.formatted(date: .abbreviated, time: .omitted))")
                                    .font(.system(size: 11))
                                    .foregroundColor(.secondary)
                            }

                            Spacer()

                            Image(systemName: "chevron.right")
                                .font(.system(size: 12, weight: .semibold))
                                .foregroundColor(Color(uiColor: .tertiaryLabel))
                        }
                        .padding(.horizontal, 20)
                        .padding(.vertical, 10)
                        .contentShape(Rectangle())
                    }
                    .buttonStyle(.plain)
                    .contextMenu {
                        Button(role: .destructive) {
                            store.delete(file)
                        } label: {
                            Label("Delete", systemImage: "trash")
                        }
                    }

                    Divider().padding(.leading, 70)
                }
            }
            .padding(.bottom, 40)
        }
    }

    private func iconName(for url: URL) -> String {
        switch url.pathExtension.lowercased() {
        case "jpg", "jpeg", "png", "heic", "gif":
            return "photo"
        case "m4a", "mp3", "wav", "aac":
            return "waveform"
        case "pdf":
            return "doc.richtext"
        case "zip":
            return "archivebox"
        default:
            return "doc"
        }
    }

    private func sizeText(_ bytes: Int64) -> String {
        let formatter = ByteCountFormatter()
        formatter.countStyle = .file
        return formatter.string(fromByteCount: bytes)
    }
}

// MARK: - Store

struct StoredFile: Identifiable {
    let id: String
    let url: URL
    let size: Int64
    let date: Date
}

final class FilesStore: ObservableObject {
    @Published var files: [StoredFile] = []

    private var folder: URL {
        FileManager.default.urls(for: .documentDirectory, in: .userDomainMask)[0]
    }

    init() {
        load()
    }

    func load() {
        let urls = (try? FileManager.default.contentsOfDirectory(
            at: folder,
            includingPropertiesForKeys: [.fileSizeKey, .creationDateKey],
            options: [.skipsHiddenFiles]
        )) ?? []

        files = urls
            .filter { $0.lastPathComponent != "Recordings" }
            .map { url in
                let values = try? url.resourceValues(forKeys: [.fileSizeKey, .creationDateKey])
                return StoredFile(id: url.lastPathComponent,
                                  url: url,
                                  size: Int64(values?.fileSize ?? 0),
                                  date: values?.creationDate ?? Date())
            }
            .sorted { $0.date > $1.date }
    }

    func importFile(_ url: URL) {
        let destination = folder.appendingPathComponent(url.lastPathComponent)
        try? FileManager.default.removeItem(at: destination)
        try? FileManager.default.copyItem(at: url, to: destination)
        load()
    }

    func delete(_ file: StoredFile) {
        try? FileManager.default.removeItem(at: file.url)
        load()
    }
}

// MARK: - Document picker

struct DocumentPicker: UIViewControllerRepresentable {
    var onPick: (URL) -> Void

    func makeUIViewController(context: Context) -> UIDocumentPickerViewController {
        let picker = UIDocumentPickerViewController(forOpeningContentTypes: [.item], asCopy: true)
        picker.delegate = context.coordinator
        picker.allowsMultipleSelection = false
        return picker
    }

    func updateUIViewController(_ uiViewController: UIDocumentPickerViewController, context: Context) {}

    func makeCoordinator() -> Coordinator {
        Coordinator(onPick: onPick)
    }

    final class Coordinator: NSObject, UIDocumentPickerDelegate {
        let onPick: (URL) -> Void

        init(onPick: @escaping (URL) -> Void) {
            self.onPick = onPick
        }

        func documentPicker(_ controller: UIDocumentPickerViewController,
                            didPickDocumentsAt urls: [URL]) {
            if let url = urls.first { onPick(url) }
        }
    }
}

// MARK: - QuickLook

struct PreviewItem: Identifiable {
    let id = UUID()
    let url: URL
}

struct QuickLookView: UIViewControllerRepresentable {
    let url: URL

    func makeUIViewController(context: Context) -> QLPreviewController {
        let controller = QLPreviewController()
        controller.dataSource = context.coordinator
        return controller
    }

    func updateUIViewController(_ uiViewController: QLPreviewController, context: Context) {}

    func makeCoordinator() -> Coordinator {
        Coordinator(url: url)
    }

    final class Coordinator: NSObject, QLPreviewControllerDataSource {
        let url: URL

        init(url: URL) {
            self.url = url
        }

        func numberOfPreviewItems(in controller: QLPreviewController) -> Int {
            1
        }

        func previewController(_ controller: QLPreviewController,
                               previewItemAt index: Int) -> QLPreviewItem {
            url as NSURL
        }
    }
}
