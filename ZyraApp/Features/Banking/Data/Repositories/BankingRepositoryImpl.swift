import Foundation
import FirebaseAuth
import FirebaseFirestore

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
        guard let userId = Auth.auth().currentUser?.uid else {
            print("⚠️ [BankingRepository] No authenticated user, returning empty links")
            return []
        }
        
        if config.isMockMode {
            // In mock mode, return only banks that user has connected
            let connectedBankIds = try await getConnectedMockBanks(userId: userId)
            return BankLink.mockLinks.filter { connectedBankIds.contains($0.id) }
        }
        
        print("🔍 [BankingRepository] Fetching links for user: \(userId)")
        return try await apiService.getLinks(externalId: userId)
    }
    
    func deleteLink(linkId: String) async throws {
        if config.isMockMode {
            // In mock mode, remove from user's connected banks
            guard let userId = Auth.auth().currentUser?.uid else { return }
            try await removeConnectedMockBank(userId: userId, linkId: linkId)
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
            // Get all accounts for the current user's links only
            let userLinks = try await getLinks()
            var allAccounts: [BankAccount] = []
            
            for link in userLinks {
                let accounts = try await apiService.getAccounts(linkId: link.id)
                allAccounts.append(contentsOf: accounts)
            }
            
            return allAccounts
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
        
        // Get account to retrieve linkId
        let account = try await apiService.getAccountDetails(accountId: accountId)
        
        let formatter = ISO8601DateFormatter()
        let fromString = formatter.string(from: dateFrom ?? Date().addingTimeInterval(-86400 * 30))
        let toString = formatter.string(from: dateTo ?? Date())
        
        return try await apiService.getTransactions(
            accountId: accountId,
            linkId: account.linkId,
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
                linkId: account.linkId,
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
        
        let link = BankLink(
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
        
        // Save to Firebase in mock mode
        guard let userId = Auth.auth().currentUser?.uid else {
            return link
        }
        try await addConnectedMockBank(userId: userId, linkId: link.id)
        
        return link
    }
    
    // MARK: - Firebase Mock Bank Management
    private func getConnectedMockBanks(userId: String) async throws -> [String] {
        let db = Firestore.firestore()
        let snapshot = try await db.collection("users")
            .document(userId)
            .collection("connectedMockBanks")
            .getDocuments()
        
        return snapshot.documents.map { $0.documentID }
    }
    
    private func addConnectedMockBank(userId: String, linkId: String) async throws {
        let db = Firestore.firestore()
        try await db.collection("users")
            .document(userId)
            .collection("connectedMockBanks")
            .document(linkId)
            .setData([
                "linkId": linkId,
                "connectedAt": Date()
            ])
    }
    
    private func removeConnectedMockBank(userId: String, linkId: String) async throws {
        let db = Firestore.firestore()
        try await db.collection("users")
            .document(userId)
            .collection("connectedMockBanks")
            .document(linkId)
            .delete()
    }
}
