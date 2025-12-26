import Foundation
import FirebaseAuth
import FirebaseFirestore

class FinancialDataService {
    private let movementsRepository = MovementsRepository()
    private let categoriesRepository = CategoriesRepository()
    private let bankingRepository = BankingRepositoryImpl()
    private lazy var transactionsUseCase = FetchTransactionsUseCase(repository: bankingRepository)
    
    func generateFinancialSummary() async throws -> FinancialSummary {
        guard let userId = Auth.auth().currentUser?.uid else {
            throw FinancialDataError.noUser
        }
        
        let currentUser = Auth.auth().currentUser
        let db = Firestore.firestore()
        
       
        var userName = "Usuario"
        
        do {
            let userDoc = try await db.collection("users").document(userId).getDocument()
            if let data = userDoc.data(), let name = data["username"] as? String {
                userName = name
            } else if let displayName = currentUser?.displayName {
                userName = displayName
            }
        } catch {
            print("⚠️ [FinancialDataService] Error fetching user name from Firestore: \(error.localizedDescription)")
            if let displayName = currentUser?.displayName {
                userName = displayName
            }
        }
       
        let userCategories = (try? await categoriesRepository.fetchCategories(for: userId)) ?? []
        let expenseCategories = userCategories.filter { $0.type == .expense }
        
       
        let currentMonthMovements = try await movementsRepository.fetchMovements(for: userId)
        
       
        let previousMonthMovements = try await getPreviousMonthMovements(userId: userId)

        let (currentStart, currentEnd) = getCurrentMonthRange()
        let (previousStart, previousEnd) = getPreviousMonthRange()

        let currentMonthBankTransactions = (try? await transactionsUseCase.getAllTransactions(dateFrom: currentStart, dateTo: currentEnd)) ?? []
        let previousMonthBankTransactions = (try? await transactionsUseCase.getAllTransactions(dateFrom: previousStart, dateTo: previousEnd)) ?? []
        
       
        let currentMonthExpenses = currentMonthMovements
            .filter { $0.type == .expense }
            .reduce(0.0) { $0 + $1.amount }
            + currentMonthBankTransactions
                .filter { $0.type == .outflow }
                .reduce(0.0) { $0 + abs($1.amount) }
        
        let previousMonthExpenses = previousMonthMovements
            .filter { $0.type == .expense }
            .reduce(0.0) { $0 + $1.amount }
            + previousMonthBankTransactions
                .filter { $0.type == .outflow }
                .reduce(0.0) { $0 + abs($1.amount) }
        
        let currentMonthIncome = currentMonthMovements
            .filter { $0.type == .income }
            .reduce(0.0) { $0 + $1.amount }
            + currentMonthBankTransactions
                .filter { $0.type == .inflow }
                .reduce(0.0) { $0 + abs($1.amount) }
        
      
        var categoryBreakdown: [String: Double] = [:]
        
        
        for cat in expenseCategories {
            categoryBreakdown[cat.name] = 0.0
        }
        
        for movement in currentMonthMovements where movement.type == .expense {
            let category = movement.category
            categoryBreakdown[category, default: 0] += movement.amount
        }

        for transaction in currentMonthBankTransactions where transaction.type == .outflow {
            let categorization = SmartCategorizationService.shared.categorize(
                description: transaction.description,
                merchantName: transaction.merchant?.merchantName,
                originalCategory: transaction.category
            )
            categoryBreakdown[categorization.category, default: 0] += abs(transaction.amount)
        }
        
        
        let topCategories = categoryBreakdown
            .map { (category: $0.key, amount: $0.value, percentage: currentMonthExpenses > 0 ? ($0.value / currentMonthExpenses) * 100 : 0) }
            .sorted { $0.amount > $1.amount }
        
        
        let monthComparison: Double
        if previousMonthExpenses > 0 {
            monthComparison = ((currentMonthExpenses - previousMonthExpenses) / previousMonthExpenses) * 100
        } else {
            monthComparison = 0
        }
        
        return FinancialSummary(
            userName: userName,
            currentMonthTotal: currentMonthExpenses,
            previousMonthTotal: previousMonthExpenses,
            categoryBreakdown: categoryBreakdown,
            topCategories: topCategories,
            monthComparison: monthComparison,
            totalIncome: currentMonthIncome,
            totalExpenses: currentMonthExpenses,
            allCategories: expenseCategories.map { $0.name }
        )
    }
    
    private func getPreviousMonthMovements(userId: String) async throws -> [Movement] {
        let calendar = Calendar.current
        let now = Date()
        
        guard let previousMonth = calendar.date(byAdding: .month, value: -1, to: now) else {
            return []
        }
        
        let startOfPreviousMonth = calendar.date(from: calendar.dateComponents([.year, .month], from: previousMonth))!
        let endOfPreviousMonth = calendar.date(byAdding: DateComponents(month: 1, day: -1), to: calendar.date(byAdding: .month, value: 1, to: startOfPreviousMonth)!)!
        
        let allMovements = try await movementsRepository.fetchMovements(for: userId)
        
        return allMovements.filter { movement in
            movement.date >= startOfPreviousMonth && movement.date <= endOfPreviousMonth
        }
    }

    private func getCurrentMonthRange() -> (Date, Date) {
        let calendar = Calendar.current
        let now = Date()
        let components = calendar.dateComponents([.year, .month], from: now)
        let startOfMonth = calendar.date(from: components)!
        let endOfMonth = calendar.date(byAdding: DateComponents(month: 1, day: -1), to: calendar.date(byAdding: .month, value: 1, to: startOfMonth)!)!
        return (startOfMonth, endOfMonth)
    }

    private func getPreviousMonthRange() -> (Date, Date) {
        let calendar = Calendar.current
        let now = Date()
        let previousMonth = calendar.date(byAdding: .month, value: -1, to: now)!
        let startOfPreviousMonth = calendar.date(from: calendar.dateComponents([.year, .month], from: previousMonth))!
        let endOfPreviousMonth = calendar.date(byAdding: DateComponents(month: 1, day: -1), to: calendar.date(byAdding: .month, value: 1, to: startOfPreviousMonth)!)!
        return (startOfPreviousMonth, endOfPreviousMonth)
    }
}

enum FinancialDataError: LocalizedError {
    case noUser
    case noUserName
    
    var errorDescription: String? {
        switch self {
        case .noUser:
            return "No hay usuario autenticado"
        case .noUserName:
            return "No se pudo obtener el nombre del usuario"
        }
    }
}
