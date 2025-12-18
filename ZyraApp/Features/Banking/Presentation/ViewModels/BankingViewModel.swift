import Foundation
import Combine

// MARK: - Banking ViewModel
@MainActor
class BankingViewModel: ObservableObject {
    // MARK: - Published Properties
    @Published var connectedBanks: [BankLink] = []
    @Published var accounts: [BankAccount] = []
    @Published var transactions: [BankTransaction] = []
    
    @Published var isLoading = false
    @Published var isSyncing = false
    @Published var errorMessage: String?
    @Published var showError = false
    
    // MARK: - Use Cases
    private let fetchAccountsUseCase: FetchAccountsUseCase
    private let fetchTransactionsUseCase: FetchTransactionsUseCase
    private let repository: BankingRepository
    
    // MARK: - Computed Properties
    var totalBalance: Double {
        let balance = accounts.reduce(0.0) { total, account in
            // Validate values to prevent NaN errors
            let available = account.balance.available.isNaN || account.balance.available.isInfinite ? 0.0 : account.balance.available
            let current = account.balance.current.isNaN || account.balance.current.isInfinite ? 0.0 : account.balance.current
            
            if account.accountCategory == "ASSET" {
                return total + available
            } else if account.accountCategory == "LIABILITY" {
                return total - abs(current)
            } else {
                return total + available
            }
        }
        
        // Final validation to ensure we never return NaN
        return balance.isNaN || balance.isInfinite ? 0.0 : balance
    }
    
    var hasConnectedBanks: Bool {
        !connectedBanks.isEmpty
    }
    
    // MARK: - Initialization
    init(repository: BankingRepository = BankingRepositoryImpl()) {
        self.repository = repository
        self.fetchAccountsUseCase = FetchAccountsUseCase(repository: repository)
        self.fetchTransactionsUseCase = FetchTransactionsUseCase(repository: repository)
    }
    
    // MARK: - Load Data
    func loadInitialData() async {
        isLoading = true
        defer { isLoading = false }
        
        print("🔄 [BankingViewModel] Loading initial data...")
        
        do {
            // Load connected banks (links created by user through widget)
            print("🔗 [BankingViewModel] Loading connected banks...")
            connectedBanks = try await repository.getLinks()
            print("✅ [BankingViewModel] Loaded \(connectedBanks.count) connected banks")
            
            // Load accounts if there are connected banks
            if !connectedBanks.isEmpty {
                print("💳 [BankingViewModel] Loading accounts...")
                accounts = try await fetchAccountsUseCase.execute()
                print("✅ [BankingViewModel] Loaded \(accounts.count) accounts")
            } else {
                print("ℹ️ [BankingViewModel] No connected banks found - user needs to connect via widget")
                accounts = []
            }
        } catch {
            print("❌ [BankingViewModel] Error loading initial data: \(error)")
            handleError(error)
        }
    }
    
    // MARK: - Disconnect Bank
    func disconnectBank(linkId: String) async {
        isLoading = true
        defer { isLoading = false }
        
        do {
            try await repository.deleteLink(linkId: linkId)
            
            // Remove from list
            connectedBanks.removeAll { $0.id == linkId }
            
            // Remove associated accounts
            accounts.removeAll { $0.linkId == linkId }
        } catch {
            handleError(error)
        }
    }
    
    // MARK: - Sync Data
    func syncAllData() async {
        isSyncing = true
        defer { isSyncing = false }
        
        do {
            // Reload links
            connectedBanks = try await repository.getLinks()
            
            // Reload accounts
            accounts = try await fetchAccountsUseCase.execute()
            
            // Sync transactions for all links
            for link in connectedBanks {
                _ = try? await repository.syncTransactions(linkId: link.id)
            }
        } catch {
            handleError(error)
        }
    }
    
    // MARK: - Load Transactions
    func loadTransactions(for accountId: String? = nil) async {
        isLoading = true
        defer { isLoading = false }
        
        do {
            if let accountId = accountId {
                transactions = try await fetchTransactionsUseCase.execute(accountId: accountId)
            } else {
                transactions = try await fetchTransactionsUseCase.getAllTransactions()
            }
        } catch {
            handleError(error)
        }
    }
    
    // MARK: - Get Accounts by Institution
    func getAccountsGroupedByInstitution() -> [String: [BankAccount]] {
        Dictionary(grouping: accounts) { $0.institutionName ?? $0.institution }
    }
    
    // MARK: - Error Handling
    private func handleError(_ error: Error) {
        if let bankingError = error as? BankingError {
            errorMessage = bankingError.errorDescription
        } else {
            errorMessage = error.localizedDescription
        }
        showError = true
    }
}
