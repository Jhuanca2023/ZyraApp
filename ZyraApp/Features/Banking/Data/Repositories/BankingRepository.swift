import Foundation

// MARK: - Banking Repository Protocol
protocol BankingRepository {
    // Links
    func createLink(institution: String, credentials: [String: String]) async throws -> BankLink
    func getLinks() async throws -> [BankLink]
    func deleteLink(linkId: String) async throws
    
    // Accounts
    func getAccounts(linkId: String?) async throws -> [BankAccount]
    func getAccountDetails(accountId: String) async throws -> BankAccount
    
    // Transactions
    func getTransactions(accountId: String, dateFrom: Date?, dateTo: Date?) async throws -> [BankTransaction]
    func syncTransactions(linkId: String) async throws -> [BankTransaction]
    
    // Institutions
    func getInstitutions(country: String) async throws -> [Institution]
    func getInstitution(code: String) async throws -> Institution
}
