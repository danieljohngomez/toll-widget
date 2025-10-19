import SwiftUI
import WidgetKit

struct BalanceView: View {
    @StateObject private var viewModel = BalanceViewModel()
    @EnvironmentObject var settings: AppSettings
    @State private var showingSettings = false
    @State private var currentTime = Date()

    var body: some View {
        NavigationView {
            ZStack {
                if viewModel.isLoading && viewModel.balance == nil {
                    LoadingView()
                } else {
                    ScrollView {
                        VStack(spacing: 20) {
                            if let balance = viewModel.balance {
                                balanceCard(balance: balance)
                            } else {
                                emptyStateView
                            }

                            if let errorMessage = viewModel.errorMessage {
                                errorView(message: errorMessage)
                            }

                            accountInfoView
                            lastUpdatedView
                        }
                        .padding()
                    }
                    .refreshable {
                        print("🔄 [BalanceView] Pull-to-refresh triggered")
                        await viewModel.refresh(serverURL: settings.serverURL)
                        print("🔄 [BalanceView] Pull-to-refresh completed")

                        // Reload widget after successful refresh
                        WidgetCenter.shared.reloadAllTimelines()
                    }
                }
            }
            .navigationTitle("RFID Balance")
            .toolbar {
                ToolbarItem(placement: .navigationBarTrailing) {
                    Button(action: {
                        showingSettings = true
                    }) {
                        Image(systemName: "gearshape")
                    }
                }
            }
            .sheet(isPresented: $showingSettings) {
                SettingsView()
            }
            .task {
                if viewModel.balance == nil {
                    await viewModel.fetchBalance(serverURL: settings.serverURL)
                }
            }
            .onReceive(NotificationCenter.default.publisher(for: UIApplication.willEnterForegroundNotification)) { _ in
                Task {
                    await viewModel.refresh(serverURL: settings.serverURL)
                }
            }
            .onReceive(Timer.publish(every: 60, on: .main, in: .common).autoconnect()) { _ in
                currentTime = Date()
            }
            .onReceive(NotificationCenter.default.publisher(for: .widgetRefreshRequested)) { _ in
                print("🔗 [BalanceView] Widget refresh notification received")
                Task {
                    await viewModel.refresh(serverURL: settings.serverURL)
                    WidgetCenter.shared.reloadAllTimelines()
                }
            }
        }
    }

    private func balanceCard(balance: Double) -> some View {
        VStack(spacing: 8) {
            Text("Current Balance")
                .font(.headline)
                .foregroundColor(.secondary)

            HStack(alignment: .firstTextBaseline, spacing: 4) {
                Text(viewModel.currency)
                    .font(.title2)
                    .foregroundColor(.secondary)

                Text(String(format: "%.2f", balance))
                    .font(.system(size: 56, weight: .bold, design: .rounded))
                    .foregroundColor(.primary)
            }

            // Display alias
            if let alias = viewModel.alias, !alias.isEmpty {
                Text(alias)
                    .font(.title3)
                    .fontWeight(.semibold)
                    .foregroundColor(.primary)
                    .padding(.top, 4)
            }

            if viewModel.isLoading {
                ProgressView()
                    .padding(.top, 8)
            }
        }
        .frame(maxWidth: .infinity)
        .padding(.vertical, 40)
        .background(
            RoundedRectangle(cornerRadius: 20)
                .fill(Color(.systemBackground))
                .shadow(color: .black.opacity(0.1), radius: 10, x: 0, y: 5)
        )
    }

    private var emptyStateView: some View {
        VStack(spacing: 16) {
            Image(systemName: "creditcard")
                .font(.system(size: 60))
                .foregroundColor(.gray)

            Text("No Balance Data")
                .font(.title2)
                .fontWeight(.semibold)

            Text("Pull down to refresh")
                .font(.body)
                .foregroundColor(.secondary)
        }
        .padding(.top, 60)
    }

    private func errorView(message: String) -> some View {
        HStack {
            Image(systemName: "exclamationmark.triangle.fill")
                .foregroundColor(.orange)

            Text(message)
                .font(.footnote)
                .foregroundColor(.secondary)

            Spacer()

            Button(action: {
                viewModel.clearError()
            }) {
                Image(systemName: "xmark.circle.fill")
                    .foregroundColor(.secondary)
            }
        }
        .padding()
        .frame(maxWidth: .infinity)
        .background(
            RoundedRectangle(cornerRadius: 10)
                .fill(Color.orange.opacity(0.1))
        )
    }

    private var accountInfoView: some View {
        Group {
            if let accountNumber = viewModel.accountNumber {
                HStack {
                    Text("Account:")
                        .foregroundColor(.secondary)
                    Spacer()
                    Text(accountNumber)
                        .fontWeight(.semibold)
                }
                .font(.body)
                .padding()
                .background(
                    RoundedRectangle(cornerRadius: 10)
                        .fill(Color(.secondarySystemBackground))
                )
            }
        }
    }

    private var lastUpdatedView: some View {
        Group {
            if let lastUpdated = viewModel.lastUpdated {
                let _ = currentTime // Force view update when currentTime changes
                Text("Last updated: \(lastUpdated, style: .relative) ago")
                    .font(.caption)
                    .foregroundColor(.secondary)
                    .padding(.top, 8)
            }
        }
    }
}

#Preview {
    BalanceView()
        .environmentObject(AppSettings())
}
