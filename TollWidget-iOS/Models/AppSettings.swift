import Foundation

class AppSettings: ObservableObject {
    @Published var serverURL: String {
        didSet {
            UserDefaults.standard.set(serverURL, forKey: "serverURL")
        }
    }

    init() {
        self.serverURL = UserDefaults.standard.string(forKey: "serverURL") ?? "http://localhost:8080"
    }

    func resetToDefault() {
        serverURL = "http://localhost:8080"
    }
}
