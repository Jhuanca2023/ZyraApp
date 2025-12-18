import Foundation
import FirebaseFirestore

class SubscriptionRepositoryImpl: SubscriptionRepository {
    private let db = Firestore.firestore()
    private let stripeService = StripeAPIService()
    private let config = StripeConfig.shared
    
    // MARK: - Get User Subscription
    
    func getUserSubscription(userId: String) async throws -> UserSubscription {
        print("📋 [SubscriptionRepository] Fetching subscription for user: \(userId)")
        
        let snapshot = try await db.collection("subscriptions")
            .whereField("userId", isEqualTo: userId)
            .getDocuments()
        
        if let document = snapshot.documents.first {
            var subscription = try document.data(as: UserSubscription.self)
            
            // Sync with Stripe if has active subscription
            if let stripeSubId = subscription.stripeSubscriptionId, subscription.isActive {
                do {
                    let stripeSubscription = try await stripeService.getSubscription(subscriptionId: stripeSubId)
                    
                    // Update status from Stripe
                    let status = mapStripeStatus(stripeSubscription.status)
                    if status != subscription.status {
                        print("🔄 [SubscriptionRepository] Updating status from Stripe: \(status)")
                        try await updateSubscriptionStatus(subscriptionId: subscription.id, status: status)
                        subscription = try await getUserSubscription(userId: userId)
                    }
                } catch {
                    print("⚠️ [SubscriptionRepository] Error syncing with Stripe: \(error)")
                }
            }
            
            print("✅ [SubscriptionRepository] Subscription found: \(subscription.plan.rawValue)")
            return subscription
        }
        
        // Create free subscription if doesn't exist
        print("ℹ️ [SubscriptionRepository] No subscription found, creating free subscription")
        return try await createFreeSubscription(userId: userId)
    }
    
    // MARK: - Create Premium Subscription
    
    func createPremiumSubscription(userId: String, email: String, name: String) async throws -> UserSubscription {
        print("💎 [SubscriptionRepository] Creating premium subscription...")
        
        // Check if user already has subscription
        let existingSubscription = try await getUserSubscription(userId: userId)
        
        // Create or get Stripe customer
        let stripeCustomer: StripeCustomer
        if let customerId = existingSubscription.stripeCustomerId {
            stripeCustomer = try await stripeService.getCustomer(customerId: customerId)
        } else {
            stripeCustomer = try await stripeService.createCustomer(email: email, name: name)
        }
        
        // For now, we'll just update the subscription to premium in Firestore
        // In production, you would create a Stripe subscription with a price ID
        let subscription = UserSubscription(
            id: existingSubscription.id,
            userId: userId,
            plan: .premium,
            status: .active,
            stripeCustomerId: stripeCustomer.id,
            stripeSubscriptionId: nil, // Would be set after Stripe subscription creation
            currentPeriodStart: Date(),
            currentPeriodEnd: Date().addingTimeInterval(30 * 24 * 60 * 60), // 30 days
            cancelAtPeriodEnd: false,
            createdAt: existingSubscription.createdAt,
            updatedAt: Date()
        )
        
        try db.collection("subscriptions").document(subscription.id).setData(from: subscription)
        
        print("✅ [SubscriptionRepository] Premium subscription created")
        return subscription
    }
    
    // MARK: - Cancel Subscription
    
    func cancelSubscription(userId: String) async throws -> UserSubscription {
        print("❌ [SubscriptionRepository] Canceling subscription...")
        
        let subscription = try await getUserSubscription(userId: userId)
        
        // Cancel in Stripe if exists
        if let stripeSubId = subscription.stripeSubscriptionId {
            _ = try await stripeService.cancelSubscription(subscriptionId: stripeSubId)
        }
        
        // Update in Firestore
        let canceledSubscription = UserSubscription(
            id: subscription.id,
            userId: userId,
            plan: .free,
            status: .canceled,
            stripeCustomerId: subscription.stripeCustomerId,
            stripeSubscriptionId: subscription.stripeSubscriptionId,
            currentPeriodStart: subscription.currentPeriodStart,
            currentPeriodEnd: subscription.currentPeriodEnd,
            cancelAtPeriodEnd: true,
            createdAt: subscription.createdAt,
            updatedAt: Date()
        )
        
        try db.collection("subscriptions").document(canceledSubscription.id).setData(from: canceledSubscription)
        
        print("✅ [SubscriptionRepository] Subscription canceled")
        return canceledSubscription
    }
    
    // MARK: - Feature Checks
    
    func canCreateCard(userId: String, currentCardCount: Int) async throws -> Bool {
        let subscription = try await getUserSubscription(userId: userId)
        let limit = subscription.plan.cardLimit
        
        let canCreate = currentCardCount < limit
        print("🎴 [SubscriptionRepository] Can create card: \(canCreate) (current: \(currentCardCount), limit: \(limit))")
        
        return canCreate
    }
    
    func canExportPDF(userId: String) async throws -> Bool {
        let subscription = try await getUserSubscription(userId: userId)
        let canExport = subscription.canExportPDF
        
        print("📄 [SubscriptionRepository] Can export PDF: \(canExport)")
        return canExport
    }
    
    func canUseAdvancedFilters(userId: String) async throws -> Bool {
        let subscription = try await getUserSubscription(userId: userId)
        let canUse = subscription.canUseAdvancedFilters
        
        print("🔍 [SubscriptionRepository] Can use advanced filters: \(canUse)")
        return canUse
    }
    
    // MARK: - Private Helpers
    
    private func createFreeSubscription(userId: String) async throws -> UserSubscription {
        let subscription = UserSubscription(
            id: UUID().uuidString,
            userId: userId,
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
        
        try db.collection("subscriptions").document(subscription.id).setData(from: subscription)
        
        return subscription
    }
    
    private func updateSubscriptionStatus(subscriptionId: String, status: SubscriptionStatus) async throws {
        try await db.collection("subscriptions").document(subscriptionId).updateData([
            "status": status.rawValue,
            "updatedAt": Timestamp(date: Date())
        ])
    }
    
    private func mapStripeStatus(_ stripeStatus: String) -> SubscriptionStatus {
        switch stripeStatus.lowercased() {
        case "active":
            return .active
        case "canceled":
            return .canceled
        case "past_due":
            return .pastDue
        case "trialing":
            return .trialing
        default:
            return .free
        }
    }
}
