import Foundation
import Combine
import FirebaseAuth

@MainActor
class AccountsViewModel: ObservableObject {
    @Published var accounts: [BankAccount] = []
    @Published var isLoading = false
    @Published var errorMessage: String?
    @Published var showDeleteAllAlert = false
    
    private let repository: BankingRepository
    
    init(repository: BankingRepository = BankingRepositoryImpl()) {
        self.repository = repository
    }
    
    func loadAccounts() async {
        // Only load if user is logged in
        guard Auth.auth().currentUser != nil else { return }
        
        isLoading = true
        defer { isLoading = false }
        
        do {
            // Fetch all accounts (linkId: nil gets all)
            let fetchedAccounts = try await repository.getAccounts(linkId: nil)
            self.accounts = fetchedAccounts
        } catch {
            self.errorMessage = "Error cargando cuentas: \(error.localizedDescription)"
        }
    }
    
    func getInstitutionLogo(for institutionName: String?) -> String {
        guard let name = institutionName?.lowercased() else { return "building.columns.circle.fill" }
        
        if name.contains("bcp") { return "b_circle" } // Asset name or system name fallback
        if name.contains("interbank") { return "i_circle" }
        if name.contains("bbva") { return "b_blue_circle" }
        if name.contains("scotiabank") { return "s_red_circle" }
        
        return "building.columns.circle.fill" // SF Symbol fallback
    }
    
    func formatCurrency(_ amount: Double, currency: String) -> String {
        let formatter = NumberFormatter()
        formatter.numberStyle = .currency
        formatter.currencyCode = currency
        return formatter.string(from: NSNumber(value: amount)) ?? "\(currency) \(amount)"
    }
    
    // MARK: - Delete All Accounts (for Sandbox Development)
    func deleteAllConnectedAccounts() async {
        isLoading = true
        defer { isLoading = false }
        
        do {
            // Get all links
            let links = try await repository.getLinks()
            
            print("🗑️ [AccountsViewModel] Deleting \(links.count) connected banks...")
            
            // Delete each link with delay to avoid rate limiting
            for (index, link) in links.enumerated() {
                print("   [\(index + 1)/\(links.count)] Deleting link: \(link.institution ?? "Unknown")")
                
                do {
                    try await repository.deleteLink(linkId: link.id)
                    print("   ✅ Deleted successfully")
                    
                    // Add delay between deletions to avoid rate limiting (429)
                    if index < links.count - 1 {
                        try await Task.sleep(nanoseconds: 2_000_000_000) // 2 second delay
                    }
                } catch {
                    print("   ⚠️ Failed to delete link \(link.id): \(error)")
                    // Continue with next link even if one fails
                }
            }
            
            print("✅ [AccountsViewModel] Finished deleting banks")
            
            // Reload accounts to reflect changes
            await loadAccounts()
            
        } catch {
            print("❌ [AccountsViewModel] Error deleting accounts: \(error)")
            errorMessage = "Error eliminando cuentas: \(error.localizedDescription)"
        }
    }
}
