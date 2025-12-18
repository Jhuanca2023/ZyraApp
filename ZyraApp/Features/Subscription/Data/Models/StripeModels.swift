import Foundation

// MARK: - Stripe Customer
struct StripeCustomer: Codable {
    let id: String
    let email: String?
    let name: String?
    let created: Int
}

// MARK: - Stripe Subscription
struct StripeSubscription: Codable {
    let id: String
    let customer: String
    let status: String
    let currentPeriodStart: Int
    let currentPeriodEnd: Int
    let cancelAtPeriodEnd: Bool
    let items: StripeSubscriptionItems
    
    enum CodingKeys: String, CodingKey {
        case id
        case customer
        case status
        case currentPeriodStart = "current_period_start"
        case currentPeriodEnd = "current_period_end"
        case cancelAtPeriodEnd = "cancel_at_period_end"
        case items
    }
}

struct StripeSubscriptionItems: Codable {
    let data: [StripeSubscriptionItem]
}

struct StripeSubscriptionItem: Codable {
    let id: String
    let price: StripePrice
}

// MARK: - Stripe Price
struct StripePrice: Codable {
    let id: String
    let product: String
    let unitAmount: Int?
    let currency: String
    let recurring: StripePriceRecurring?
    
    enum CodingKeys: String, CodingKey {
        case id
        case product
        case unitAmount = "unit_amount"
        case currency
        case recurring
    }
}

struct StripePriceRecurring: Codable {
    let interval: String
    let intervalCount: Int
    
    enum CodingKeys: String, CodingKey {
        case interval
        case intervalCount = "interval_count"
    }
}

// MARK: - Stripe Payment Intent
struct StripePaymentIntent: Codable {
    let id: String
    let amount: Int
    let currency: String
    let status: String
    let clientSecret: String?
    
    enum CodingKeys: String, CodingKey {
        case id
        case amount
        case currency
        case status
        case clientSecret = "client_secret"
    }
}

// MARK: - Stripe Error
struct StripeError: Codable {
    let error: StripeErrorDetail
}

struct StripeErrorDetail: Codable {
    let type: String
    let message: String
    let code: String?
}

// MARK: - Custom Error Type
enum StripeAPIError: LocalizedError {
    case networkError(String)
    case decodingError(String)
    case apiError(String)
    case invalidResponse
    case unauthorized
    
    var errorDescription: String? {
        switch self {
        case .networkError(let message):
            return "Error de red: \(message)"
        case .decodingError(let message):
            return "Error al procesar respuesta: \(message)"
        case .apiError(let message):
            return message
        case .invalidResponse:
            return "Respuesta inválida del servidor"
        case .unauthorized:
            return "No autorizado. Verifica tus credenciales"
        }
    }
}
