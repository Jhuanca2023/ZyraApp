import Foundation
import FirebaseAuth

@MainActor
class CardsViewModel: ObservableObject {
    @Published var cards: [Card] = []
    @Published var isLoading = false
    @Published var errorMessage: String?
    @Published var showError = false
    @Published var showPremiumRequired = false
    @Published var cardLimitReached = false
    @Published var canAddMoreCards = true
    @Published var cardLimit = 3
    @Published var isPremiumUser = false
    
    private let repository = CardsRepository()
    
    var connectedCards: [Card] {
        cards.filter { $0.isConnected }
    }
    private let bankingRepository = BankingRepositoryImpl()
    private let subscriptionRepository: SubscriptionRepository = SubscriptionRepositoryImpl()
    
    func fetchCards() async {
        guard let userId = Auth.auth().currentUser?.uid else {
            errorMessage = "Usuario no autenticado"
            showError = true
            canAddMoreCards = false
            return
        }
        
        isLoading = true
        errorMessage = nil
        
        do {
          
            let manualCards = try await repository.getCards(userId: userId)
            let subscription = try await subscriptionRepository.getUserSubscription(userId: userId)
            
            await MainActor.run {
                self.cards = manualCards
                self.cardLimit = subscription.plan.cardLimit
                self.isPremiumUser = subscription.isPremium
                self.canAddMoreCards = manualCards.count < subscription.plan.cardLimit
                self.isLoading = false
            }
        } catch {
            await MainActor.run {
                self.errorMessage = "Error al cargar tarjetas: \(error.localizedDescription)"
                self.showError = true
                self.canAddMoreCards = self.cards.count < self.cardLimit
                self.isLoading = false
            }
        }
    }
    
    func addCard(
        cardName: String,
        cardNumber: String,
        cardHolderName: String,
        expiryDate: String,
        cvv: String
    ) async -> Bool {
        guard let userId = Auth.auth().currentUser?.uid else {
            errorMessage = "Usuario no autenticado"
            showError = true
            return false
        }
        
        isLoading = true
        errorMessage = nil
        cardLimitReached = false
        
        
        do {
            let currentCardCount = cards.count
            let canCreate = try await subscriptionRepository.canCreateCard(userId: userId, currentCardCount: currentCardCount)
            
            if !canCreate {
                cardLimitReached = true
                showPremiumRequired = true
                canAddMoreCards = false
                isLoading = false
                return false
            }
        } catch {
            if cards.count >= cardLimit {
                cardLimitReached = true
                showPremiumRequired = true
                canAddMoreCards = false
                isLoading = false
                return false
            }
        }
        
        let card = Card(
            cardName: cardName,
            cardNumber: cardNumber,
            cardHolderName: cardHolderName,
            expiryDate: expiryDate,
            cvv: cvv,
            balance: 0.00,
            createdAt: Date(),
            userId: userId
        )
        
        do {
            _ = try await repository.addCard(card: card)
            await fetchCards()
            isLoading = false
            return true
        } catch {
            errorMessage = "Error al agregar tarjeta: \(error.localizedDescription)"
            showError = true
            isLoading = false
            return false
        }
    }
    
    func deleteCard(_ card: Card) async {
        guard let userId = Auth.auth().currentUser?.uid,
              let cardId = card.id else {
            errorMessage = "Error al eliminar tarjeta"
            showError = true
            return
        }
        
        isLoading = true
        
        do {
            try await repository.deleteCard(userId: userId, cardId: cardId)
            await fetchCards()
        } catch {
            errorMessage = "Error al eliminar tarjeta: \(error.localizedDescription)"
            showError = true
        }
        
        isLoading = false
    }
    
    func updateBalance(cardId: String, newBalance: Double) async {
        guard let userId = Auth.auth().currentUser?.uid else {
            return
        }
        
        do {
            try await repository.updateCardBalance(userId: userId, cardId: cardId, balance: newBalance)
            await fetchCards()
        } catch {
            errorMessage = "Error al actualizar balance: \(error.localizedDescription)"
            showError = true
        }
    }
}
