import SwiftUI
import FirebaseAuth

@MainActor
class MovementsViewModel: ObservableObject {
    @Published var movements: [Movement] = []
    @Published var selectedTab: Int = 0
    @Published var isLoading = false
    @Published var errorMessage: String?
    
    // Filtro por tarjeta activa (se implementará gestión completa más adelante)
    @AppStorage("activeCardId") private var activeCardId: String = "default"
    
    private let repository = MovementsRepository()
    
    var filteredMovements: [Movement] {
        switch selectedTab {
        case 1:
            return movements.filter { $0.type == .expense }
        case 2:
            return movements.filter { $0.type == .income }
        default:
            return movements
        }
    }
    
    init() {
        loadMovements()
    }
    
    func loadMovements() {
        guard let userId = Auth.auth().currentUser?.uid else { return }
        
        isLoading = true
        Task {
            do {
                // Por ahora cargamos todos, o filtramos por 'default' si queremos estricto
                // En el futuro pasaremos activeCardId al repo
                let fetchedMovements = try await repository.fetchMovements(for: userId) // Trae todos por ahora para ver algo
                self.movements = fetchedMovements
                self.isLoading = false
            } catch {
                self.errorMessage = "Error cargando movimientos: \(error.localizedDescription)"
                self.isLoading = false
            }
        }
    }
    
    func addMovement(
        type: MovementType,
        description: String,
        amount: Double,
        category: String,
        categoryIcon: String
    ) {
        guard let userId = Auth.auth().currentUser?.uid else { return }
        
        let movement = Movement(
            userId: userId,
            type: type,
            description: description,
            amount: amount,
            category: category,
            categoryIcon: categoryIcon,
            cardId: activeCardId // Asignar a la tarjeta activa actual
        )
        
        Task {
            do {
                try await repository.addMovement(movement)
                loadMovements() // Recargar lista
                
                // Actualizar saldo de tarjeta (TODO: Conectar con CardsRepository)
            } catch {
                self.errorMessage = "Error guardando movimiento: \(error.localizedDescription)"
            }
        }
    }
    
    func deleteMovement(_ movement: Movement) {
        Task {
            do {
                try await repository.deleteMovement(movement.id)
                if let index = movements.firstIndex(where: { $0.id == movement.id }) {
                    movements.remove(at: index)
                }
            } catch {
                self.errorMessage = "Error eliminando: \(error.localizedDescription)"
            }
        }
    }
}
