import WidgetKit
import SwiftUI

/// Main widget configuration
@main
struct TollBalanceWidget: Widget {
    let kind: String = "TollBalanceWidget"

    var body: some WidgetConfiguration {
        StaticConfiguration(kind: kind, provider: BalanceWidgetProvider()) { entry in
            BalanceWidgetView(entry: entry)
                .widgetURL(URL(string: "tollwidget://refresh")) // Deep link for tap action
        }
        .configurationDisplayName("RFID Balance")
        .description("View your AutoSweep RFID balance at a glance. Tap to refresh.")
        .supportedFamilies(supportedFamilies)
    }

    private var supportedFamilies: [WidgetFamily] {
        if #available(iOS 16.0, *) {
            // iOS 16+ supports CarPlay accessory widgets
            return [
                .systemSmall,
                .systemMedium,
                .accessoryCircular,
                .accessoryRectangular,
                .accessoryInline
            ]
        } else {
            // Earlier iOS versions only support home screen widgets
            return [.systemSmall, .systemMedium]
        }
    }
}
