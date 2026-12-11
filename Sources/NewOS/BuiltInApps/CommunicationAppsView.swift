import SwiftUI
import UIKit
import MessageUI
import Contacts

// MARK: - Phone

/// The Phone app: a real keypad that starts a real call, plus the contacts
/// on the phone for one-tap dialing.
struct PhoneAppView: View {
    @EnvironmentObject private var os: NewOSState
    @StateObject private var store = ContactsStore()

    @State private var number = ""

    private let rows: [[String]] = [["1", "2", "3"], ["4", "5", "6"], ["7", "8", "9"], ["*", "0", "#"]]
    private let letters: [String: String] = ["2": "ABC", "3": "DEF", "4": "GHI", "5": "JKL",
                                             "6": "MNO", "7": "PQRS", "8": "TUV", "9": "WXYZ", "0": "+"]

    var body: some View {
        AppScaffold(title: "Phone", subtitle: "Real calls on this phone") {
            ScrollView(.vertical, showsIndicators: false) {
                VStack(spacing: 16) {
                    numberCard
                    keypad
                    callButton

                    if store.isAuthorized {
                        ContactRows(contacts: contacts, title: "CONTACTS", symbol: "phone.fill",
                                    tint: Color(red: 0.16, green: 0.72, blue: 0.28)) { contact in
                            if let phone = contact.phoneNumbers.first {
                                call(phone.value.stringValue)
                            }
                        }
                    } else {
                        contactsHint
                    }
                }
                .padding(.horizontal, 20)
                .padding(.bottom, 40)
            }
            .onAppear { if store.isAuthorized { store.load() } }
        }
    }

    private var numberCard: some View {
        VStack(spacing: 4) {
            Text(number.isEmpty ? "Enter a number" : number)
                .font(.system(size: number.isEmpty ? 16 : 32,
                              weight: number.isEmpty ? .regular : .medium,
                              design: .rounded))
                .foregroundColor(number.isEmpty ? .secondary : .primary)
                .lineLimit(1)
                .minimumScaleFactor(0.5)
                .frame(maxWidth: .infinity)
                .frame(height: 46)

            if !number.isEmpty {
                Button("Delete") {
                    if !number.isEmpty { number.removeLast() }
                }
                .font(.system(size: 13, weight: .medium))
                .foregroundColor(.red)
            }
        }
        .padding(.vertical, 8)
    }

    private var keypad: some View {
        VStack(spacing: 12) {
            ForEach(rows.indices, id: \.self) { rowIndex in
                HStack(spacing: 14) {
                    ForEach(rows[rowIndex], id: \.self) { key in
                        Button {
                            number.append(key)
                            Haptics.selection(enabled: os.hapticsEnabled)
                        } label: {
                            VStack(spacing: 1) {
                                Text(key)
                                    .font(.system(size: 28, weight: .regular))
                                    .foregroundColor(.primary)
                                if let hint = letters[key] {
                                    Text(hint)
                                        .font(.system(size: 9, weight: .semibold))
                                        .foregroundColor(.secondary)
                                        .kerning(1)
                                }
                            }
                            .frame(maxWidth: .infinity)
                            .frame(height: 62)
                            .background(Circle().fill(Color(uiColor: .secondarySystemBackground)))
                        }
                        .buttonStyle(IconButtonStyle())
                    }
                }
            }
        }
    }

    private var callButton: some View {
        Button {
            call(number)
        } label: {
            Image(systemName: "phone.fill")
                .font(.system(size: 24, weight: .semibold))
                .foregroundColor(.white)
                .frame(width: 66, height: 66)
                .background(Circle().fill(Color(red: 0.16, green: 0.72, blue: 0.28)))
        }
        .buttonStyle(IconButtonStyle())
        .disabled(number.isEmpty)
        .opacity(number.isEmpty ? 0.4 : 1)
        .padding(.top, 2)
    }

