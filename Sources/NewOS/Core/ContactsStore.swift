import Foundation
import Contacts
import UIKit
import Combine

/// Real contacts from the phone, used by the Contacts app.
final class ContactsStore: ObservableObject {
    @Published var status: CNAuthorizationStatus = CNContactStore.authorizationStatus(for: .contacts)
    @Published var sections: [(letter: String, contacts: [CNContact])] = []
    @Published var total: Int = 0

    private let store = CNContactStore()

    var isAuthorized: Bool {
        if status == .authorized { return true }
        if #available(iOS 18.0, *) { return status == .limited }
        return false
    }

    var isDenied: Bool { status == .denied || status == .restricted }

    func requestIfNeeded() {
        if isAuthorized {
            load()
            return
        }
        guard status == .notDetermined else { return }
        store.requestAccess(for: .contacts) { [weak self] granted, _ in
            DispatchQueue.main.async {
                self?.status = CNContactStore.authorizationStatus(for: .contacts)
                if granted { self?.load() }
            }
        }
    }

    func load() {
        let keys: [CNKeyDescriptor] = [
            CNContactGivenNameKey as CNKeyDescriptor,
            CNContactFamilyNameKey as CNKeyDescriptor,
            CNContactOrganizationNameKey as CNKeyDescriptor,
            CNContactPhoneNumbersKey as CNKeyDescriptor,
            CNContactEmailAddressesKey as CNKeyDescriptor,
            CNContactImageDataAvailableKey as CNKeyDescriptor,
            CNContactThumbnailImageDataKey as CNKeyDescriptor
        ]
        let request = CNContactFetchRequest(keysToFetch: keys)
        request.sortOrder = .userDefault
        var contacts: [CNContact] = []
        do {
            try store.enumerateContacts(with: request) { contact, _ in
                contacts.append(contact)
            }
        } catch {
            return
        }
        total = contacts.count
        let sorted = contacts.sorted {
            sortKey(for: $0).localizedCaseInsensitiveCompare(sortKey(for: $1)) == .orderedAscending
        }
        var groups: [(String, [CNContact])] = []
        for contact in sorted {
            let letter = String(sortKey(for: contact).prefix(1)).uppercased()
            let section = letter.isEmpty ? "#" : letter
            if let index = groups.firstIndex(where: { $0.0 == section }) {
                groups[index].1.append(contact)
            } else {
                groups.append((section, [contact]))
            }
        }
        sections = groups.map { (letter: $0.0, contacts: $0.1) }
    }

    func sortKey(for contact: CNContact) -> String {
        let name = [contact.givenName, contact.familyName].filter { !$0.isEmpty }.joined(separator: " ")
        if name.isEmpty { return contact.organizationName.isEmpty ? "?" : contact.organizationName }
        return name
    }

    static func displayName(for contact: CNContact) -> String {
        let name = [contact.givenName, contact.familyName].filter { !$0.isEmpty }.joined(separator: " ")
        return name.isEmpty ? (contact.organizationName.isEmpty ? "No Name" : contact.organizationName) : name
    }
}
