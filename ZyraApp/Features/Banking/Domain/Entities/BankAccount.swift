import Foundation

// MARK: - Account Type
enum AccountType: String, Codable {
    case checking = "checking"
    case savings = "savings"
    case credit = "credit_card"
    case loan = "loan"
    case pension = "pension"
    case other = "other"
}

// MARK: - Account Category
enum AccountCategory: String, Codable {
    case asset = "ASSET"
    case liability = "LIABILITY"
}

// MARK: - Bank Account Entity
struct BankAccount: Identifiable, Codable, Equatable {
    let id: String
    let linkId: String
    let institution: String
    let institutionName: String
    let name: String
    let number: String
    let accountType: AccountType
    let accountCategory: AccountCategory
    let balance: Balance
    let currency: String
    let lastUpdate: Date
    let publicIdentificationName: String?
    let publicIdentificationValue: String?
    let agency: String?
    let checkDigit: String?
    let internalIdentification: String?
    let collectedAt: Date?
    let createdAt: Date?
    
    // MARK: - Balance
    struct Balance: Codable, Equatable {
        let current: Double
        let available: Double
        let limit: Double?
    }
    
    // Computed properties
    var displayBalance: Double {
        balance.available
    }
    
    var displayNumber: String {
        guard number.count >= 4 else { return number }
        return "****\(number.suffix(4))"
    }
    
    var isCredit: Bool {
        accountType == .credit
    }
    
    // MARK: - CodingKeys
    enum CodingKeys: String, CodingKey {
        case id
        case linkId = "link"
        case institution
        case institutionName = "institution_name"
        case name
        case number
        case accountType = "type"
        case accountCategory = "category"
        case balance
        case currency
        case lastUpdate = "last_accessed_at"
        case publicIdentificationName = "public_identification_name"
        case publicIdentificationValue = "public_identification_value"
        case agency
        case checkDigit = "check_digit"
        case internalIdentification = "internal_identification"
        case collectedAt = "collected_at"
        case createdAt = "created_at"
    }
}

// MARK: - Mock Data Extension
extension BankAccount {
    static var mockAccounts: [BankAccount] {
        [
            BankAccount(
                id: "acc_001",
                linkId: "link_bcp_001",
                institution: "bcp_pe",
                institutionName: "Banco de Crédito del Perú",
                name: "Cuenta de Ahorros",
                number: "1234567890123456",
                accountType: .savings,
                accountCategory: .asset,
                balance: Balance(current: 5420.50, available: 5420.50, limit: nil),
                currency: "PEN",
                lastUpdate: Date(),
                publicIdentificationName: "Número de cuenta",
                publicIdentificationValue: "1234567890123456",
                agency: "1234",
                checkDigit: "5",
                internalIdentification: "INT-001",
                collectedAt: Date(),
                createdAt: Date()
            ),
            BankAccount(
                id: "acc_002",
                linkId: "link_bcp_001",
                institution: "bcp_pe",
                institutionName: "Banco de Crédito del Perú",
                name: "Tarjeta de Crédito Visa",
                number: "4532123456789012",
                accountType: .credit,
                accountCategory: .liability,
                balance: Balance(current: -1250.00, available: 3750.00, limit: 5000.00),
                currency: "PEN",
                lastUpdate: Date(),
                publicIdentificationName: "Número de tarjeta",
                publicIdentificationValue: "4532************9012",
                agency: nil,
                checkDigit: nil,
                internalIdentification: "INT-002",
                collectedAt: Date(),
                createdAt: Date()
            ),
            BankAccount(
                id: "acc_003",
                linkId: "link_interbank_001",
                institution: "interbank_pe",
                institutionName: "Interbank",
                name: "Cuenta Corriente",
                number: "9876543210987654",
                accountType: .checking,
                accountCategory: .asset,
                balance: Balance(current: 12580.75, available: 12580.75, limit: nil),
                currency: "PEN",
                lastUpdate: Date(),
                publicIdentificationName: "Número de cuenta",
                publicIdentificationValue: "9876543210987654",
                agency: "5678",
                checkDigit: "9",
                internalIdentification: "INT-003",
                collectedAt: Date(),
                createdAt: Date()
            )
        ]
    }
}
