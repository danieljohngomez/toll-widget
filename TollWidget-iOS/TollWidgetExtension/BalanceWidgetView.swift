import WidgetKit
import SwiftUI

/// Widget view for displaying balance
struct BalanceWidgetView: View {
    let entry: BalanceEntry
    @Environment(\.widgetFamily) var family
    @Environment(\.colorScheme) var colorScheme

    var body: some View {
        VStack(alignment: .leading, spacing: spacing) {
                // Header
                if !isCarPlayWidget {
                    HStack(spacing: 4) {
                        Image(systemName: "car.fill")
                            .font(.system(size: headerIconSize))
                            .foregroundColor(textColor)

                        if family == .systemSmall {
                            Text("Autosweep")
                                .font(.system(size: headerTextSize, weight: .semibold))
                                .foregroundColor(textColor)
                                .lineLimit(1)
                        } else {
                            Text("Autosweep RFID")
                                .font(.system(size: headerTextSize, weight: .semibold))
                                .foregroundColor(textColor)
                                .lineLimit(1)
                        }

                        Spacer()
                    }
                }

                Spacer(minLength: 0)

                // Balance display
                if let balance = entry.balance {
                    VStack(alignment: isCarPlayWidget ? .center : .leading, spacing: 4) {
                        // Balance amount
                        Text(String(format: "%.2f", balance))
                            .font(.system(size: balanceSize, weight: .bold, design: .rounded))
                            .foregroundColor(primaryTextColor)
                            .minimumScaleFactor(0.6)
                            .lineLimit(1)

                        // Alias (show below balance)
                        if let alias = entry.alias, !alias.isEmpty {
                            Text(alias)
                                .font(.system(size: aliasSize, weight: .semibold))
                                .foregroundColor(primaryTextColor)
                        }

                        // Account number (only in medium and not CarPlay)
                        if !isCarPlayWidget, family != .systemSmall, let accountNumber = entry.accountNumber {
                            Text("Account: \(accountNumber)")
                                .font(.system(size: accountSize))
                                .foregroundColor(secondaryTextColor)
                                .padding(.top, 2)
                        }
                    }
                    .frame(maxWidth: .infinity, alignment: isCarPlayWidget ? .center : .leading)
                } else {
                    // No data state
                    VStack(alignment: isCarPlayWidget ? .center : .leading, spacing: 4) {
                        Text("No Data")
                            .font(.system(size: family == .systemSmall ? 20 : 24, weight: .bold))
                            .foregroundColor(primaryTextColor)

                        Text("Open app to refresh")
                            .font(.system(size: labelSize))
                            .foregroundColor(secondaryTextColor)
                    }
                    .frame(maxWidth: .infinity, alignment: isCarPlayWidget ? .center : .leading)
                }

                Spacer(minLength: 0)

                // Last updated indicator (hide on CarPlay)
                if !isCarPlayWidget {
                    if let lastUpdated = entry.lastUpdated {
                        HStack(spacing: 3) {
                            Image(systemName: "clock.fill")
                                .font(.system(size: timestampIconSize))
                            Text(timeAgoString(from: lastUpdated))
                                .font(.system(size: timestampSize, weight: .medium))
                        }
                        .foregroundColor(secondaryTextColor)
                    } else {
                        HStack(spacing: 3) {
                            Image(systemName: "arrow.clockwise")
                                .font(.system(size: timestampIconSize))
                            Text("Tap to refresh")
                                .font(.system(size: timestampSize, weight: .medium))
                        }
                        .foregroundColor(secondaryTextColor)
                    }
                }
            }
            .padding(padding)
            .applyWidgetBackground(backgroundColor: backgroundColor)
    }

