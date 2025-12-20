import Foundation


protocol BankingRepository {
    
    func createLink(institution: String, credentials: [String: String]) async throws -> BankLink
    func getLinks() async throws -> [BankLink]
    func deleteLink(linkId: String) async throws
    
    
    func getAccounts(linkId: String?) async throws -> [BankAccount]
    func getAccountDetails(accountId: String) async throws -> BankAccount
    
    
    func getTransactions(accountId: String, dateFrom: Date?, dateTo: Date?) async throws -> [BankTransaction]
    func syncTransactions(linkId: String) async throws -> [BankTransaction]
    
  
    func getInstitutions(country: String) async throws -> [Institution]
    func getInstitution(code: String) async throws -> Institution
}
