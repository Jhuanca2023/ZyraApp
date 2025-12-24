import Foundation

struct DefaultCategories {
    static let expense: [(name: String, icon: String, color: String)] = [
        ("General", "💰", "#5B259F"),
        ("Alimentación", "🍔", "#FF9500"),
        ("Transporte", "🚗", "#FF3B30"),
        ("Entretenimiento", "🎬", "#007AFF"),
        ("Hogar", "🏠", "#8B4513"),
        ("Compras", "🛒", "#5AC8FA")
    ]
    
    static let income: [(name: String, icon: String, color: String)] = [
        ("Salario", "💰", "#FFCC00"),
        ("Regalos", "🎁", "#FF2D55"),
        ("Inversiones", "📈", "#5B259F")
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
