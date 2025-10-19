import Foundation

/// Shared data store for balance information between app and widget
/// Uses UserDefaults with App Group to share data
class SharedBalanceStore {
    // App Group identifier - must match what's configured in Xcode Capabilities
    // Format: group.[your-main-bundle-id].shared
    static let appGroupIdentifier = "group.dev.danieljohngomez.TollWidget.shared"

    private static var sharedDefaults: UserDefaults? {
        return UserDefaults(suiteName: appGroupIdentifier)
    }

    private static let balanceKey = "shared_balance"
    private static let accountNumberKey = "shared_account_number"
    private static let currencyKey = "shared_currency"
    private static let aliasKey = "shared_alias"
    private static let lastUpdatedKey = "shared_last_updated"

    /// Save balance data to shared storage
    static func saveBalance(_ balance: Double, accountNumber: String, currency: String, alias: String) {
        sharedDefaults?.set(balance, forKey: balanceKey)
        sharedDefaults?.set(accountNumber, forKey: accountNumberKey)
        sharedDefaults?.set(currency, forKey: currencyKey)
        sharedDefaults?.set(alias, forKey: aliasKey)
        sharedDefaults?.set(Date(), forKey: lastUpdatedKey)
        print("📦 [SharedBalanceStore] Saved balance: \(balance) \(currency) (\(alias))")
    }

    /// Get balance from shared storage
    static func getBalance() -> Double? {
        return sharedDefaults?.double(forKey: balanceKey)
    }

    /// Get account number from shared storage
    static func getAccountNumber() -> String? {
        return sharedDefaults?.string(forKey: accountNumberKey)
    }

    /// Get currency from shared storage
    static func getCurrency() -> String? {
        return sharedDefaults?.string(forKey: currencyKey) ?? "PHP"
    }

    /// Get alias from shared storage
    static func getAlias() -> String? {
        return sharedDefaults?.string(forKey: aliasKey)
    }

    /// Get last updated timestamp from shared storage
    static func getLastUpdated() -> Date? {
        return sharedDefaults?.object(forKey: lastUpdatedKey) as? Date
    }

    /// Check if we have balance data
    static func hasBalanceData() -> Bool {
        guard let balance = getBalance() else { return false }
        return balance > 0
    }
}
