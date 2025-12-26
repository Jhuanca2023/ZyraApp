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
    let createdAt: String?
    let status: String?
    let linkToken: String?
    let accounts: [FintocAccount]?
    
    enum CodingKeys: String, CodingKey {
        case id
        case institution
        case createdAt = "created_at"
        case status
        case linkToken = "link_token"
        case accounts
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
    let recipientAccount: FintocCounterparty?
    let senderAccount: FintocCounterparty?
    
    enum CodingKeys: String, CodingKey {
        case id, amount, currency, description, type, pending
        case postDate = "post_date"
        case transactionDate = "transaction_date"
        case recipientAccount = "recipient_account"
        case senderAccount = "sender_account"
    }
}

// MARK: - Fintoc Counterparty (Movement sender/recipient)
struct FintocCounterparty: Codable {
    let raw: String?
    let holderId: String?
    let number: String?
    let institution: FintocInstitution?
    let holderName: String?

    enum CodingKeys: String, CodingKey {
        case holderId = "holder_id"
        case number
        case institution
        case holderName = "holder_name"
    }

    init(raw: String? = nil, holderId: String? = nil, number: String? = nil, institution: FintocInstitution? = nil, holderName: String? = nil) {
        self.raw = raw
        self.holderId = holderId
        self.number = number
        self.institution = institution
        self.holderName = holderName
    }

    init(from decoder: Decoder) throws {
        let singleValue = try decoder.singleValueContainer()
        if let raw = try? singleValue.decode(String.self) {
            self.init(raw: raw)
            return
        }

        let container = try decoder.container(keyedBy: CodingKeys.self)
        let holderId = try container.decodeIfPresent(String.self, forKey: .holderId)
        let number = try container.decodeIfPresent(String.self, forKey: .number)
        let institution = try container.decodeIfPresent(FintocInstitution.self, forKey: .institution)
        let holderName = try container.decodeIfPresent(String.self, forKey: .holderName)
        self.init(raw: nil, holderId: holderId, number: number, institution: institution, holderName: holderName)
    }

    func encode(to encoder: Encoder) throws {
        if let raw {
            var container = encoder.singleValueContainer()
            try container.encode(raw)
            return
        }

        var container = encoder.container(keyedBy: CodingKeys.self)
        try container.encodeIfPresent(holderId, forKey: .holderId)
        try container.encodeIfPresent(number, forKey: .number)
        try container.encodeIfPresent(institution, forKey: .institution)
        try container.encodeIfPresent(holderName, forKey: .holderName)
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
enum FintocError: Error, LocalizedError, Equatable {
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
