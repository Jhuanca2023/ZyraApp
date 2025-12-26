import Foundation
import SwiftUI

struct FintocMapper {
    
    // MARK: - Link Mapping
    
    static func mapToBankLink(_ fintocLink: FintocLink) -> BankLink {
        let status: LinkStatus
        switch fintocLink.status?.lowercased() {
        case "valid", "active":
            status = .valid
        case "invalid":
            status = .invalid
        case "token_required":
            status = .tokenRequired
        default:
            status = .valid
        }
        
        return BankLink(
            id: fintocLink.id,
            institution: fintocLink.institution?.id ?? "unknown",
            institutionName: fintocLink.institution?.name ?? "Banco Desconocido",
            institutionType: "bank",
            accessMode: .recurrent,
            status: status,
            createdAt: parseDate(fintocLink.createdAt ?? "") ?? Date(),
            createdBy: "fintoc_user",
            lastAccessedAt: Date(),
            externalId: fintocLink.id,
            refreshRate: "24h"
        )
    }
    
    // MARK: - Account Mapping
    
    static func mapToBankAccount(_ fintocAccount: FintocAccount, linkId: String, institutionName: String) -> BankAccount {
        let accountType = mapAccountType(fintocAccount.type)
        let category = accountType == "credit_card" ? "LIABILITY" : "ASSET"
        
        return BankAccount(
            id: "fintoc_\(fintocAccount.id)",
            linkId: linkId,
            institution: "fintoc",
            institutionName: institutionName,
            name: fintocAccount.name,
            number: fintocAccount.number,
            accountType: accountType,
            accountCategory: category,
            balance: BankAccount.Balance(
                current: fintocAccount.balance.current ?? 0,
                available: fintocAccount.balance.available ?? fintocAccount.balance.current ?? 0,
                limit: fintocAccount.balance.limit
            ),
            currency: fintocAccount.currency,
            lastUpdate: parseDate(fintocAccount.refreshedAt ?? "") ?? Date(),
            publicIdentificationName: "Número de cuenta",
            publicIdentificationValue: fintocAccount.number,
            agency: nil,
            checkDigit: nil,
            internalIdentification: fintocAccount.id,
            collectedAt: Date(),
            createdAt: Date()
        )
    }
    
    // MARK: - Transaction Mapping
    
    static func mapToBankTransaction(_ fintocTransaction: FintocTransaction, accountId: String) -> BankTransaction {
        let type: TransactionType = fintocTransaction.amount >= 0 ? .inflow : .outflow
        let status: TransactionStatus = fintocTransaction.pending == true ? .pending : .processed
        
        let transactionDate = parseDate(fintocTransaction.transactionDate ?? fintocTransaction.postDate ?? "") ?? Date()

        let categorization = SmartCategorizationService.shared.categorize(
            description: fintocTransaction.description,
            merchantName: nil,
            originalCategory: nil
        )
        
        return BankTransaction(
            id: "fintoc_\(fintocTransaction.id)",
            accountId: accountId,
            amount: abs(fintocTransaction.amount),
            description: fintocTransaction.description,
            merchant: nil,
            internalIdentification: fintocTransaction.id,
            collectedAt: Date(),
            transactedAt: transactionDate,
            localCurrencyAmount: abs(fintocTransaction.amount),
            type: type,
            status: status,
            category: categorization.category,
            subcategory: nil,
            categoryId: nil,
            valueDate: transactionDate,
            accountingDate: transactionDate,
            createdAt: Date(),
            balance: nil,
            currency: fintocTransaction.currency,
            reference: fintocTransaction.id,
            observations: nil
        )
    }
    
    // MARK: - Helper Methods
    
    private static func mapAccountType(_ fintocType: String) -> String {
        switch fintocType.lowercased() {
        case "checking_account", "cuenta_corriente":
            return "checking"
        case "savings_account", "cuenta_de_ahorro":
            return "savings"
        case "credit_card", "tarjeta_de_credito":
            return "credit_card"
        case "investment_account":
            return "investment"
        default:
            return "checking"
        }
    }
    
    private static func categorizeTransaction(_ description: String) -> String? {
        let desc = description.lowercased()
        
        if desc.contains("uber") || desc.contains("taxi") || desc.contains("cabify") {
            return "Transporte"
        } else if desc.contains("netflix") || desc.contains("spotify") || desc.contains("disney") {
            return "Entretenimiento"
        } else if desc.contains("supermercado") || desc.contains("tottus") || desc.contains("wong") || desc.contains("plaza vea") {
            return "Supermercado"
        } else if desc.contains("restaurante") || desc.contains("restaurant") {
            return "Restaurantes"
        } else if desc.contains("transferencia") || desc.contains("transfer") {
            return "Transferencias"
        }
        
        return nil
    }
    
    private static func parseDate(_ dateString: String) -> Date? {
        let formatter = ISO8601DateFormatter()
        formatter.formatOptions = [.withInternetDateTime, .withFractionalSeconds]
        
        if let date = formatter.date(from: dateString) {
            return date
        }
        
        formatter.formatOptions = [.withInternetDateTime]
        if let date = formatter.date(from: dateString) {
            return date
        }
        
        let simpleDateFormatter = DateFormatter()
        simpleDateFormatter.dateFormat = "yyyy-MM-dd"
        return simpleDateFormatter.date(from: dateString)
    }
}
