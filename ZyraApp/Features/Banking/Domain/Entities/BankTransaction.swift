import Foundation

// MARK: - Transaction Type
enum TransactionType: String, Codable {
    case inflow = "INFLOW"
    case outflow = "OUTFLOW"
}

// MARK: - Transaction Status
enum TransactionStatus: String, Codable {
    case pending = "PENDING"
    case processed = "PROCESSED"
    case uncategorized = "UNCATEGORIZED"
}

// MARK: - Merchant Data
struct MerchantData: Codable, Equatable {
    let merchantName: String
    let logo: String?
    let website: String?
    
    enum CodingKeys: String, CodingKey {
        case merchantName = "merchant_name"
        case logo
        case website
    }
}

// MARK: - Bank Transaction Entity
struct BankTransaction: Identifiable, Codable, Equatable {
    let id: String
    let accountId: String
    let amount: Double
    let description: String
    let merchant: MerchantData?
    let internalIdentification: String?
    let collectedAt: Date?
    let transactedAt: Date?
    let localCurrencyAmount: Double?
    let type: TransactionType
    let status: TransactionStatus
    let category: String?
    let subcategory: String?
    let categoryId: String?
    let valueDate: Date
    let accountingDate: Date
    let createdAt: Date
    let balance: Double?
    let currency: String
    let reference: String?
    let observations: String?
    
    // Computed properties
    var isExpense: Bool {
        type == .outflow
    }
    
    var isIncome: Bool {
        type == .inflow
    }
    
    var displayAmount: Double {
        type == .outflow ? -abs(amount) : abs(amount)
    }
    
    var needsCategorization: Bool {
        status == .uncategorized || category == nil
    }
    
    // MARK: - CodingKeys
    enum CodingKeys: String, CodingKey {
        case id
        case accountId = "account"
        case amount
        case description
        case internalIdentification = "internal_identification"
        case collectedAt = "collected_at"
        case transactedAt = "transacted_at"
        case localCurrencyAmount = "local_currency_amount"
        case merchant
        case type
        case status
        case category
        case subcategory
        case categoryId = "category_id"
        case valueDate = "value_date"
        case accountingDate = "accounting_date"
        case createdAt = "created_at"
        case balance
        case currency
        case reference
        case observations
    }
}

// MARK: - Mock Data Extension
extension BankTransaction {
    static var mockTransactions: [BankTransaction] {
        [
            BankTransaction(
                id: "trx_001",
                accountId: "acc_001",
                amount: 45.50,
                description: "UBER *VIAJE",

                merchant: MerchantData(merchantName: "Uber", logo: nil, website: nil),
                internalIdentification: "INT-TRX-001",
                collectedAt: Date(),
                transactedAt: Date(),
                localCurrencyAmount: 45.50,
                type: .outflow,
                status: .processed,
                category: "Transporte",
                subcategory: "Taxis & Rideshares",
                categoryId: "cat_transport",
                valueDate: Date().addingTimeInterval(-86400 * 2),
                accountingDate: Date().addingTimeInterval(-86400 * 2),
                createdAt: Date().addingTimeInterval(-86400 * 2),
                balance: 5420.50,
                currency: "PEN",
                reference: "REF001",
                observations: nil
            ),
            BankTransaction(
                id: "trx_002",
                accountId: "acc_001",
                amount: 156.80,
                description: "TOTTUS SAN ISIDRO",
                merchant: MerchantData(merchantName: "Tottus", logo: nil, website: "https://tottus.com"),
                internalIdentification: "INT-TRX-002",
                collectedAt: Date(),
                transactedAt: Date(),
                localCurrencyAmount: 156.80,
                type: .outflow,
                status: .processed,
                category: "Supermercado",
                subcategory: "Groceries",
                categoryId: "cat_groceries",
                valueDate: Date().addingTimeInterval(-86400 * 3),
                accountingDate: Date().addingTimeInterval(-86400 * 3),
                createdAt: Date().addingTimeInterval(-86400 * 3),
                balance: 5465.00,
                currency: "PEN",
                reference: "REF002",
                observations: nil
            ),
            BankTransaction(
                id: "trx_003",
                accountId: "acc_001",
                amount: 2500.00,
                description: "DEPOSITO TRANSFERENCIA",
                merchant: nil,
                internalIdentification: "INT-TRX-003",
                collectedAt: Date(),
                transactedAt: Date(),
                localCurrencyAmount: nil,
                type: .inflow,
                status: .processed,
                category: "Ingreso",
                subcategory: "Salary",
                categoryId: "cat_income",
                valueDate: Date().addingTimeInterval(-86400 * 5),
                accountingDate: Date().addingTimeInterval(-86400 * 5),
                createdAt: Date().addingTimeInterval(-86400 * 5),
                balance: 2965.00,
                currency: "PEN",
                reference: "REF003",
                observations: "Pago de salario"
            ),
            BankTransaction(
                id: "trx_004",
                accountId: "acc_002",
                amount: 89.90,
                description: "NETFLIX.COM",
                merchant: MerchantData(merchantName: "Netflix", logo: nil, website: "https://netflix.com"),
                internalIdentification: "INT-TRX-004",
                collectedAt: Date(),
                transactedAt: Date(),
                localCurrencyAmount: 89.90,
                type: .outflow,
                status: .processed,
                category: "Entretenimiento",
                subcategory: "Streaming",
                categoryId: "cat_entertainment",
                valueDate: Date().addingTimeInterval(-86400 * 1),
                accountingDate: Date().addingTimeInterval(-86400 * 1),
                createdAt: Date().addingTimeInterval(-86400 * 1),
                balance: -1250.00,
                currency: "PEN",
                reference: "REF004",
                observations: nil
            ),
            BankTransaction(
                id: "trx_005",
                accountId: "acc_003",
                amount: 320.00,
                description: "COMPRA POS - RESTAURANTE",
                merchant: nil,
                internalIdentification: "INT-TRX-005",
                collectedAt: Date(),
                transactedAt: Date(),
                localCurrencyAmount: 320.00,
                type: .outflow,
                status: .uncategorized,
                category: nil,
                subcategory: nil,
                categoryId: nil,
                valueDate: Date().addingTimeInterval(-86400 * 1),
                accountingDate: Date(),
                createdAt: Date(),
                balance: 12580.75,
                currency: "PEN",
                reference: "REF005",
                observations: nil
            )
        ]
    }
}
