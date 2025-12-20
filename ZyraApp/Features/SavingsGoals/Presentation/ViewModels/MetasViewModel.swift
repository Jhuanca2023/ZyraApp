import Foundation
import FirebaseAuth
import Combine

@MainActor
class MetasViewModel: ObservableObject {
    @Published var repository = MetasRepository()
    @Published var showError = false
    @Published var errorMessage = ""
    @Published var isLoading = false
    @Published var metas: [Meta] = []
    @Published var cards: [Card] = []
    
    private let cardsRepository = CardsRepository()
    private let movementsRepository = MovementsRepository()
    private var cancellables = Set<AnyCancellable>()
    
    var metasEnProgreso: [Meta] {
        metas.filter { $0.estado == .enProgreso }
    }
    
    var metasCompletadas: [Meta] {
        metas.filter { $0.estado == .completada }
    }
    
    init() {
        setupSubscribers()
        fetchMetas()
        fetchCards()
    }
    
    private func setupSubscribers() {
        
        repository.$metas
            .receive(on: RunLoop.main)
            .assign(to: \.metas, on: self)
            .store(in: &cancellables)
        
        repository.$isLoading
            .receive(on: RunLoop.main)
            .assign(to: \.isLoading, on: self)
            .store(in: &cancellables)
        
        repository.$error
            .receive(on: RunLoop.main)
            .compactMap { $0 }
            .sink { [weak self] message in
                self?.showErrorMessage(message)
            }
            .store(in: &cancellables)
    }
    
    func fetchMetas() {
        guard let userId = Auth.auth().currentUser?.uid else { return }
        repository.fetchMetas(for: userId)
    }
    
    func fetchCards() {
        guard let userId = Auth.auth().currentUser?.uid else { return }
        Task {
            do {
                let fetchedCards = try await cardsRepository.getCards(userId: userId)
                self.cards = fetchedCards
            } catch {
                print("❌ [MetasViewModel] Error fetching cards: \(error)")
            }
        }
    }
    
    func createMeta(nombre: String, montoObjetivo: Double, fechaLimite: Date?) async {
        guard let userId = Auth.auth().currentUser?.uid else {
            showErrorMessage("Usuario no autenticado")
            return
        }
        
        guard !nombre.isEmpty else {
            showErrorMessage("El nombre de la meta es requerido")
            return
        }
        
        guard montoObjetivo > 0 else {
            showErrorMessage("El monto objetivo debe ser mayor a 0")
            return
        }
        
        isLoading = true
        
        let meta = Meta(
            userId: userId,
            nombre: nombre,
            montoObjetivo: montoObjetivo,
            fechaLimite: fechaLimite
        )
        
        do {
            try await repository.createMeta(meta)
            isLoading = false
        } catch {
            isLoading = false
            showErrorMessage("Error al crear la meta: \(error.localizedDescription)")
        }
    }
    
    func agregarAporte(metaId: String, monto: Double, cardId: String) async {
        guard monto > 0 else {
            showErrorMessage("El monto debe ser mayor a 0")
            return
        }
        
        guard let userId = Auth.auth().currentUser?.uid else {
            showErrorMessage("Usuario no autenticado")
            return
        }
        
        isLoading = true
        
        do {
            
            try await repository.agregarAporte(metaId: metaId, monto: monto)
            
           
            let meta = metas.first(where: { $0.id == metaId })
            let description = "Aporte Meta: \(meta?.nombre ?? "Ahorro")"
            
            let movement = Movement(
                userId: userId,
                type: .expense,
                description: description,
                amount: monto,
                category: "Ahorro",
                categoryIcon: "🎯",
                categoryColor: "#5B259F",
                date: Date(),
                cardId: cardId
            )
            
            try await movementsRepository.addMovement(movement)
            
            isLoading = false
        } catch {
            isLoading = false
            showErrorMessage("Error al procesar aporte: \(error.localizedDescription)")
        }
    }
    
    func deleteMeta(_ metaId: String) {
        Task {
            isLoading = true
            do {
                try await repository.deleteMeta(metaId)
                isLoading = false
            } catch {
                isLoading = false
                showErrorMessage("Error al eliminar la meta: \(error.localizedDescription)")
            }
        }
    }
    
    private func showErrorMessage(_ message: String) {
        errorMessage = message
        showError = true
    }
}
