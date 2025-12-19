import Foundation

enum MovementType: String, CaseIterable, Codable {
    case expense = "Gastos"
    case income = "Ingresos"
    
    var color: String {
        switch self {
        case .expense:
            return "#DC3545"
        case .income:
            return "#28A745"
        }
    }
    
    var prefix: String {
        switch self {
        case .expense:
            return "-"
        case .income:
            return "+"
        }
    }
}

struct Movement: Identifiable, Codable {
    let id: String
    let userId: String
    let type: MovementType
    let description: String
    let amount: Double
    let category: String
    let categoryIcon: String
    let categoryColor: String
    let date: Date
    let cardId: String
    
    init(
        id: String = UUID().uuidString,
        userId: String,
        type: MovementType,
        description: String,
        amount: Double,
        category: String,
        categoryIcon: String = "💰",
        categoryColor: String = "#5B259F",
        date: Date = Date(),
        cardId: String = "default"
    ) {
        self.id = id
        self.userId = userId
        self.type = type
        self.description = description
        self.amount = amount
        self.category = category
        self.categoryIcon = categoryIcon
        self.categoryColor = categoryColor
        self.date = date
        self.cardId = cardId
    }
}
