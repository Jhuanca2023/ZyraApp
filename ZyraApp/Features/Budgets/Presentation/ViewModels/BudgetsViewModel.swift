import Foundation
import Combine
import FirebaseAuth

@MainActor
class BudgetsViewModel: ObservableObject {
    @Published var budgets: [Budget] = []
    @Published var isLoading = false
    @Published var errorMessage: String?
    
    private let repository: BudgetRepository
    private let transactionUseCase: FetchTransactionsUseCase
    
    init(
        repository: BudgetRepository = BudgetRepositoryImpl(),
        transactionUseCase: FetchTransactionsUseCase = FetchTransactionsUseCase(repository: BankingRepositoryImpl())
    ) {
        self.repository = repository
        self.transactionUseCase = transactionUseCase
    }
    
    func loadBudgets() async {
        guard let userId = Auth.auth().currentUser?.uid else { return }
        
        isLoading = true
        defer { isLoading = false }
        
        do {
            // 1. Load Budgets config
            var loadedBudgets = try await repository.getBudgets(userId: userId)
            
            // 2. Load Transactions for current month
            let (startDate, endDate) = getCurrentMonthRange()
            let transactions = try await transactionUseCase.getAllTransactions(dateFrom: startDate, dateTo: endDate)
            
            // 3. Calculate spent amount for each budget
            for i in 0..<loadedBudgets.count {
                let category = loadedBudgets[i].category.lowercased()
                
                // Filter transactions matching category
                // Note: Logic matches the one in MovementsViewModel for icons, roughly
                let spent = transactions.filter { transaction in
                    guard let transCategory = transaction.category?.lowercased() else { return false }
                    return transaction.type == .outflow && isMatchingCategory(
                        transCategory,
                        budgetCategory: category,
                        transactionDescription: transaction.description
                    )
                }.reduce(0.0) { $0 + abs($1.amount) }
                
                loadedBudgets[i].spent = spent
            }
            
            self.budgets = loadedBudgets
        } catch {
            self.errorMessage = error.localizedDescription
        }
    }
    
    func addBudget(category: String, amount: Double) async -> Bool {
        guard let userId = Auth.auth().currentUser?.uid else { return false }
        
        let budget = Budget(
            category: category,
            amountLimit: amount,
            userId: userId
        )
        
        do {
            try await repository.addBudget(budget)
            await loadBudgets()
            return true
        } catch {
            errorMessage = error.localizedDescription
            return false
        }
    }
    
    func deleteBudget(_ budget: Budget) async {
        guard let userId = Auth.auth().currentUser?.uid, let id = budget.id else { return }
        do {
            try await repository.deleteBudget(userId: userId, budgetId: id)
            await loadBudgets()
        } catch {
            errorMessage = error.localizedDescription
        }
    }
    
    // MARK: - Helper Methods
    
    private func getCurrentMonthRange() -> (Date, Date) {
        let calendar = Calendar.current
        let now = Date()
        
        let components = calendar.dateComponents([.year, .month], from: now)
        let startOfMonth = calendar.date(from: components)!
        
        var endComponents = DateComponents()
        endComponents.month = 1
        endComponents.day = -1
        let endOfMonth = calendar.date(byAdding: endComponents, to: startOfMonth)!
        
        return (startOfMonth, endOfMonth)
    }
    
    private func isMatchingCategory(_ transactionCategory: String, budgetCategory: String, transactionDescription: String) -> Bool {
        // Use the centralized service to determine the TRUE category of the transaction
        // We pass the description because that's what the service uses for rules (e.g. "Uber")
        let determinedCategory = SmartCategorizationService.shared.categorize(
            description: transactionDescription,
            merchantName: nil, // We might not have merchant handy here, description is usually enough
            originalCategory: transactionCategory
        )
        
        // Exact match on our internal category names (e.g. "Alimentación" == "Alimentación")
        if budgetCategory == "General" { return true }
        
        return determinedCategory.category == budgetCategory
    }
}
