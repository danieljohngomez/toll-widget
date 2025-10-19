import Foundation

struct BalanceResponse: Codable {
    let balance: Double
    let accountNumber: String
    let currency: String
    let alias: String

    enum CodingKeys: String, CodingKey {
        case balance
        case accountNumber = "account_number"
        case currency
        case alias
    }
}
