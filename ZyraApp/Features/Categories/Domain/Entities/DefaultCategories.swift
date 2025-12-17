import Foundation

struct DefaultCategories {
    static let expense: [(name: String, icon: String, color: String)] = [
        ("Alimentación", "fork.knife", "#FF9500"),
        ("Transporte", "car.fill", "#FF3B30"),
        ("Entretenimiento", "gamecontroller.fill", "#007AFF"),
        ("Hogar", "house.fill", "#8B4513"),
        ("Compras", "cart.fill", "#5AC8FA")
    ]
    
    static let income: [(name: String, icon: String, color: String)] = [
        ("Salario", "banknote.fill", "#FFCC00"),
        ("Regalos", "gift.fill", "#FF2D55"),
        ("Inversiones", "chart.line.uptrend.xyaxis", "#5B259F")
    ]
    
    static func createDefault(for userId: String) -> [CategoriaModel] {
        var categories: [CategoriaModel] = []
        
        for (name, icon, color) in expense {
            categories.append(CategoriaModel(
                userId: userId,
                name: name,
                icon: icon,
                color: color,
                type: .expense
            ))
        }
        
        for (name, icon, color) in income {
            categories.append(CategoriaModel(
                userId: userId,
                name: name,
                icon: icon,
                color: color,
                type: .income
            ))
        }
        
        return categories
    }
}
