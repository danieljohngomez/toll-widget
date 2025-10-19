import SwiftUI
import WidgetKit

@main
struct TollWidgetApp: App {
    @StateObject private var settings = AppSettings()

    var body: some Scene {
        WindowGroup {
            ContentView()
                .environmentObject(settings)
                .onOpenURL { url in
                    handleDeepLink(url)
                }
        }
    }

    /// Handle deep link from widget tap
    private func handleDeepLink(_ url: URL) {
        print("🔗 [App] Deep link received: \(url)")

        // Handle widget refresh deep link
        if url.scheme == "tollwidget", url.host == "refresh" {
            print("🔗 [App] Widget tap detected - triggering refresh via notification")
            // Post notification to trigger refresh in BalanceView
            NotificationCenter.default.post(name: .widgetRefreshRequested, object: nil)

            // Reload widget timeline
            WidgetCenter.shared.reloadAllTimelines()
        }
    }
}

// Custom notification name for widget refresh
extension Notification.Name {
    static let widgetRefreshRequested = Notification.Name("widgetRefreshRequested")
}
