import Foundation

// MARK: - Banking Repository Implementation
class BankingRepositoryImpl: BankingRepository {
    private let apiService: BelvoAPIService
    private let config: BelvoConfig
    
    init(apiService: BelvoAPIService = BelvoAPIService(), config: BelvoConfig = .shared) {
        self.apiService = apiService
        self.config = config
    }
    
    // MARK: - Links
    func createLink(institution: String, credentials: [String: String]) async throws -> BankLink {
        if config.isMockMode {
            return try await createMockLink(institution: institution)
        }
        
        guard let username = credentials["username"] ?? credentials["document_number"],
              let password = credentials["password"] else {
            throw BankingError.invalidCredentials
        }
        
        return try await apiService.createLink(
            institution: institution,
            username: username,
            password: password
        )
    }
    
    func getLinks() async throws -> [BankLink] {
        if config.isMockMode {
            return BankLink.mockLinks
        }
        return try await apiService.getLinks()
    }
    
    func deleteLink(linkId: String) async throws {
        if config.isMockMode {
            // Mock: simulate deletion
            try await Task.sleep(nanoseconds: 500_000_000)
            return
        }
        try await apiService.deleteLink(linkId: linkId)
    }
    
    // MARK: - Accounts
    func getAccounts(linkId: String?) async throws -> [BankAccount] {
        if config.isMockMode {
            if let linkId = linkId {
                return BankAccount.mockAccounts.filter { $0.linkId == linkId }
            }
            return BankAccount.mockAccounts
        }
        
        if let linkId = linkId {
            return try await apiService.getAccounts(linkId: linkId)
        } else {
            return try await apiService.getAllAccounts()
        }
    }
    
    func getAccountDetails(accountId: String) async throws -> BankAccount {
        let accounts = try await getAccounts(linkId: nil)
        guard let account = accounts.first(where: { $0.id == accountId }) else {
            throw BankingError.linkNotFound
        }
        return account
    }
    
    // MARK: - Transactions
    func getTransactions(accountId: String, dateFrom: Date?, dateTo: Date?) async throws -> [BankTransaction] {
        if config.isMockMode {
            return BankTransaction.mockTransactions.filter { $0.accountId == accountId }
        }
        
        let formatter = ISO8601DateFormatter()
        let fromString = formatter.string(from: dateFrom ?? Date().addingTimeInterval(-86400 * 30))
        let toString = formatter.string(from: dateTo ?? Date())
        
        return try await apiService.getTransactions(
            accountId: accountId,
            dateFrom: fromString,
            dateTo: toString
        )
    }
    
    func syncTransactions(linkId: String) async throws -> [BankTransaction] {
        if config.isMockMode {
            // Return mock transactions for this link's accounts
            let accounts = try await getAccounts(linkId: linkId)
            return BankTransaction.mockTransactions.filter { transaction in
                accounts.contains { $0.id == transaction.accountId }
            }
        }
        
        // Get all accounts for this link
        let accounts = try await apiService.getAccounts(linkId: linkId)
        
        // Fetch transactions for each account
        var allTransactions: [BankTransaction] = []
        for account in accounts {
            let formatter = ISO8601DateFormatter()
            let dateFrom = formatter.string(from: Date().addingTimeInterval(-86400 * 90))
            let dateTo = formatter.string(from: Date())
            
            let transactions = try await apiService.getTransactions(
                accountId: account.id,
                dateFrom: dateFrom,
                dateTo: dateTo
            )
            allTransactions.append(contentsOf: transactions)
        }
        
        return allTransactions
    }
    
    // MARK: - Institutions
    func getInstitutions(country: String) async throws -> [Institution] {
        if config.isMockMode {
            print("📦 [BankingRepository] Using mock institutions (mock mode enabled)")
            return Institution.peruanInstitutions
        }
        
        do {
            let institutions = try await apiService.getInstitutions(country: country)
            print("✅ [BankingRepository] Loaded \(institutions.count) institutions from API")
            return institutions
        } catch {
            print("⚠️ [BankingRepository] Failed to load institutions from API: \(error.localizedDescription)")
            print("📦 [BankingRepository] Falling back to mock institutions")
            // Fallback to mock data when API fails
            return Institution.peruanInstitutions
        }
    }
    
    func getInstitution(code: String) async throws -> Institution {
        let institutions = try await getInstitutions(country: "PE")
        guard let institution = institutions.first(where: { $0.code == code }) else {
            throw BankingError.institutionNotAvailable
        }
        return institution
    }
    
    // MARK: - Mock Helpers
    private func createMockLink(institution: String) async throws -> BankLink {
        // Simulate API delay
        try await Task.sleep(nanoseconds: 1_000_000_000)
        
        let inst = try await getInstitution(code: institution)
        
        return BankLink(
            id: "link_\(institution)_\(UUID().uuidString.prefix(8))",
            institution: institution,
            institutionName: inst.name,
            institutionType: "bank",
            accessMode: .recurrent,
            status: .valid,
            createdAt: Date(),
            createdBy: "user_001",
            lastAccessedAt: Date(),
            externalId: "ext_\(institution)_001",
            refreshRate: "24h"
        )
    }
}
