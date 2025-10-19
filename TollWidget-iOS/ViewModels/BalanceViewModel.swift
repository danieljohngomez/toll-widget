import Foundation

@MainActor
class BalanceViewModel: ObservableObject {
    @Published var balance: Double?
    @Published var accountNumber: String?
    @Published var currency: String = "PHP"
    @Published var alias: String?
    @Published var isLoading: Bool = false
    @Published var errorMessage: String?
    @Published var lastUpdated: Date?

    private let service = BalanceService()
    private let cacheKey = "cachedBalance"

    func clearError() {
        errorMessage = nil
    }

    init() {
        loadCachedBalance()
    }

    func fetchBalance(serverURL: String) async {
        print("🔵 [BalanceViewModel] Starting fetchBalance from: \(serverURL)")
        isLoading = true
        errorMessage = nil

        do {
            print("🔵 [BalanceViewModel] Calling service.fetchBalance...")
            let response = try await service.fetchBalance(from: serverURL)
            print("✅ [BalanceViewModel] Success! Balance: \(response.balance)")

            balance = response.balance
            accountNumber = response.accountNumber
            currency = response.currency
            alias = response.alias
            lastUpdated = Date()

            // Cache the balance
            cacheBalance(response)

            // Save to shared storage for widget
            SharedBalanceStore.saveBalance(response.balance, accountNumber: response.accountNumber, currency: response.currency, alias: response.alias)

            // Clear any previous errors on success
            errorMessage = nil
            isLoading = false
            print("✅ [BalanceViewModel] fetchBalance completed successfully")
        } catch {
            isLoading = false
            let nsError = error as NSError
            print("❌ [BalanceViewModel] Error: \(error)")
            print("❌ [BalanceViewModel] Error code: \(nsError.code)")
            print("❌ [BalanceViewModel] Error domain: \(nsError.domain)")

            // Only show error if it's not a cancellation
            if nsError.code != NSURLErrorCancelled {
                errorMessage = error.localizedDescription
                print("❌ [BalanceViewModel] Setting error message: \(error.localizedDescription)")
            } else {
                print("⚠️ [BalanceViewModel] Request was cancelled, ignoring")
            }
        }
    }

    func refresh(serverURL: String) async {
        print("🔄 [BalanceViewModel] Refresh called")
        // Create a detached task that won't be cancelled by parent
        let task = Task.detached { @MainActor in
            await self.fetchBalance(serverURL: serverURL)
        }

        // Wait for completion (but the task itself won't be cancelled)
        await task.value
        print("🔄 [BalanceViewModel] Refresh completed")
    }

    private func cacheBalance(_ response: BalanceResponse) {
        let cached = CachedBalance(
            balance: response.balance,
            accountNumber: response.accountNumber,
            currency: response.currency,
            alias: response.alias,
            timestamp: Date()
        )

        if let encoded = try? JSONEncoder().encode(cached) {
            UserDefaults.standard.set(encoded, forKey: cacheKey)
        }
    }

    private func loadCachedBalance() {
        guard let data = UserDefaults.standard.data(forKey: cacheKey),
              let cached = try? JSONDecoder().decode(CachedBalance.self, from: data) else {
            return
        }

        balance = cached.balance
        accountNumber = cached.accountNumber
        currency = cached.currency
        alias = cached.alias
        lastUpdated = cached.timestamp
    }
}

struct CachedBalance: Codable {
    let balance: Double
    let accountNumber: String
    let currency: String
    let alias: String
    let timestamp: Date
}
