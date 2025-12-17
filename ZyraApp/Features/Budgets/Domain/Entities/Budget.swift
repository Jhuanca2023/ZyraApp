import Foundation
import FirebaseFirestore

struct Budget: Identifiable, Codable {
    @DocumentID var id: String?
    var category: String
    var amountLimit: Double
    var period: String = "monthly" // monthly, weekly, yearly
    var createdAt: Date
    var userId: String
    
    // Transient properties (not saved in DB)
    var spent: Double?
    
    var progress: Double {
        guard let spent = spent, amountLimit > 0 else { return 0.0 }
        return min(spent / amountLimit, 1.0)
    }
    
    var remaining: Double {
        return max(amountLimit - (spent ?? 0.0), 0.0)
    }
    
    var isOverBudget: Bool {
        return (spent ?? 0.0) > amountLimit
    }
    
    init(
        id: String? = nil,
        category: String,
        amountLimit: Double,
        period: String = "monthly",
        createdAt: Date = Date(),
        userId: String
    ) {
        self.id = id
        self.category = category
        self.amountLimit = amountLimit
        self.period = period
        self.createdAt = createdAt
        self.userId = userId
    }
}
