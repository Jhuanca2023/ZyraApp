import Foundation
import FirebaseAuth

@MainActor
class SubscriptionViewModel: ObservableObject {
    @Published var subscription: UserSubscription?
    @Published var isLoading = false
    @Published var errorMessage: String?
    @Published var showError = false
    @Published var showSuccess = false
    @Published var successMessage: String?
    
    private let repository: SubscriptionRepository = SubscriptionRepositoryImpl()
    private let notificationsRepository = NotificationsRepository()
    
    func fetchSubscription() async {
        guard let userId = Auth.auth().currentUser?.uid else {
            errorMessage = "Usuario no autenticado"
            showError = true
            return
        }
        
        isLoading = true
        errorMessage = nil
        
        do {
            let sub = try await repository.getUserSubscription(userId: userId)
            self.subscription = sub
            isLoading = false
        } catch {
            errorMessage = "Error al cargar suscripción: \(error.localizedDescription)"
            showError = true
            isLoading = false
        }
    }
    
    func upgradeToPremium() async -> Bool {
        guard let userId = Auth.auth().currentUser?.uid,
              let email = Auth.auth().currentUser?.email else {
            errorMessage = "Usuario no autenticado"
            showError = true
            return false
        }
        
        let displayName = Auth.auth().currentUser?.displayName ?? email
        
        isLoading = true
        errorMessage = nil
        
        do {
            let sub = try await repository.createPremiumSubscription(
                userId: userId,
                email: email,
                name: displayName
            )
            
            self.subscription = sub
            
            // Trigger notification
            let notification = NotificationModel(
                date: Date(),
                message: "¡Bienvenido a Zyra Premium! 🎉 Disfruta de todas las funciones ilimitadas.",
                app: "Zyra",
                type: .suscripcion,
                amount: 0.0,
                category: "Suscripción"
            )
            try? await notificationsRepository.addNotification(userId: userId, notification: notification)
            
            successMessage = "¡Bienvenido a Premium! 🎉"
            showSuccess = true
            isLoading = false
            return true
        } catch {
            errorMessage = "Error al actualizar suscripción: \(error.localizedDescription)"
            showError = true
            isLoading = false
            return false
        }
    }
    
    func cancelSubscription() async -> Bool {
        guard let userId = Auth.auth().currentUser?.uid else {
            errorMessage = "Usuario no autenticado"
            showError = true
            return false
        }
        
        isLoading = true
        errorMessage = nil
        
        do {
            let sub = try await repository.cancelSubscription(userId: userId)
            self.subscription = sub
            
            // Trigger notification
            let notification = NotificationModel(
                date: Date(),
                message: "Tu suscripción ha sido cancelada.",
                app: "Zyra",
                type: .suscripcion,
                amount: 0.0,
                category: "Suscripción"
            )
            try? await notificationsRepository.addNotification(userId: userId, notification: notification)
            
            successMessage = "Suscripción cancelada"
            showSuccess = true
            isLoading = false
            return true
        } catch {
            errorMessage = "Error al cancelar suscripción: \(error.localizedDescription)"
            showError = true
            isLoading = false
            return false
        }
    }
    
    func canCreateCard(currentCardCount: Int) -> Bool {
        guard let subscription = subscription else { return false }
        return currentCardCount < subscription.plan.cardLimit
    }
    
    func canExportPDF() -> Bool {
        return subscription?.canExportPDF ?? false
    }
    
    func canExportExcel() -> Bool {
        return subscription?.canExportExcel ?? false
    }
    
    func canUseAdvancedFilters() -> Bool {
        return subscription?.canUseAdvancedFilters ?? false
    }
    
    var isPremium: Bool {
        return subscription?.isPremium ?? false
    }
    
    var cardLimit: Int {
        return subscription?.plan.cardLimit ?? 3
    }
}
