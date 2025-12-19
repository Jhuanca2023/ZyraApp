import Foundation

// MARK: - Fintoc Link Token Response
struct FintocLinkTokenResponse: Codable {
    let widgetToken: String
    
    enum CodingKeys: String, CodingKey {
        case widgetToken = "widget_token"
    }
}

// MARK: - Fintoc Link
struct FintocLink: Codable {
    let id: String
    let institution: FintocInstitution?
    let createdAt: String
    let status: String?
    
    enum CodingKeys: String, CodingKey {
        case id
        case institution
        case createdAt = "created_at"
        case status
    }
}

// MARK: - Fintoc Institution
struct FintocInstitution: Codable {
    let id: String
    let name: String
    let country: String
    let logo: String?
}

// MARK: - Fintoc Account
struct FintocAccount: Codable {
    let id: String
    let name: String
    let officialName: String?
    let number: String
    let type: String
    let currency: String
    let balance: FintocBalance
    let refreshedAt: String?
    
    enum CodingKeys: String, CodingKey {
        case id, name, number, type, currency, balance
        case officialName = "official_name"
        case refreshedAt = "refreshed_at"
    }
}

// MARK: - Fintoc Balance
struct FintocBalance: Codable {
    let available: Double?
    let current: Double?
    let limit: Double?
}

// MARK: - Fintoc Transaction
struct FintocTransaction: Codable {
    let id: String
    let amount: Double
    let currency: String
    let description: String
    let postDate: String?
    let transactionDate: String?
    let type: String
    let pending: Bool?
    let recipientAccount: String?
    let senderAccount: String?
    
    enum CodingKeys: String, CodingKey {
        case id, amount, currency, description, type, pending
        case postDate = "post_date"
        case transactionDate = "transaction_date"
        case recipientAccount = "recipient_account"
        case senderAccount = "sender_account"
    }
}

// MARK: - Fintoc Accounts Response
struct FintocAccountsResponse: Codable {
    let accounts: [FintocAccount]
}

// MARK: - Fintoc Transactions Response
struct FintocTransactionsResponse: Codable {
    let transactions: [FintocTransaction]
}

// MARK: - Fintoc Error
enum FintocError: Error, LocalizedError {
    case invalidCredentials
    case invalidToken
    case linkNotFound
    case accountNotFound
    case networkError(String)
    case decodingError(String)
    case unknownError(String)
    
    var errorDescription: String? {
        switch self {
        case .invalidCredentials:
            return "Credenciales de Fintoc inválidas"
        case .invalidToken:
            return "Token de Fintoc inválido"
        case .linkNotFound:
            return "Link no encontrado"
        case .accountNotFound:
            return "Cuenta no encontrada"
        case .networkError(let message):
            return "Error de red: \(message)"
        case .decodingError(let message):
            return "Error al procesar datos: \(message)"
        case .unknownError(let message):
            return "Error desconocido: \(message)"
        }
    }
}
