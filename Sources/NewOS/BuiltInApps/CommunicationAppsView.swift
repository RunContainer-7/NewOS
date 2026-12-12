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
    @State private var showContactsHint = true

    private let keys: [(String, String)] = [
        ("1", ""), ("2", "ABC"), ("3", "DEF"),
        ("4", "GHI"), ("5", "JKL"), ("6", "MNO"),
        ("7", "PQRS"), ("8", "TUV"), ("9", "WXYZ"),
        ("*", ""), ("0", "+"), ("#", "")
    ]

    var body: some View {
        AppScaffold(title: "Phone", subtitle: "Real calls on this phone") {
            ScrollView(.vertical, showsIndicators: false) {
                VStack(spacing: 16) {
                    numberCard
                    keypad
                    callButton

                    if store.isAuthorized && !allContacts.isEmpty {
                        contactsSection
                    } else if showContactsHint {
                        contactsHint
                    }
                }
                .padding(.horizontal, 20)
                .padding(.bottom, 40)
            }
            .onAppear {
                if store.isAuthorized { store.load() }
            }
        }
    }

    private var numberCard: some View {
        VStack(spacing: 4) {
            Text(number.isEmpty ? "Enter a number" : number)
                .font(.system(size: number.isEmpty ? 16 : 32, weight: number.isEmpty ? .regular : .medium, design: .rounded))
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
        LazyVGrid(columns: Array(repeating: GridItem(.flexible(), spacing: 14), count: 3), spacing: 12) {
            ForEach(keys.indices, id: \.self) { index in
                let key = keys[index]
                Button {
                    number.append(key.0)
                    Haptics.selection(enabled: os.hapticsEnabled)
                } label: {
                    VStack(spacing: 1) {
                        Text(key.0)
                            .font(.system(size: 28, weight: .regular))
                            .foregroundColor(.primary)
                        if !key.1.isEmpty {
                            Text(key.1)
                                .font(.system(size: 9, weight: .semibold))
                                .foregroundColor(.secondary)
                                .kerning(1)
                        }
                    }
                    .frame(maxWidth: .infinity)
                    .frame(height: 62)
                    .background(
                        Circle()
                            .fill(Color(uiColor: .secondarySystemBackground))
                    )
                }
                .buttonStyle(IconButtonStyle())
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
                .opacity(number.isEmpty ? 0.4 : 1)
        }
        .buttonStyle(IconButtonStyle())
        .disabled(number.isEmpty)
        .padding(.top, 2)
    }

    private var contactsSection: some View {
        VStack(alignment: .leading, spacing: 8) {
            Text("CONTACTS")
                .font(.system(size: 12, weight: .semibold))
                .foregroundColor(.secondary)
                .padding(.top, 8)

            ForEach(allContacts.prefix(12), id: \.identifier) { contact in
                Button {
                    if let phone = contact.phoneNumbers.first {
                        call(phone.value.stringValue)
                    }
                } label: {
                    HStack(spacing: 12) {
                        AvatarView(contact: contact, size: 38)
                        VStack(alignment: .leading, spacing: 1) {
                            Text(ContactsStore.displayName(for: contact))
                                .font(.system(size: 16, weight: .medium))
                                .foregroundColor(.primary)
                                .lineLimit(1)
                            if let phone = contact.phoneNumbers.first {
                                Text(phone.value.stringValue)
                                    .font(.system(size: 12))
                                    .foregroundColor(.secondary)
                            }
                        }
                        Spacer()
                        Image(systemName: "phone.fill")
                            .font(.system(size: 15, weight: .semibold))
                            .foregroundColor(Color(red: 0.16, green: 0.72, blue: 0.28))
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

    private var contactsHint: some View {
        Button {
            showContactsHint = false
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
                        .lineLimit(2)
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

    private var allContacts: [CNContact] {
        store.sections.flatMap { $0.contacts }
    }

    private func call(_ raw: String) {
        let digits = raw.filter { $0.isNumber || $0 == "+" }
        guard !digits.isEmpty, let url = URL(string: "tel://\(digits)") else { return }
        Haptics.impact(.medium, enabled: os.hapticsEnabled)
        UIApplication.shared.open(url)
    }
}

// MARK: - Messages

/// Messages shows the phone's contacts and opens the real system SMS
/// composer, so a message really leaves the phone.
struct MessagesAppView: View {
    @EnvironmentObject private var os: NewOSState
    @StateObject private var store = ContactsStore()

    @State private var composerOpen = false
    @State private var recipients: [String] = []

    var body: some View {
        AppScaffold(title: "Messages", subtitle: "Opens the real SMS composer") {
            ScrollView(.vertical, showsIndicators: false) {
                VStack(alignment: .leading, spacing: 16) {
                    newMessageButton
                    hintCard

                    if store.isAuthorized {
                        contactList
                    } else if store.isDenied {
                        PermissionNotice(symbol: "message.fill",
                                         title: "Allow Access to Contacts",
                                         message: "NewOS shows your contacts in Messages. You can change this later in Settings.",
                                         isDenied: true) {}
                            .frame(height: 240)
                    } else {
                        PermissionNotice(symbol: "person.crop.circle",
                                         title: "Contacts",
                                         message: "NewOS shows your contacts in Messages. Your contacts stay on this phone.",
                                         buttonTitle: "Continue") {
                            store.requestIfNeeded()
                        }
                        .frame(height: 260)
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

    private var newMessageButton: some View {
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
    }

    private var hintCard: some View {
        HStack(alignment: .top, spacing: 10) {
            Image(systemName: "info.circle.fill")
                .foregroundColor(.blue)
            Text("NewOS cannot read your messages. It opens the system composer, so your text and photos go through iMessage or SMS as usual.")
                .font(.system(size: 12))
                .foregroundColor(.secondary)
                .fixedSize(horizontal: false, vertical: true)
        }
        .padding(12)
        .background(
            RoundedRectangle(cornerRadius: 14, style: .continuous)
                .fill(Color(uiColor: .secondarySystemGroupedBackground))
        )
    }

    private var contactList: some View {
        VStack(alignment: .leading, spacing: 8) {
            Text("CONTACTS")
                .font(.system(size: 12, weight: .semibold))
                .foregroundColor(.secondary)

            ForEach(allContacts.prefix(20), id: \.identifier) { contact in
                Button {
                    if let phone = contact.phoneNumbers.first {
                        recipients = [phone.value.stringValue]
                        composerOpen = true
                    }
                } label: {
                    HStack(spacing: 12) {
                        AvatarView(contact: contact, size: 38)
                        VStack(alignment: .leading, spacing: 1) {
                            Text(ContactsStore.displayName(for: contact))
                                .font(.system(size: 16, weight: .medium))
                                .foregroundColor(.primary)
                                .lineLimit(1)
                            if let phone = contact.phoneNumbers.first {
                                Text(phone.value.stringValue)
                                    .font(.system(size: 12))
                                    .foregroundColor(.secondary)
                            }
                        }
                        Spacer()
                        Image(systemName: "chevron.right")
                            .font(.system(size: 12, weight: .semibold))
                            .foregroundColor(Color(uiColor: .tertiaryLabel))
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

    private var allContacts: [CNContact] {
        store.sections.flatMap { $0.contacts }.filter { !$0.phoneNumbers.isEmpty }
    }
}

// MARK: - Mail

/// Mail opens the real system mail composer for the account on the phone.
struct MailAppView: View {
    @EnvironmentObject private var os: NewOSState
    @StateObject private var store = ContactsStore()

    @State private var composerOpen = false
    @State private var recipients: [String] = []

    var body: some View {
        AppScaffold(title: "Mail", subtitle: "Real e-mail, no reading") {
            ScrollView(.vertical, showsIndicators: false) {
                VStack(alignment: .leading, spacing: 16) {
                    if MFMailComposeViewController.canSendMail() {
                        composeButton
                    } else {
                        NoMailAccountCard()
                    }

                    hintCard

                    if store.isAuthorized {
                        emailList
                    } else {
                        PermissionNotice(symbol: "person.crop.circle",
                                         title: "Contacts",
                                         message: "NewOS shows your contacts in Mail. Your contacts stay on this phone.",
                                         buttonTitle: "Continue") {
                            store.requestIfNeeded()
                        }
                        .frame(height: 250)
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

    private var composeButton: some View {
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
    }

    private var hintCard: some View {
        HStack(alignment: .top, spacing: 10) {
            Image(systemName: "info.circle.fill")
                .foregroundColor(.blue)
            Text("NewOS cannot read your inbox. Mail opens the system composer, so your account and signature are the real ones.")
                .font(.system(size: 12))
                .foregroundColor(.secondary)
                .fixedSize(horizontal: false, vertical: true)
        }
        .padding(12)
        .background(
            RoundedRectangle(cornerRadius: 14, style: .continuous)
                .fill(Color(uiColor: .secondarySystemGroupedBackground))
        )
    }

    private var emailList: some View {
        VStack(alignment: .leading, spacing: 8) {
            Text("CONTACT E-MAIL")
                .font(.system(size: 12, weight: .semibold))
                .foregroundColor(.secondary)

            ForEach(emailContacts.prefix(15), id: \.identifier) { contact in
                Button {
                    if let email = contact.emailAddresses.first {
                        recipients = [email.value as String]
                        if MFMailComposeViewController.canSendMail() {
                            composerOpen = true
                        } else if let url = URL(string: "mailto:\(email.value)") {
                            UIApplication.shared.open(url)
                        }
                    }
                } label: {
                    HStack(spacing: 12) {
                        AvatarView(contact: contact, size: 38)
                        VStack(alignment: .leading, spacing: 1) {
                            Text(ContactsStore.displayName(for: contact))
                                .font(.system(size: 16, weight: .medium))
                                .foregroundColor(.primary)
                                .lineLimit(1)
                            if let email = contact.emailAddresses.first {
                                Text(email.value as String)
                                    .font(.system(size: 12))
                                    .foregroundColor(.secondary)
                                    .lineLimit(1)
                            }
                        }
                        Spacer()
                        Image(systemName: "paperplane.fill")
                            .font(.system(size: 14, weight: .semibold))
                            .foregroundColor(Color(red: 0.04, green: 0.42, blue: 0.96))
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

    private var emailContacts: [CNContact] {
        store.sections.flatMap { $0.contacts }.filter { !$0.emailAddresses.isEmpty }
    }
}

/// Shown when the system reports no mail account, so Mail does not pretend.
struct NoMailAccountCard: View {
    var body: some View {
        VStack(alignment: .leading, spacing: 8) {
            HStack(spacing: 9) {
                Image(systemName: "envelope.badge")
                    .font(.system(size: 18, weight: .semibold))
                    .foregroundColor(.blue)
                Text("No mail account")
                    .font(.system(size: 16, weight: .semibold))
            }
            Text("The system says no mail account is set up on this phone. Add one in the real Mail app, then come back.")
                .font(.system(size: 12))
                .foregroundColor(.secondary)
                .fixedSize(horizontal: false, vertical: true)
            Button {
                if let url = URL(string: "mailto:") { UIApplication.shared.open(url) }
            } label: {
                Text("Open the system Mail app")
                    .font(.system(size: 13, weight: .semibold))
                    .foregroundColor(.white)
                    .padding(.horizontal, 14)
                    .padding(.vertical, 8)
                    .background(Capsule().fill(Color.blue))
            }
            .padding(.top, 2)
        }
        .padding(14)
        .frame(maxWidth: .infinity, alignment: .leading)
        .background(
            RoundedRectangle(cornerRadius: 16, style: .continuous)
                .fill(Color(uiColor: .secondarySystemGroupedBackground))
        )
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
                    HStack(alignment: .top, spacing: 10) {
                        Image(systemName: "info.circle.fill")
                            .foregroundColor(.green)
                        Text("Pick a contact to open FaceTime with their number or Apple ID.")
                            .font(.system(size: 12))
                            .foregroundColor(.secondary)
                            .fixedSize(horizontal: false, vertical: true)
                    }
                    .padding(12)
                    .background(
                        RoundedRectangle(cornerRadius: 14, style: .continuous)
                            .fill(Color(uiColor: .secondarySystemGroupedBackground))
                    )

                    if store.isAuthorized {
                        contactList
                    } else {
                        PermissionNotice(symbol: "video.fill",
                                         title: "Contacts",
                                         message: "NewOS shows your contacts in FaceTime. Your contacts stay on this phone.",
                                         buttonTitle: "Continue") {
                            store.requestIfNeeded()
                        }
                        .frame(height: 260)
                    }
                }
                .padding(.horizontal, 20)
                .padding(.bottom, 40)
            }
            .onAppear { if store.isAuthorized { store.load() } }
        }
    }

    private var contactList: some View {
        VStack(alignment: .leading, spacing: 8) {
            Text("CONTACTS")
                .font(.system(size: 12, weight: .semibold))
                .foregroundColor(.secondary)

            ForEach(handles.prefix(20)) { entry in
                Button {
                    open(entry.handle)
                } label: {
                    HStack(spacing: 12) {
                        AvatarView(contact: entry.contact, size: 38)
                        VStack(alignment: .leading, spacing: 1) {
                            Text(ContactsStore.displayName(for: entry.contact))
                                .font(.system(size: 16, weight: .medium))
                                .foregroundColor(.primary)
                                .lineLimit(1)
                            Text(entry.handle)
                                .font(.system(size: 12))
                                .foregroundColor(.secondary)
                                .lineLimit(1)
                        }
                        Spacer()
                        Image(systemName: "video.fill")
                            .font(.system(size: 15, weight: .semibold))
                            .foregroundColor(Color(red: 0.16, green: 0.72, blue: 0.30))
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

    private struct FaceTimeHandle: Identifiable {
        let id: String
        let contact: CNContact
        let handle: String
    }

    private var handles: [FaceTimeHandle] {
        var result: [FaceTimeHandle] = []
        for contact in store.sections.flatMap({ $0.contacts }) {
            if let phone = contact.phoneNumbers.first {
                let handle = phone.value.stringValue
                result.append(FaceTimeHandle(id: contact.identifier, contact: contact, handle: handle))
            } else if let email = contact.emailAddresses.first {
                let handle = email.value as String
                result.append(FaceTimeHandle(id: contact.identifier, contact: contact, handle: handle))
            }
        }
        return result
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
