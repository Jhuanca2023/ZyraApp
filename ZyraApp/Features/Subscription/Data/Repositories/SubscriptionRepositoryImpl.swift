import Foundation
import FirebaseFirestore

class SubscriptionRepositoryImpl: SubscriptionRepository {
    private let db = Firestore.firestore()
    private let stripeService = StripeAPIService()
    private let config = StripeConfig.shared
    
   
    
    func getUserSubscription(userId: String) async throws -> UserSubscription {
        let snapshot = try await db.collection("subscriptions")
            .whereField("userId", isEqualTo: userId)
            .getDocuments()
        
        if let document = snapshot.documents.first {
            var subscription = try document.data(as: UserSubscription.self)
            
            
            if let stripeSubId = subscription.stripeSubscriptionId, subscription.isActive {
                do {
                    let stripeSubscription = try await stripeService.getSubscription(subscriptionId: stripeSubId)
                    
                    
                    let status = mapStripeStatus(stripeSubscription.status)
                    if status != subscription.status {
                        try await updateSubscriptionStatus(subscriptionId: subscription.id, status: status)
                        subscription = try await getUserSubscription(userId: userId)
                    }
                } catch {
                }
            }
            return subscription
        }
        return try await createFreeSubscription(userId: userId)
    }
    
   
    
    func createPremiumSubscription(userId: String, email: String, name: String) async throws -> UserSubscription {
        let existingSubscription = try await getUserSubscription(userId: userId)
        
        
        let stripeCustomer: StripeCustomer
        if let customerId = existingSubscription.stripeCustomerId {
            stripeCustomer = try await stripeService.getCustomer(customerId: customerId)
        } else {
            stripeCustomer = try await stripeService.createCustomer(email: email, name: name)
        }

        let subscription = UserSubscription(
            id: existingSubscription.id,
            userId: userId,
            plan: .premium,
            status: .active,
            stripeCustomerId: stripeCustomer.id,
            stripeSubscriptionId: nil,
            currentPeriodStart: Date(),
            currentPeriodEnd: Date().addingTimeInterval(30 * 24 * 60 * 60),
            cancelAtPeriodEnd: false,
            createdAt: existingSubscription.createdAt,
            updatedAt: Date()
        )
        
        try db.collection("subscriptions").document(subscription.id).setData(from: subscription)
        return subscription
    }
    
    
    
    func cancelSubscription(userId: String) async throws -> UserSubscription {
        let subscription = try await getUserSubscription(userId: userId)
        
        
        if let stripeSubId = subscription.stripeSubscriptionId {
            _ = try await stripeService.cancelSubscription(subscriptionId: stripeSubId)
        }
        
       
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
        return canceledSubscription
    }
    
  
    
    func canCreateCard(userId: String, currentCardCount: Int) async throws -> Bool {
        let subscription = try await getUserSubscription(userId: userId)
        let limit = subscription.plan.cardLimit
        
        let canCreate = currentCardCount < limit
        
        return canCreate
    }
    
    func canExportPDF(userId: String) async throws -> Bool {
        let subscription = try await getUserSubscription(userId: userId)
        let canExport = subscription.canExportPDF
        return canExport
    }
    
    func canUseAdvancedFilters(userId: String) async throws -> Bool {
        let subscription = try await getUserSubscription(userId: userId)
        let canUse = subscription.canUseAdvancedFilters
        return canUse
    }
    

    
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
