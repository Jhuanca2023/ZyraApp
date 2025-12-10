import SwiftUI
import FirebaseAuth

@MainActor
class WalletViewModel: ObservableObject {
    @Published var cards: [CardModel] = []
    @Published var isLoading = false
    @Published var errorMessage: String?
    
    // Persistimos el ID de la tarjeta activa.
    // Si no hay ninguno, usaremos la primera tarjeta disponible o "default".
    @AppStorage("activeCardId") var activeCardId: String = "default"
    
    private let repository = CardsRepository()
    
    func fetchCards() {
        guard let userId = Auth.auth().currentUser?.uid else { return }
        
        isLoading = true
        Task {
            do {
                let fetchedCards = try await repository.fetchCards(for: userId)
                self.cards = fetchedCards
                self.isLoading = false
                
                // Si la tarjeta activa actual no está en la lista (e.g. fue borrada) y hay tarjetas,
                // asignar la primera como activa.
                if !fetchedCards.isEmpty {
                    let activeExists = fetchedCards.contains(where: { $0.id == activeCardId })
                    if !activeExists {
                        self.activeCardId = fetchedCards.first?.id ?? "default"
                    }
                }
            } catch {
                self.errorMessage = "Error cargando tarjetas: \(error.localizedDescription)"
                self.isLoading = false
            }
        }
    }
    
    func setActiveCard(_ cardId: String) {
        activeCardId = cardId
        // Opcional: Podríamos actualizar en Firebase "isDefault" también si queremos persistencia en nube
        // repository.setAsDefault(cardId...)
    }
}
