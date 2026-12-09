import SwiftUI
import Combine
import UIKit
import Contacts
import UIKit

/// The real contacts from the phone, in an iOS style indexed list.
struct ContactsAppView: View {
    @EnvironmentObject private var os: NewOSState
    @StateObject private var store = ContactsStore()

    @State private var query = ""
    @State private var selected: CNContact?

    private var filtered: [(letter: String, contacts: [CNContact])] {
        guard !query.isEmpty else { return store.sections }
        return store.sections.compactMap { section in
            let matches = section.contacts.filter {
                ContactsStore.displayName(for: $0).localizedCaseInsensitiveContains(query)
            }
            return matches.isEmpty ? nil : (letter: section.letter, contacts: matches)
        }
    }

    var body: some View {
        AppScaffold(title: "Contacts") {
            ZStack {
                if store.isAuthorized {
                    list
                } else if store.isDenied {
                    PermissionNotice(
                        symbol: "person.crop.circle.badge.questionmark",
                        title: "Allow Access to Contacts",
                        message: "NewOS shows your contacts in its Contacts app. You can change this later in Settings.",
                        isDenied: true
                    ) {}
                } else {
                    PermissionNotice(
                        symbol: "person.crop.circle",
                        title: "Contacts",
                        message: "NewOS shows your contacts in its Contacts app. Your contacts stay on this phone.",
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

    private var list: some View {
        ScrollView {
            LazyVStack(spacing: 0, pinnedViews: [.sectionHeaders]) {
                searchField

                ForEach(filtered, id: \.letter) { section in
                    Section {
                        ForEach(section.contacts, id: \.identifier) { contact in
                            Button {
                                withAnimation(NewOSTheme.panel) { selected = contact }
                            } label: {
                                row(contact)
                            }
                            .buttonStyle(.plain)
                        }
                    } header: {
                        HStack {
                            Text(section.letter)
                                .font(.system(size: 13, weight: .semibold))
                                .foregroundColor(.secondary)
                            Spacer()
                        }
                        .padding(.horizontal, 20)
                        .padding(.vertical, 5)
                        .background(Color(uiColor: UIColor.systemGroupedBackground))
                    }
                }

                if store.total == 0 && !query.isEmpty {
                    Text("No Results")
                        .font(.system(size: 15))
                        .foregroundColor(.secondary)
                        .padding(.top, 40)
                }
            }
            .padding(.bottom, 40)
        }
        .overlay {
            if let contact = selected {
                ContactDetailView(contact: contact) {
                    withAnimation(NewOSTheme.panel) { selected = nil }
                }
            }
        }
    }

    private var searchField: some View {
        HStack(spacing: 6) {
            Image(systemName: "magnifyingglass")
                .font(.system(size: 15, weight: .semibold))
                .foregroundColor(.secondary)
            TextField("Search", text: $query)
                .font(.system(size: 16))
                .textInputAutocapitalization(.never)
                .disableAutocorrection(true)
            if !query.isEmpty {
                Button(action: { query = "" }) {
                    Image(systemName: "xmark.circle.fill")
                        .foregroundColor(.secondary)
                }
            }
        }
        .padding(.horizontal, 10)
        .frame(height: 36)
        .background(
            RoundedRectangle(cornerRadius: 10, style: .continuous)
                .fill(Color(uiColor: UIColor.tertiarySystemFill))
        )
        .padding(.horizontal, 16)
        .padding(.vertical, 8)
    }

    private func row(_ contact: CNContact) -> some View {
        HStack(spacing: 12) {
            AvatarView(contact: contact, size: 38)
            Text(ContactsStore.displayName(for: contact))
                .font(.system(size: 17))
                .foregroundColor(.primary)
            Spacer()
        }
        .padding(.horizontal, 20)
        .padding(.vertical, 9)
        .contentShape(Rectangle())
        .overlay(alignment: .bottom) {
            Rectangle()
                .fill(Color.primary.opacity(0.06))
                .frame(height: 0.5)
                .padding(.leading, 70)
        }
    }
}

// MARK: - Avatar

struct AvatarView: View {
    let contact: CNContact
    var size: CGFloat = 40

    private var initials: String {
        let given = contact.givenName.first.map(String.init) ?? ""
        let family = contact.familyName.first.map(String.init) ?? ""
        let text = given + family
        return text.isEmpty ? "?" : text.uppercased()
    }

    var body: some View {
        ZStack {
            Circle()
                .fill(
                    LinearGradient(colors: [Color(white: 0.68), Color(white: 0.52)],
                                   startPoint: .top, endPoint: .bottom)
                )
            Text(initials)
                .font(.system(size: size * 0.38, weight: .semibold))
                .foregroundColor(.white)
        }
        .frame(width: size, height: size)
    }
}

// MARK: - Detail

private struct ContactDetailView: View {
    let contact: CNContact
    var onClose: () -> Void

    var body: some View {
        ZStack {
            Color(uiColor: UIColor.systemBackground).ignoresSafeArea()

            ScrollView {
                VStack(spacing: 10) {
                    AvatarView(contact: contact, size: 84)
                        .padding(.top, 30)

                    Text(ContactsStore.displayName(for: contact))
                        .font(.system(size: 26, weight: .semibold))
                        .multilineTextAlignment(.center)

                    if !contact.organizationName.isEmpty &&
                        !ContactsStore.displayName(for: contact).contains(contact.organizationName) {
                        Text(contact.organizationName)
                            .font(.system(size: 14))
                            .foregroundColor(.secondary)
                    }

                    HStack(spacing: 10) {
                        ForEach(contact.phoneNumbers.prefix(2), id: \.identifier) { phone in
                            if let url = URL(string: "tel://\(phone.value.stringValue.filter { $0.isNumber })") {
                                Button {
                                    UIApplication.shared.open(url)
                                } label: {
                                    VStack(spacing: 4) {
                                        Image(systemName: "phone.fill").font(.system(size: 16))
                                        Text("Call").font(.system(size: 11, weight: .medium))
                                    }
                                    .foregroundColor(.blue)
                                    .frame(width: 68, height: 52)
                                    .background(
                                        RoundedRectangle(cornerRadius: 14, style: .continuous)
                                            .fill(Color.blue.opacity(0.10))
                                    )
                                }
                            }
                        }
                        if let email = contact.emailAddresses.first,
                           let url = URL(string: "mailto:\(email.value)") {
                            Button {
                                UIApplication.shared.open(url)
                            } label: {
                                VStack(spacing: 4) {
                                    Image(systemName: "envelope.fill").font(.system(size: 16))
                                    Text("Mail").font(.system(size: 11, weight: .medium))
                                }
                                .foregroundColor(.blue)
                                .frame(width: 68, height: 52)
                                .background(
                                    RoundedRectangle(cornerRadius: 14, style: .continuous)
                                        .fill(Color.blue.opacity(0.10))
                                )
                            }
                        }
                    }
                    .padding(.top, 6)

                    VStack(spacing: 0) {
                        ForEach(contact.phoneNumbers, id: \.identifier) { phone in
                            detailRow(title: label(for: phone.label),
                                      value: phone.value.stringValue,
                                      symbol: "phone.fill")
                        }
                        ForEach(contact.emailAddresses, id: \.identifier) { email in
                            detailRow(title: label(for: email.label),
                                      value: email.value as String,
                                      symbol: "envelope.fill")
                        }
                    }
                    .background(
                        RoundedRectangle(cornerRadius: 12, style: .continuous)
                            .fill(Color(uiColor: UIColor.secondarySystemBackground))
                    )
                    .padding(.top, 18)
                    .padding(.horizontal, 16)
                }
                .padding(.bottom, 40)
            }

            VStack {
                HStack {
                    Button(action: onClose) {
                        HStack(spacing: 2) {
                            Image(systemName: "chevron.left").font(.system(size: 16, weight: .semibold))
                            Text("Contacts").font(.system(size: 16))
                        }
                        .foregroundColor(.blue)
                    }
                    Spacer()
                }
                .padding(.horizontal, 16)
                .padding(.top, 58)
                Spacer()
            }
        }
    }

    private func label(for label: String?) -> String {
        guard let label = label else { return "Details" }
        return label.replacingOccurrences(of: "_$!<", with: "")
            .replacingOccurrences(of: ">!$_", with: "")
            .capitalized
    }

    private func detailRow(title: String, value: String, symbol: String) -> some View {
        HStack(alignment: .top, spacing: 10) {
            Image(systemName: symbol)
                .font(.system(size: 13))
                .foregroundColor(.blue)
                .frame(width: 18)
            VStack(alignment: .leading, spacing: 1) {
                Text(title)
                    .font(.system(size: 11))
                    .foregroundColor(.secondary)
                Text(value)
                    .font(.system(size: 16))
                    .foregroundColor(.primary)
            }
            Spacer()
        }
        .padding(.horizontal, 14)
        .padding(.vertical, 9)
        .overlay(alignment: .bottom) {
            Rectangle().fill(Color.primary.opacity(0.06)).frame(height: 0.5).padding(.leading, 42)
        }
    }
}
