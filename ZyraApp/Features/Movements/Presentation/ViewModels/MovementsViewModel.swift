import SwiftUI
import FirebaseAuth

class MovementsViewModel: ObservableObject {
    @Published var movements: [Movement] = []
    @Published var selectedTab: Int = 0
    @Published var isLoading = false
    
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
        
        //  datos vacios fl logica
        movements = []
    }
    
    func addMovement(
        type: MovementType,
        description: String,
        amount: Double,
        category: String,
        categoryIcon: String
    ) {
        guard let userId = Auth.auth().currentUser?.uid else {
            print("No hay usuario autenticado")
            return
        }
        
        let movement = Movement(
            userId: userId,
            type: type,
            description: description,
            amount: amount,
            category: category,
            categoryIcon: categoryIcon
        )
        
       
        movements.insert(movement, at: 0)
        
        // fl Guardar en Firestore
        print("Movimiento agregado: \\(description)")
    }
    
    static func mock() -> MovementsViewModel {
        let vm = MovementsViewModel()
        vm.movements = [
            Movement(
                userId: "123",
                type: .income,
                description: "Compra supermercado",
                amount: 5000,
                category: "Compras",
                categoryIcon: "🛒"
            ),
            Movement(
                userId: "123",
                type: .expense,
                description: "Netflix",
                amount: 400,
                category: "Entretenimiento",
                categoryIcon: "🎬"
            )
        ]
        return vm
    }
}
