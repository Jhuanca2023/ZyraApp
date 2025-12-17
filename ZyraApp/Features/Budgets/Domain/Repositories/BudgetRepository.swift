import Foundation

protocol BudgetRepository {
    func addBudget(_ budget: Budget) async throws
    func getBudgets(userId: String) async throws -> [Budget]
    func deleteBudget(userId: String, budgetId: String) async throws
    func updateBudget(userId: String, budgetId: String, amountLimit: Double) async throws
}