    private var contactsHint: some View {
        Button {
            store.requestIfNeeded()
        } label: {
            HStack(spacing: 10) {
                Image(systemName: "person.crop.circle.badge.plus")
                    .font(.system(size: 20, weight: .medium))
                    .foregroundColor(.white)
                    .frame(width: 36, height: 36)
                    .background(Circle().fill(Color.blue))
                VStack(alignment: .leading, spacing: 1) {
                    Text("Show contacts here")
                        .font(.system(size: 14, weight: .semibold))
                        .foregroundColor(.primary)
                    Text("Tap to allow Contacts, then call with one tap.")
                        .font(.system(size: 11))
                        .foregroundColor(.secondary)
                }
                Spacer(minLength: 0)
            }
            .padding(12)
            .background(
                RoundedRectangle(cornerRadius: 16, style: .continuous)
                    .fill(Color(uiColor: .secondarySystemGroupedBackground))
            )
        }
        .buttonStyle(.plain)
    }

    private var contacts: [CNContact] {
        store.sections.flatMap { $0.contacts }.filter { !$0.phoneNumbers.isEmpty }
    }

    private func call(_ raw: String) {
        let digits = raw.filter { $0.isNumber || $0 == "+" }
        guard !digits.isEmpty, let url = URL(string: "tel://\(digits)") else { return }
        Haptics.impact(.medium, enabled: os.hapticsEnabled)
        UIApplication.shared.open(url)
    }
}

// MARK: - Shared contact list

/// A compact contact list used by Phone, Messages, Mail and FaceTime.
private struct ContactRows: View {
    let contacts: [CNContact]
    let title: String
    let symbol: String
    let tint: Color
    let onTap: (CNContact) -> Void

    var body: some View {
        VStack(alignment: .leading, spacing: 8) {
            Text(title)
                .font(.system(size: 12, weight: .semibold))
                .foregroundColor(.secondary)
                .padding(.top, 6)

            ForEach(contacts.prefix(15), id: \.identifier) { contact in
                Button {
                    onTap(contact)
                } label: {
                    HStack(spacing: 12) {
                        AvatarView(contact: contact, size: 38)
                        VStack(alignment: .leading, spacing: 1) {
                            Text(ContactsStore.displayName(for: contact))
                                .font(.system(size: 16, weight: .medium))
                                .foregroundColor(.primary)
                                .lineLimit(1)
                            Text(detail(for: contact))
                                .font(.system(size: 12))
                                .foregroundColor(.secondary)
                                .lineLimit(1)
                        }
                        Spacer()
                        Image(systemName: symbol)
                            .font(.system(size: 15, weight: .semibold))
                            .foregroundColor(tint)
                    }
                    .padding(.horizontal, 12)
                    .padding(.vertical, 9)
                    .background(
                        RoundedRectangle(cornerRadius: 16, style: .continuous)
                            .fill(Color(uiColor: .secondarySystemGroupedBackground))
                    )
                }
                .buttonStyle(.plain)
            }
        }
    }

    private func detail(for contact: CNContact) -> String {
        if let phone = contact.phoneNumbers.first { return phone.value.stringValue }
        if let email = contact.emailAddresses.first { return email.value as String }
        return ContactsStore.displayName(for: contact)
    }
}

// MARK: - Messages

/// Messages opens the real system SMS composer, so a message really leaves
/// the phone. NewOS never reads the message history.
struct MessagesAppView: View {
    @StateObject private var store = ContactsStore()
    @State private var composerOpen = false
    @State private var recipients: [String] = []

    var body: some View {
        AppScaffold(title: "Messages", subtitle: "Opens the real SMS composer") {
            ScrollView(.vertical, showsIndicators: false) {
                VStack(alignment: .leading, spacing: 14) {
                    Button {
                        recipients = []
                        composerOpen = true
                    } label: {
                        HStack(spacing: 8) {
                            Image(systemName: "square.and.pencil")
                                .font(.system(size: 16, weight: .semibold))
                            Text("New Message")
                                .font(.system(size: 16, weight: .semibold))
                        }
                        .foregroundColor(.white)
                        .frame(maxWidth: .infinity)
                        .frame(height: 48)
                        .background(
                            RoundedRectangle(cornerRadius: 14, style: .continuous)
                                .fill(Color(red: 0.16, green: 0.72, blue: 0.28))
                        )
                    }
                    .buttonStyle(IconButtonStyle())

                    Text("NewOS cannot read your messages. The system composer opens, so your text goes through iMessage or SMS as usual.")
                        .font(.system(size: 12))
                        .foregroundColor(.secondary)
                        .fixedSize(horizontal: false, vertical: true)

                    if store.isAuthorized {
                        ContactRows(contacts: contacts, title: "CONTACTS", symbol: "chevron.right",
                                    tint: Color(uiColor: .tertiaryLabel)) { contact in
                            if let phone = contact.phoneNumbers.first {
                                recipients = [phone.value.stringValue]
                                composerOpen = true
                            }
                        }
                    } else {
                        allowContacts
                    }
                }
                .padding(.horizontal, 20)
                .padding(.bottom, 40)
            }
            .onAppear { if store.isAuthorized { store.load() } }
            .sheet(isPresented: $composerOpen) {
                MessageComposer(recipients: recipients, isPresented: $composerOpen)
                    .ignoresSafeArea()
            }
        }
    }

