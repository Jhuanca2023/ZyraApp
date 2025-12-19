import Foundation

protocol SubscriptionRepository {
    func getUserSubscription(userId: String) async throws -> UserSubscription
    func createPremiumSubscription(userId: String, email: String, name: String) async throws -> UserSubscription
    func cancelSubscription(userId: String) async throws -> UserSubscription
    func canCreateCard(userId: String, currentCardCount: Int) async throws -> Bool
    func canExportPDF(userId: String) async throws -> Bool
    func canUseAdvancedFilters(userId: String) async throws -> Bool
}
