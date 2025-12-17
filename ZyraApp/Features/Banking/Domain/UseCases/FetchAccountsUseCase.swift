import Foundation

// MARK: - Fetch Accounts Use Case
class FetchAccountsUseCase {
    private let repository: BankingRepository
    
    init(repository: BankingRepository) {
        self.repository = repository
    }
    
    func execute(linkId: String? = nil) async throws -> [BankAccount] {
        let accounts = try await repository.getAccounts(linkId: linkId)
        return accounts.sorted { $0.balance.available > $1.balance.available }
    }
    
    func getTotalBalance() async throws -> Double {
        let accounts = try await repository.getAccounts(linkId: nil)
        return accounts.reduce(0.0) { total, account in
            switch account.accountCategory {
            case .asset:
                return total + account.balance.available
            case .liability:
                return total - abs(account.balance.current)
            }
        }
    }
    
    func getAccountsByInstitution() async throws -> [String: [BankAccount]] {
        let accounts = try await repository.getAccounts(linkId: nil)
        return Dictionary(grouping: accounts) { $0.institutionName }
    }
}
