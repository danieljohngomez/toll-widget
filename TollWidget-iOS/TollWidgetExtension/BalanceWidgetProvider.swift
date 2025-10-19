import WidgetKit
import SwiftUI

/// Timeline entry for the balance widget
struct BalanceEntry: TimelineEntry {
    let date: Date
    let balance: Double?
    let accountNumber: String?
    let currency: String
    let alias: String?
    let lastUpdated: Date?
}

/// Timeline provider for the balance widget
struct BalanceWidgetProvider: TimelineProvider {
    func placeholder(in context: Context) -> BalanceEntry {
        BalanceEntry(
            date: Date(),
            balance: 1281.00,
            accountNumber: "2647654",
            currency: "PHP",
            alias: "civic",
            lastUpdated: Date()
        )
    }

    func getSnapshot(in context: Context, completion: @escaping (BalanceEntry) -> ()) {
        let entry = createEntry()
        completion(entry)
    }

    func getTimeline(in context: Context, completion: @escaping (Timeline<BalanceEntry>) -> ()) {
        // Create entry from shared storage
        let entry = createEntry()

        // Refresh timeline every 15 minutes
        let nextUpdate = Calendar.current.date(byAdding: .minute, value: 15, to: Date())!
        let timeline = Timeline(entries: [entry], policy: .after(nextUpdate))

        completion(timeline)
    }

    private func createEntry() -> BalanceEntry {
        return BalanceEntry(
            date: Date(),
            balance: SharedBalanceStore.getBalance(),
            accountNumber: SharedBalanceStore.getAccountNumber(),
            currency: SharedBalanceStore.getCurrency() ?? "PHP",
            alias: SharedBalanceStore.getAlias(),
            lastUpdated: SharedBalanceStore.getLastUpdated()
        )
    }
}