    // CarPlay detection
    private var isCarPlayWidget: Bool {
        if #available(iOS 14.0, *) {
            return family == .accessoryCircular || family == .accessoryRectangular || family == .accessoryInline
        }
        return false
    }

    // Color schemes
    private var backgroundColor: Color {
        if isCarPlayWidget {
            return .black
        }
        // Adapt to system appearance
        return colorScheme == .dark ? Color(white: 0.15) : .white
    }

    private var textColor: Color {
        if isCarPlayWidget {
            return .white
        }
        return colorScheme == .dark ? Color(white: 0.6) : .secondary
    }

    private var primaryTextColor: Color {
        if isCarPlayWidget {
            return .white
        }
        return colorScheme == .dark ? .white : .primary
    }

    private var secondaryTextColor: Color {
        if isCarPlayWidget {
            return Color.white.opacity(0.7)
        }
        return colorScheme == .dark ? Color(white: 0.6) : .secondary
    }

    // Responsive sizing based on widget family
    private var padding: CGFloat {
        if isCarPlayWidget {
            return 8
        }
        return family == .systemSmall ? 12 : 16
    }

    private var spacing: CGFloat {
        if isCarPlayWidget {
            return 2
        }
        return family == .systemSmall ? 4 : 6
    }

    private var headerIconSize: CGFloat {
        family == .systemSmall ? 11 : 14
    }

    private var headerTextSize: CGFloat {
        family == .systemSmall ? 11 : 13
    }

    private var currencySize: CGFloat {
        family == .systemSmall ? 11 : 16
    }

    private var currencyBadgeSize: CGFloat {
        family == .systemSmall ? 9 : 12
    }

    private var balanceSize: CGFloat {
        if isCarPlayWidget {
            return family == .accessoryCircular ? 24 : 32
        }
        return family == .systemSmall ? 36 : 42
    }

    private var aliasSize: CGFloat {
        if isCarPlayWidget {
            return family == .accessoryCircular ? 11 : 13
        }
        return family == .systemSmall ? 13 : 15
    }

    private var labelSize: CGFloat {
        family == .systemSmall ? 12 : 13
    }

    private var accountSize: CGFloat {
        family == .systemSmall ? 10 : 11
    }

    private var timestampIconSize: CGFloat {
        family == .systemSmall ? 8 : 10
    }

    private var timestampSize: CGFloat {
        family == .systemSmall ? 9 : 11
    }

    /// Convert date to "X min ago" format
    private func timeAgoString(from date: Date) -> String {
        let seconds = Int(Date().timeIntervalSince(date))

        if seconds < 60 {
            return "Just now"
        } else if seconds < 3600 {
            let minutes = seconds / 60
            return "\(minutes)m ago"
        } else if seconds < 86400 {
            let hours = seconds / 3600
            return "\(hours)h ago"
        } else {
            let days = seconds / 86400
            return "\(days)d ago"
        }
    }
}

// Preview
struct BalanceWidgetView_Previews: PreviewProvider {
    static var previews: some View {
        let sampleEntry = BalanceEntry(
            date: Date(),
            balance: 1281.00,
            accountNumber: "2647654",
            currency: "PHP",
            alias: "civic",
            lastUpdated: Date().addingTimeInterval(-60)
        )

        Group {
            // Home Screen Widgets
            BalanceWidgetView(entry: sampleEntry)
                .previewContext(WidgetPreviewContext(family: .systemSmall))
                .previewDisplayName("Home - Small")

            BalanceWidgetView(entry: sampleEntry)
                .previewContext(WidgetPreviewContext(family: .systemMedium))
                .previewDisplayName("Home - Medium")

            // CarPlay/Lock Screen Accessory Widgets
            if #available(iOS 16.0, *) {
                BalanceWidgetView(entry: sampleEntry)
                    .previewContext(WidgetPreviewContext(family: .accessoryCircular))
                    .previewDisplayName("CarPlay - Circular")

                BalanceWidgetView(entry: sampleEntry)
                    .previewContext(WidgetPreviewContext(family: .accessoryRectangular))
                    .previewDisplayName("CarPlay - Rectangular")

                BalanceWidgetView(entry: sampleEntry)
                    .previewContext(WidgetPreviewContext(family: .accessoryInline))
                    .previewDisplayName("CarPlay - Inline")
            }
        }
    }
}

// Extension to handle widget background for iOS 17+
extension View {
    @ViewBuilder
    func applyWidgetBackground(backgroundColor: Color) -> some View {
        if #available(iOS 17.0, *) {
            // iOS 17+ uses containerBackground API
            self.containerBackground(for: .widget) {
                backgroundColor
            }
        } else {
            // iOS 16 and earlier use ZStack background
            ZStack {
                backgroundColor
                self
            }
        }
    }
}
