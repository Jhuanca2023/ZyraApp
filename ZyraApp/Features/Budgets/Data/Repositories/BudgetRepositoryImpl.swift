import Foundation
import FirebaseFirestore
import FirebaseAuth

class BudgetRepositoryImpl: BudgetRepository {
    private let db = Firestore.firestore()
    
    func addBudget(_ budget: Budget) async throws {
        guard let userId = Auth.auth().currentUser?.uid else { return }
        var newBudget = budget
        newBudget.userId = userId
        
        try db.collection("users").document(userId).collection("budgets").addDocument(from: newBudget)
    }
    
    func getBudgets(userId: String) async throws -> [Budget] {
        let snapshot = try await db.collection("users").document(userId).collection("budgets")
            .order(by: "createdAt", descending: true)
            .getDocuments()
        
        return snapshot.documents.compactMap { document in
            try? document.data(as: Budget.self)
        }
    }
    
    func deleteBudget(userId: String, budgetId: String) async throws {
        try await db.collection("users").document(userId).collection("budgets").document(budgetId).delete()
    }
    
    func updateBudget(userId: String, budgetId: String, amountLimit: Double) async throws {
        try await db.collection("users").document(userId).collection("budgets").document(budgetId).updateData([
            "amountLimit": amountLimit
        ])
    }
}
