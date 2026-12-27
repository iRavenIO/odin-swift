import Foundation
import os
import Security

/// Where the session of the user is kept between two starts of the app. `KeychainStore` is the one to use.
///
/// A store that cannot answer throws. It never says that there is nothing when it cannot know, because then the user
/// would be signed out for a locked device.
public protocol TokenStore: AnyObject, Sendable {
    /// What is kept under this name, or nil when there is nothing.
    func read(_ name: String) throws -> Secret?
    /// Keeps the value in place of the one before.
    func write(_ value: Secret, as name: String) throws
    /// Removes what is kept. Nothing there is no failure.
    func remove(_ name: String) throws
}

/// The Keychain: readable only while the device is unlocked, on this device alone, and never synced.
///
/// On macOS this is the data protection keychain. An app may use it when it has a keychain access group, which its
/// provisioning profile grants. A Developer ID alone is not enough: such an app gives the client a `TokenStore` of its own.
public final class KeychainStore: TokenStore, Hidden {
    /// The store of this app.
    public static let shared = KeychainStore(calls: .system)

    /// The functions of the system, so that a test can look at what they are given.
    struct Calls: Sendable {
        var add: @Sendable (CFDictionary) -> OSStatus
        var update: @Sendable (CFDictionary, CFDictionary) -> OSStatus
        var copy: @Sendable (CFDictionary) -> (OSStatus, Data?)
        var delete: @Sendable (CFDictionary) -> OSStatus

        static let system = Calls(
            add: { SecItemAdd($0, nil) },
            update: { SecItemUpdate($0, $1) },
            copy: { query in
                var found: CFTypeRef?
                let status = SecItemCopyMatching(query, &found)
                return (status, found as? Data)
            },
            delete: { SecItemDelete($0) })
    }

    private let calls: Calls

    init(calls: Calls) { self.calls = calls }

    private func item(_ name: String) -> [CFString: Any] {
        [kSecClass: kSecClassGenericPassword, kSecAttrService: "odin", kSecAttrAccount: name,
         kSecAttrSynchronizable: false, kSecUseDataProtectionKeychain: true]
    }

    private func check(_ status: OSStatus) throws {
        if status == errSecMissingEntitlement {
            throw OdinError(reason: .storeUnavailable, message: "This app may not use the Keychain: it has no keychain access group. "
                + "Sign it with one, or give the client another tokenStore")
        }
        guard status == errSecSuccess else {
            throw OdinError(reason: .storeUnavailable, message: "The Keychain answered with the status \(status)")
        }
    }

    /// Reads from the Keychain.
    public func read(_ name: String) throws -> Secret? {
        let query = item(name).merging([kSecReturnData: true, kSecMatchLimit: kSecMatchLimitOne]) { $1 }
        let (status, data) = calls.copy(query as CFDictionary)
        if status == errSecItemNotFound { return nil }
        try check(status)
        return data.map { Secret(String(decoding: $0, as: UTF8.self)) }
    }

    /// Writes to the Keychain.
    public func write(_ value: Secret, as name: String) throws {
        let new: [CFString: Any] = [kSecValueData: Data(value.reveal().utf8),
                                    kSecAttrAccessible: kSecAttrAccessibleWhenUnlockedThisDeviceOnly]
        let status = calls.update(item(name) as CFDictionary, new as CFDictionary)
        guard status == errSecItemNotFound else { return try check(status) }
        try check(calls.add(item(name).merging(new) { $1 } as CFDictionary))
    }

    /// Removes from the Keychain.
    public func remove(_ name: String) throws {
        let status = calls.delete(item(name) as CFDictionary)
        if status != errSecItemNotFound { try check(status) }
    }
}

/// Keeps the session until the program ends. For tests and previews.
public final class MemoryStore: TokenStore, Hidden {
    private let values = OSAllocatedUnfairLock(initialState: [String: Secret]())

    /// An empty store.
    public init() {}
    /// Reads from memory.
    public func read(_ name: String) -> Secret? { values.withLock { $0[name] } }
    /// Writes to memory.
    public func write(_ value: Secret, as name: String) { values.withLock { $0[name] = value } }
    /// Removes from memory.
    public func remove(_ name: String) { values.withLock { $0[name] = nil } }
}
