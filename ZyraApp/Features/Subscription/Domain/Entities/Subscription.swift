import Foundation

// MARK: - Subscription Status
enum SubscriptionStatus: String, Codable {
    case free = "free"
    case active = "active"
    case canceled = "canceled"
    case pastDue = "past_due"
    case trialing = "trialing"
}

// MARK: - Subscription Plan
enum SubscriptionPlan: String, Codable {
    case free = "free"
    case premium = "premium"
    
    var displayName: String {
        switch self {
        case .free:
            return "Plan Gratuito"
        case .premium:
            return "Plan Premium"
        }
    }
    
    var price: Double {
        switch self {
        case .free:
            return 0.0
        case .premium:
            return 9.99 // $9.99/mes
        }
    }
    
    var cardLimit: Int {
        switch self {
        case .free:
            return 3
        case .premium:
            return Int.max
        }
    }
    
    var features: [String] {
        switch self {
        case .free:
            return [
                "Hasta 3 tarjetas virtuales",
                "Funciones básicas",
                "Soporte por email"
            ]
        case .premium:
            return [
                "Tarjetas virtuales ilimitadas",
                "Exportación de PDF",
                "Filtros avanzados",
                "Análisis avanzado",
                "Soporte prioritario",
                "Sin anuncios"
            ]
        }
    }
}

// MARK: - User Subscription
struct UserSubscription: Identifiable, Codable {
    let id: String
    let userId: String
    let plan: SubscriptionPlan
    let status: SubscriptionStatus
    let stripeCustomerId: String?
    let stripeSubscriptionId: String?
    let currentPeriodStart: Date?
    let currentPeriodEnd: Date?
    let cancelAtPeriodEnd: Bool
    let createdAt: Date
    let updatedAt: Date
    
    var isActive: Bool {
        return status == .active || status == .trialing
    }
    
    var isPremium: Bool {
        return plan == .premium && isActive
    }
    
    var canCreateMoreCards: Bool {
        // This will be checked against actual card count in the repository
        return isPremium
    }
    
    var canExportPDF: Bool {
        return isPremium
    }
    
    var canExportExcel: Bool {
        return isPremium
    }
    
    var canUseAdvancedFilters: Bool {
        return isPremium
    }
}

// MARK: - Mock Data
extension UserSubscription {
    static var mockFree: UserSubscription {
        UserSubscription(
            id: "sub_free_001",
            userId: "user_001",
            plan: .free,
            status: .free,
            stripeCustomerId: nil,
            stripeSubscriptionId: nil,
            currentPeriodStart: nil,
            currentPeriodEnd: nil,
            cancelAtPeriodEnd: false,
            createdAt: Date(),
            updatedAt: Date()
        )
    }
    
    static var mockPremium: UserSubscription {
        UserSubscription(
            id: "sub_premium_001",
            userId: "user_001",
            plan: .premium,
            status: .active,
            stripeCustomerId: "cus_test123",
            stripeSubscriptionId: "sub_test123",
            currentPeriodStart: Date(),
            currentPeriodEnd: Date().addingTimeInterval(30 * 24 * 60 * 60),
            cancelAtPeriodEnd: false,
            createdAt: Date().addingTimeInterval(-30 * 24 * 60 * 60),
            updatedAt: Date()
        )
    }
}
