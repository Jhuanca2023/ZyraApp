import Foundation

// MARK: - Fetch Transactions Use Case
class FetchTransactionsUseCase {
    private let repository: BankingRepository
    
    init(repository: BankingRepository) {
        self.repository = repository
    }
    
    func execute(accountId: String, dateFrom: Date? = nil, dateTo: Date? = nil) async throws -> [BankTransaction] {
        let transactions = try await repository.getTransactions(
            accountId: accountId,
            dateFrom: dateFrom,
            dateTo: dateTo
        )
        return transactions.sorted { $0.valueDate > $1.valueDate }
    }
    
    func getAllTransactions(dateFrom: Date? = nil, dateTo: Date? = nil) async throws -> [BankTransaction] {
        // Get all accounts
        let accounts = try await repository.getAccounts(linkId: nil)
        
        // Fetch transactions for each account
        var allTransactions: [BankTransaction] = []
        for account in accounts {
            let transactions = try await repository.getTransactions(
                accountId: account.id,
                dateFrom: dateFrom,
                dateTo: dateTo
            )
            allTransactions.append(contentsOf: transactions)
        }
        
        return allTransactions.sorted { $0.valueDate > $1.valueDate }
    }
    
    func getUncategorizedTransactions() async throws -> [BankTransaction] {
        let allTransactions = try await getAllTransactions()
        return allTransactions.filter { $0.needsCategorization }
    }
    
    func getExpensesByCategory(dateFrom: Date, dateTo: Date) async throws -> [String: Double] {
        let transactions = try await getAllTransactions(dateFrom: dateFrom, dateTo: dateTo)
        
        let expenses = transactions.filter { $0.type == .outflow && $0.category != nil }
        
        var categoryTotals: [String: Double] = [:]
        for transaction in expenses {
            let category = transaction.category ?? "Sin categoría"
            categoryTotals[category, default: 0] += abs(transaction.amount)
        }
        
        return categoryTotals
    }
}
