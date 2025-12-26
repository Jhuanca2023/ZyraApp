import Foundation
import FirebaseAuth
import FirebaseFirestore


class BankingRepositoryImpl: BankingRepository {
    private let fintocService = FintocAPIService()
    private let db = Firestore.firestore()
    
    init() {}
    
   
    func createLink(institution: String, credentials: [String: String]) async throws -> BankLink {
        throw BankingError.unknownError("Use Fintoc Widget to connect accounts")
    }
    
    func getLinks() async throws -> [BankLink] {
        guard let _ = Auth.auth().currentUser?.uid else {
            return []
        }
        
        do {
            let fintocLinks = try await fintocService.getLinks()
            
            if fintocLinks.isEmpty {
                return []
            }
            
            let bankLinks = fintocLinks.map { FintocMapper.mapToBankLink($0) }
            
            return bankLinks
        } catch {
            return []
        }
    }
    
    func deleteLink(linkId: String) async throws {
        try await fintocService.deleteLink(linkId: linkId)
    }
    
    
    func getAccounts(linkId: String?) async throws -> [BankAccount] {
        guard let _ = Auth.auth().currentUser?.uid else {
            return []
        }
        
        do {
            if let linkId = linkId {
                let links = try await fintocService.getLinks()
                let institutionName = links.first(where: { $0.id == linkId })?.institution?.name ?? "Banco"
                let fintocAccounts = try await fintocService.getAccounts(linkId: linkId)
                
                let bankAccounts = fintocAccounts.map { 
                    FintocMapper.mapToBankAccount($0, linkId: linkId, institutionName: institutionName)
                }
                
                return bankAccounts
            } else {
                let links = try await fintocService.getLinks()
                var allAccounts: [BankAccount] = []
                
                for link in links {
                    do {
                        let fintocAccounts = try await fintocService.getAccounts(linkId: link.id)
                        let bankAccounts = fintocAccounts.map {
                            FintocMapper.mapToBankAccount($0, linkId: link.id, institutionName: link.institution?.name ?? "Banco")
                        }
                        allAccounts.append(contentsOf: bankAccounts)
                    } catch {
                    }
                }

                return allAccounts
            }
        } catch {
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
    
    
    func getTransactions(accountId: String, dateFrom: Date?, dateTo: Date?) async throws -> [BankTransaction] {
        guard let _ = Auth.auth().currentUser?.uid else {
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
            }
        }

        return allTransactions
    }
    
    
    func getInstitutions(country: String) async throws -> [Institution] {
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
