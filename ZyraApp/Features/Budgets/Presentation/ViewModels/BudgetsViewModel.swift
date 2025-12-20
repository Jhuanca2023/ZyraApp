import Foundation
import Combine
import FirebaseAuth

@MainActor
class BudgetsViewModel: ObservableObject {
    @Published var budgets: [Budget] = []
    @Published var availableCategories: [String] = []
    @Published var isLoading = false
    @Published var errorMessage: String?
    
    private let repository: BudgetRepository
    private let categoriesRepository: CategoriesRepository
    private let movementsRepository: MovementsRepository
    private let transactionUseCase: FetchTransactionsUseCase
    
    init(
        repository: BudgetRepository = BudgetRepositoryImpl(),
        categoriesRepository: CategoriesRepository = CategoriesRepository(),
        movementsRepository: MovementsRepository = MovementsRepository(),
        transactionUseCase: FetchTransactionsUseCase = FetchTransactionsUseCase(repository: BankingRepositoryImpl())
    ) {
        self.repository = repository
        self.categoriesRepository = categoriesRepository
        self.movementsRepository = movementsRepository
        self.transactionUseCase = transactionUseCase
    }
    
    func loadBudgets() async {
        guard let userId = Auth.auth().currentUser?.uid else { return }
        
        isLoading = true
        defer { isLoading = false }
        
        await loadAvailableCategories(userId: userId)
        
        do {
            // 1. Load Budgets config
            var loadedBudgets = try await repository.getBudgets(userId: userId)
            
            // 2. Load Transactions for current month (Bank)
            let (startDate, endDate) = getCurrentMonthRange()
            let bankTransactions = try? await transactionUseCase.getAllTransactions(dateFrom: startDate, dateTo: endDate)
            
            // 3. Load Manual Movements for current month
            let manualMovements = try? await movementsRepository.fetchMovements(for: userId)
            let currentMonthMovements = (manualMovements ?? []).filter { movement in
                movement.date >= startDate && movement.date <= endDate
            }
            
            // 4. Calculate spent amount for each budget
            for i in 0..<loadedBudgets.count {
                let budgetCategory = loadedBudgets[i].category
                
                // Calculate from Bank Transactions
                let bankSpent = (bankTransactions ?? []).filter { transaction in
                    guard let transCategory = transaction.category?.lowercased() else { return false }
                    return transaction.type == .outflow && isMatchingCategory(
                        transCategory,
                        budgetCategory: budgetCategory,
                        transactionDescription: transaction.description
                    )
                }.reduce(0.0) { $0 + abs($1.amount) }
                
                // Calculate from Manual Movements
                let manualSpent = currentMonthMovements.filter { movement in
                    return movement.type == .expense && (budgetCategory == "General" || movement.category == budgetCategory)
                }.reduce(0.0) { $0 + abs($1.amount) }
                
                loadedBudgets[i].spent = bankSpent + manualSpent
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
    
    func getBudgetProgress(category: String) -> (spent: Double, limit: Double)? {
        if let budget = budgets.first(where: { $0.category == category }),
           let spent = budget.spent {
            return (spent: spent, limit: budget.amountLimit)
        }
        
        // Also check "General" budget if specific one not found
        if let generalBudget = budgets.first(where: { $0.category == "General" }),
           let spent = generalBudget.spent {
            return (spent: spent, limit: generalBudget.amountLimit)
        }
        
        return nil
    }
    
    private func loadAvailableCategories(userId: String) async {
        do {
            let categories = try await categoriesRepository.fetchCategories(for: userId)
            // Filter to only show expense categories for budgets
            self.availableCategories = categories
                .filter { $0.type == .expense }
                .map { $0.name }
            
            // Add "General" as a fallback if not present
            if !availableCategories.contains("General") {
                availableCategories.insert("General", at: 0)
            }
        } catch {
            print("Error loading categories for budgets: \(error)")
            // Fallback to basic categories if fetch fails
            self.availableCategories = ["General", "Alimentación", "Transporte", "Compras", "Servicios"]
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
