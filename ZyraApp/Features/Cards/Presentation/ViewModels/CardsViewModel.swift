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
            return
        }
        
        isLoading = true
        errorMessage = nil
        
        do {
            // Fetch Manual Cards
            let manualCards = try await repository.getCards(userId: userId)
            
            await MainActor.run {
                self.cards = manualCards
                self.isLoading = false
            }
        } catch {
            await MainActor.run {
                self.errorMessage = "Error al cargar tarjetas: \(error.localizedDescription)"
                self.showError = true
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
        
        // Check card limit before creating
        do {
            let currentCardCount = cards.count
            let canCreate = try await subscriptionRepository.canCreateCard(userId: userId, currentCardCount: currentCardCount)
            
            if !canCreate {
                print("⚠️ [CardsViewModel] Card limit reached")
                cardLimitReached = true
                showPremiumRequired = true
                isLoading = false
                return false
            }
        } catch {
            print("⚠️ [CardsViewModel] Error checking card limit: \(error)")
            // Continue anyway if check fails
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
