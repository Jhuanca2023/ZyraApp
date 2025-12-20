import Foundation
import FirebaseAuth
import FirebaseFirestore

class FinancialDataService {
    private let movementsRepository = MovementsRepository()
    private let categoriesRepository = CategoriesRepository()
    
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
        // Get user categories
        let userCategories = (try? await categoriesRepository.fetchCategories(for: userId)) ?? []
        let expenseCategories = userCategories.filter { $0.type == .expense }
        
        // Get current month movements
        let currentMonthMovements = try await movementsRepository.fetchMovements(for: userId)
        
        // Get previous month movements
        let previousMonthMovements = try await getPreviousMonthMovements(userId: userId)
        
       
        let currentMonthExpenses = currentMonthMovements
            .filter { $0.type == .expense }
            .reduce(0.0) { $0 + $1.amount }
        
        let previousMonthExpenses = previousMonthMovements
            .filter { $0.type == .expense }
            .reduce(0.0) { $0 + $1.amount }
        
        let currentMonthIncome = currentMonthMovements
            .filter { $0.type == .income }
            .reduce(0.0) { $0 + $1.amount }
        
      
        var categoryBreakdown: [String: Double] = [:]
        
        // Initialize breakdown with all user categories (to show 0 if no gastos)
        for cat in expenseCategories {
            categoryBreakdown[cat.name] = 0.0
        }
        
        for movement in currentMonthMovements where movement.type == .expense {
            let category = movement.category
            categoryBreakdown[category, default: 0] += movement.amount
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
