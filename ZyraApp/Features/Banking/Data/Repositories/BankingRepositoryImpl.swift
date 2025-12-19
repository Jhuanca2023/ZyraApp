import Foundation
import FirebaseAuth
import FirebaseFirestore

// MARK: - Banking Repository Implementation
class BankingRepositoryImpl: BankingRepository {
    private let fintocService = FintocAPIService()
    private let db = Firestore.firestore()
    
    init() {}
    
    // MARK: - Links
    func createLink(institution: String, credentials: [String: String]) async throws -> BankLink {
        print("🔗 [BankingRepository] Creating link with Fintoc (via Widget)")
        throw BankingError.unknownError("Use Fintoc Widget to connect accounts")
    }
    
    func getLinks() async throws -> [BankLink] {
        guard let userId = Auth.auth().currentUser?.uid else {
            print("⚠️ [BankingRepository] No authenticated user")
            return []
        }
        
        do {
            let fintocLinks = try await fintocService.getLinks()
            
            if fintocLinks.isEmpty {
                print("ℹ️ [BankingRepository] No links found - user needs to connect via Fintoc Widget")
                return []
            }
            
            let bankLinks = fintocLinks.map { FintocMapper.mapToBankLink($0) }
            
            print("✅ [BankingRepository] Fetched \(bankLinks.count) links from Fintoc")
            return bankLinks
        } catch {
            print("⚠️ [BankingRepository] Error fetching links: \(error.localizedDescription)")
            return []
        }
    }
    
    func deleteLink(linkId: String) async throws {
        print("🗑️ [BankingRepository] Deleting link: \(linkId)")
        try await fintocService.deleteLink(linkId: linkId)
        print("✅ [BankingRepository] Link deleted successfully")
    }
    
    // MARK: - Accounts
    func getAccounts(linkId: String?) async throws -> [BankAccount] {
        guard let userId = Auth.auth().currentUser?.uid else {
            print("⚠️ [BankingRepository] No authenticated user")
            return []
        }
        
        do {
            if let linkId = linkId {
                let fintocLink = try await fintocService.getLink(linkId: linkId)
                let fintocAccounts = try await fintocService.getAccounts(linkId: linkId)
                
                let bankAccounts = fintocAccounts.map { 
                    FintocMapper.mapToBankAccount($0, linkId: linkId, institutionName: fintocLink.institution?.name ?? "Banco")
                }
                
                print("✅ [BankingRepository] Fetched \(bankAccounts.count) accounts from Fintoc")
                return bankAccounts
            } else {
                let links = try await fintocService.getLinks()
                var allAccounts: [BankAccount] = []
                
                for link in links {
                    let fintocAccounts = try await fintocService.getAccounts(linkId: link.id)
                    let bankAccounts = fintocAccounts.map {
                        FintocMapper.mapToBankAccount($0, linkId: link.id, institutionName: link.institution?.name ?? "Banco")
                    }
                    allAccounts.append(contentsOf: bankAccounts)
                }
                
                print("✅ [BankingRepository] Fetched \(allAccounts.count) accounts from Fintoc")
                return allAccounts
            }
        } catch {
            print("⚠️ [BankingRepository] Error fetching accounts: \(error.localizedDescription)")
            return []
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
        guard let userId = Auth.auth().currentUser?.uid else {
            print("⚠️ [BankingRepository] No authenticated user")
            return []
        }
        
        let fintocAccountId = accountId.replacingOccurrences(of: "fintoc_", with: "")
        
        let accounts = try await getAccounts(linkId: nil)
        guard let account = accounts.first(where: { $0.id == accountId }) else {
            throw BankingError.accountNotFound
        }
        
        let dateFormatter = DateFormatter()
        dateFormatter.dateFormat = "yyyy-MM-dd"
        
        let sinceString = dateFrom.map { dateFormatter.string(from: $0) }
        let untilString = dateTo.map { dateFormatter.string(from: $0) }
        
        let fintocTransactions = try await fintocService.getTransactions(
            linkId: account.linkId,
            accountId: fintocAccountId,
            since: sinceString,
            until: untilString
        )
        
        let mappedTransactions = fintocTransactions.map {
            FintocMapper.mapToBankTransaction($0, accountId: accountId)
        }
        
        print("✅ [BankingRepository] Fetched \(mappedTransactions.count) transactions from Fintoc")
        return mappedTransactions
    }
    
    func syncTransactions(linkId: String) async throws -> [BankTransaction] {
        let accounts = try await getAccounts(linkId: linkId)
        
        var allTransactions: [BankTransaction] = []
        
        for account in accounts {
            do {
                let transactions = try await getTransactions(
                    accountId: account.id,
                    dateFrom: Calendar.current.date(byAdding: .day, value: -90, to: Date()),
                    dateTo: Date()
                )
                allTransactions.append(contentsOf: transactions)
            } catch {
                print("⚠️ [BankingRepository] Error fetching transactions for account \(account.id): \(error.localizedDescription)")
            }
        }
        
        print("✅ [BankingRepository] Synced \(allTransactions.count) transactions for link \(linkId)")
        return allTransactions
    }
    
    // MARK: - Institutions
    func getInstitutions(country: String) async throws -> [Institution] {
        print("🏦 [BankingRepository] Returning Peruvian institutions for Fintoc")
        
        return Institution.peruanInstitutions
    }
    
    func getInstitution(code: String) async throws -> Institution {
        let institutions = try await getInstitutions(country: "PE")
        guard let institution = institutions.first(where: { $0.code == code }) else {
            throw BankingError.institutionNotAvailable
        }
        return institution
    }
}
