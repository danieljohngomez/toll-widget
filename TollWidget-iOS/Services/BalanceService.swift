import Foundation

enum NetworkError: Error, LocalizedError {
    case invalidURL
    case networkFailure(Error)
    case invalidResponse
    case decodingError(Error)
    case serverError(String)

    var errorDescription: String? {
        switch self {
        case .invalidURL:
            return "Invalid server URL"
        case .networkFailure(let error):
            return "Network error: \(error.localizedDescription)"
        case .invalidResponse:
            return "Invalid response from server"
        case .decodingError(let error):
            return "Failed to decode response: \(error.localizedDescription)"
        case .serverError(let message):
            return "Server error: \(message)"
        }
    }
}

class BalanceService {
    func fetchBalance(from serverURL: String) async throws -> BalanceResponse {
        print("🌐 [BalanceService] Starting request to: \(serverURL)/balance")

        guard let url = URL(string: "\(serverURL)/balance") else {
            print("❌ [BalanceService] Invalid URL: \(serverURL)/balance")
            throw NetworkError.invalidURL
        }

        print("🌐 [BalanceService] URL is valid, making request...")

        do {
            let (data, response) = try await URLSession.shared.data(from: url)
            print("🌐 [BalanceService] Received response, data size: \(data.count) bytes")

            guard let httpResponse = response as? HTTPURLResponse else {
                print("❌ [BalanceService] Not an HTTP response")
                throw NetworkError.invalidResponse
            }

            print("🌐 [BalanceService] HTTP Status: \(httpResponse.statusCode)")

            guard httpResponse.statusCode == 200 else {
                if let errorResponse = try? JSONDecoder().decode([String: String].self, from: data),
                   let errorMessage = errorResponse["error"] {
                    print("❌ [BalanceService] Server error: \(errorMessage)")
                    throw NetworkError.serverError(errorMessage)
                }
                print("❌ [BalanceService] HTTP error: \(httpResponse.statusCode)")
                throw NetworkError.serverError("HTTP \(httpResponse.statusCode)")
            }

            do {
                let balanceResponse = try JSONDecoder().decode(BalanceResponse.self, from: data)
                print("✅ [BalanceService] Successfully decoded balance: \(balanceResponse.balance)")
                return balanceResponse
            } catch {
                print("❌ [BalanceService] Decoding error: \(error)")
                if let dataString = String(data: data, encoding: .utf8) {
                    print("❌ [BalanceService] Response data: \(dataString)")
                }
                throw NetworkError.decodingError(error)
            }
        } catch {
            print("❌ [BalanceService] Network error: \(error)")
            throw error
        }
    }
}
