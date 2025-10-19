import SwiftUI
import WidgetKit

struct SettingsView: View {
    @EnvironmentObject var settings: AppSettings
    @Environment(\.dismiss) var dismiss
    @State private var editedURL: String = ""
    @State private var showResetAlert = false
    @State private var widgetReloaded = false

    var body: some View {
        NavigationView {
            Form {
                Section {
                    TextField("Server URL", text: $editedURL)
                        .textInputAutocapitalization(.never)
                        .autocorrectionDisabled()
                        .keyboardType(.URL)

                    Text("Example: http://192.168.1.100:8080")
                        .font(.caption)
                        .foregroundColor(.secondary)
                } header: {
                    Text("API Server")
                } footer: {
                    Text("Enter the URL where your toll widget server is running. Use localhost for simulator or your computer's IP address for physical device.")
                }

                Section {
                    Button("Reset to Default") {
                        showResetAlert = true
                    }
                    .foregroundColor(.orange)
                }

                Section {
                    Button(action: {
                        print("🔄 [Settings] Manually reloading widget timeline")
                        WidgetCenter.shared.reloadAllTimelines()
                        widgetReloaded = true

                        // Reset the indicator after 2 seconds
                        DispatchQueue.main.asyncAfter(deadline: .now() + 2) {
                            widgetReloaded = false
                        }
                    }) {
                        HStack {
                            Text("Reload Widget")
                            Spacer()
                            if widgetReloaded {
                                Image(systemName: "checkmark.circle.fill")
                                    .foregroundColor(.green)
                            }
                        }
                    }
                } header: {
                    Text("Widget")
                } footer: {
                    Text("Force refresh the Home Screen widget to show latest changes")
                }

                Section {
                    VStack(alignment: .leading, spacing: 8) {
                        Text("About")
                            .font(.headline)

                        Text("TollWidget Client")
                            .font(.subheadline)
                            .foregroundColor(.secondary)

                        Text("Connects to toll-widget server for AutoSweep RFID balance")
                            .font(.caption)
                            .foregroundColor(.secondary)
                    }
                }
            }
            .navigationTitle("Settings")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .navigationBarLeading) {
                    Button("Cancel") {
                        dismiss()
                    }
                }

                ToolbarItem(placement: .navigationBarTrailing) {
                    Button("Save") {
                        settings.serverURL = editedURL
                        dismiss()
                    }
                    .fontWeight(.semibold)
                    .disabled(editedURL.isEmpty || !isValidURL(editedURL))
                }
            }
            .alert("Reset Settings", isPresented: $showResetAlert) {
                Button("Reset", role: .destructive) {
                    settings.resetToDefault()
                    editedURL = settings.serverURL
                }
                Button("Cancel", role: .cancel) {}
            } message: {
                Text("This will reset the server URL to http://localhost:8080")
            }
            .onAppear {
                editedURL = settings.serverURL
            }
        }
    }

    private func isValidURL(_ string: String) -> Bool {
        guard let url = URL(string: string) else { return false }
        return url.scheme == "http" || url.scheme == "https"
    }
}

#Preview {
    SettingsView()
        .environmentObject(AppSettings())
}