    private var contacts: [CNContact] {
        store.sections.flatMap { $0.contacts }.filter { !$0.phoneNumbers.isEmpty }
    }

    private var allowContacts: some View {
        Button("Show contacts") { store.requestIfNeeded() }
            .font(.system(size: 14, weight: .semibold))
            .padding(.horizontal, 16)
            .padding(.vertical, 9)
            .foregroundColor(.white)
            .background(Capsule().fill(Color.blue))
    }
}

// MARK: - Mail

/// Mail opens the real system mail composer for the account on the phone.
struct MailAppView: View {
    @StateObject private var store = ContactsStore()
    @State private var composerOpen = false
    @State private var recipients: [String] = []

    var body: some View {
        AppScaffold(title: "Mail", subtitle: "Real e-mail, no reading") {
            ScrollView(.vertical, showsIndicators: false) {
                VStack(alignment: .leading, spacing: 14) {
                    if MFMailComposeViewController.canSendMail() {
                        Button {
                            recipients = []
                            composerOpen = true
                        } label: {
                            HStack(spacing: 8) {
                                Image(systemName: "square.and.pencil")
                                    .font(.system(size: 16, weight: .semibold))
                                Text("New Email")
                                    .font(.system(size: 16, weight: .semibold))
                            }
                            .foregroundColor(.white)
                            .frame(maxWidth: .infinity)
                            .frame(height: 48)
                            .background(
                                RoundedRectangle(cornerRadius: 14, style: .continuous)
                                    .fill(Color(red: 0.04, green: 0.42, blue: 0.96))
                            )
                        }
                        .buttonStyle(IconButtonStyle())
                    } else {
                        VStack(alignment: .leading, spacing: 6) {
                            Text("No mail account")
                                .font(.system(size: 16, weight: .semibold))
                            Text("The system reports no mail account on this phone. Add one in the real Mail app, then come back.")
                                .font(.system(size: 12))
                                .foregroundColor(.secondary)
                                .fixedSize(horizontal: false, vertical: true)
                        }
                        .padding(14)
                        .frame(maxWidth: .infinity, alignment: .leading)
                        .background(
                            RoundedRectangle(cornerRadius: 16, style: .continuous)
                                .fill(Color(uiColor: .secondarySystemGroupedBackground))
                        )
                    }

                    Text("NewOS cannot read your inbox. Mail opens the system composer, so your account and signature are the real ones.")
                        .font(.system(size: 12))
                        .foregroundColor(.secondary)
                        .fixedSize(horizontal: false, vertical: true)

                    if store.isAuthorized {
                        ContactRows(contacts: contacts, title: "CONTACT E-MAIL",
                                    symbol: "paperplane.fill",
                                    tint: Color(red: 0.04, green: 0.42, blue: 0.96)) { contact in
                            if let email = contact.emailAddresses.first {
                                recipients = [email.value as String]
                                if MFMailComposeViewController.canSendMail() {
                                    composerOpen = true
                                } else if let url = URL(string: "mailto:\(email.value)") {
                                    UIApplication.shared.open(url)
                                }
                            }
                        }
                    } else {
                        Button("Show contacts") { store.requestIfNeeded() }
                            .font(.system(size: 14, weight: .semibold))
                            .padding(.horizontal, 16)
                            .padding(.vertical, 9)
                            .foregroundColor(.white)
                            .background(Capsule().fill(Color.blue))
                    }
                }
                .padding(.horizontal, 20)
                .padding(.bottom, 40)
            }
            .onAppear { if store.isAuthorized { store.load() } }
            .sheet(isPresented: $composerOpen) {
                MailComposer(recipients: recipients, isPresented: $composerOpen)
                    .ignoresSafeArea()
            }
        }
    }

    private var contacts: [CNContact] {
        store.sections.flatMap { $0.contacts }.filter { !$0.emailAddresses.isEmpty }
    }
}

// MARK: - FaceTime

/// FaceTime links the phone's contacts to the real FaceTime app.
struct FaceTimeAppView: View {
    @EnvironmentObject private var os: NewOSState
    @StateObject private var store = ContactsStore()

    var body: some View {
        AppScaffold(title: "FaceTime", subtitle: "Starts a real FaceTime call") {
            ScrollView(.vertical, showsIndicators: false) {
                VStack(alignment: .leading, spacing: 14) {
                    Text("Pick a contact to open FaceTime with their number or Apple ID.")
                        .font(.system(size: 12))
                        .foregroundColor(.secondary)

                    if store.isAuthorized {
                        ContactRows(contacts: handles, title: "CONTACTS", symbol: "video.fill",
                                    tint: Color(red: 0.16, green: 0.72, blue: 0.30)) { contact in
                            if let phone = contact.phoneNumbers.first {
                                open(phone.value.stringValue)
                            } else if let email = contact.emailAddresses.first {
                                open(email.value as String)
                            }
                        }
                    } else {
                        Button("Show contacts") { store.requestIfNeeded() }
                            .font(.system(size: 14, weight: .semibold))
                            .padding(.horizontal, 16)
                            .padding(.vertical, 9)
                            .foregroundColor(.white)
                            .background(Capsule().fill(Color.green))
                    }
                }
                .padding(.horizontal, 20)
                .padding(.bottom, 40)
            }
            .onAppear { if store.isAuthorized { store.load() } }
        }
    }

    private var handles: [CNContact] {
        store.sections.flatMap { $0.contacts }
            .filter { !$0.phoneNumbers.isEmpty || !$0.emailAddresses.isEmpty }
    }

    private func open(_ handle: String) {
        let cleaned = handle.addingPercentEncoding(withAllowedCharacters: .urlHostAllowed) ?? handle
        guard let url = URL(string: "facetime://\(cleaned)") else { return }
        Haptics.impact(.light, enabled: os.hapticsEnabled)
        UIApplication.shared.open(url)
    }
}

// MARK: - Composers

/// The real system SMS composer.
struct MessageComposer: UIViewControllerRepresentable {
    let recipients: [String]
    @Binding var isPresented: Bool

    func makeCoordinator() -> Coordinator { Coordinator(isPresented: $isPresented) }

    func makeUIViewController(context: Context) -> MFMessageComposeViewController {
        let controller = MFMessageComposeViewController()
        controller.recipients = recipients
        controller.messageComposeDelegate = context.coordinator
        return controller
    }

    func updateUIViewController(_ uiViewController: MFMessageComposeViewController, context: Context) {}

    final class Coordinator: NSObject, MFMessageComposeViewControllerDelegate {
        let isPresented: Binding<Bool>
        init(isPresented: Binding<Bool>) { self.isPresented = isPresented }

        func messageComposeViewController(_ controller: MFMessageComposeViewController,
                                          didFinishWith result: MessageComposeResult) {
            isPresented.wrappedValue = false
        }
    }
}

/// The real system mail composer.
struct MailComposer: UIViewControllerRepresentable {
    let recipients: [String]
    @Binding var isPresented: Bool

    func makeCoordinator() -> Coordinator { Coordinator(isPresented: $isPresented) }

    func makeUIViewController(context: Context) -> MFMailComposeViewController {
        let controller = MFMailComposeViewController()
        controller.setToRecipients(recipients)
        controller.mailComposeDelegate = context.coordinator
        return controller
    }

    func updateUIViewController(_ uiViewController: MFMailComposeViewController, context: Context) {}

    final class Coordinator: NSObject, MFMailComposeViewControllerDelegate {
        let isPresented: Binding<Bool>
        init(isPresented: Binding<Bool>) { self.isPresented = isPresented }

        func mailComposeController(_ controller: MFMailComposeViewController,
                                   didFinishWith result: MFMailComposeResult,
                                   error: Error?) {
            isPresented.wrappedValue = false
        }
    }
}
