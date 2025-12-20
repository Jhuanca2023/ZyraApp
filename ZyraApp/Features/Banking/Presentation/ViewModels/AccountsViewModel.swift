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
       
        guard Auth.auth().currentUser != nil else { return }
        
        isLoading = true
        defer { isLoading = false }
        
        do {
           
            let fetchedAccounts = try await repository.getAccounts(linkId: nil)
            self.accounts = fetchedAccounts
        } catch {
            self.errorMessage = "Error cargando cuentas: \(error.localizedDescription)"
        }
    }
    
    func getInstitutionLogo(for institutionName: String?) -> String {
        guard let name = institutionName?.lowercased() else { return "building.columns.circle.fill" }
        
        if name.contains("bcp") { return "b_circle" }
        if name.contains("interbank") { return "i_circle" }
        if name.contains("bbva") { return "b_blue_circle" }
        if name.contains("scotiabank") { return "s_red_circle" }
        
        return "building.columns.circle.fill"
    }
    
    func formatCurrency(_ amount: Double, currency: String) -> String {
        let formatter = NumberFormatter()
        formatter.numberStyle = .currency
        formatter.currencyCode = currency
        return formatter.string(from: NSNumber(value: amount)) ?? "\(currency) \(amount)"
    }
    
    func deleteAllConnectedAccounts() async {
        isLoading = true
        defer { isLoading = false }
        
        do {
          
            let links = try await repository.getLinks()
            
            print("🗑️ [AccountsViewModel] Deleting \(links.count) connected banks...")
            
           
            for (index, link) in links.enumerated() {
                print("   [\(index + 1)/\(links.count)] Deleting link: \(link.institution)")
                
                do {
                    try await repository.deleteLink(linkId: link.id)
                    print("   ✅ Deleted successfully")
                    
                   
                    if index < links.count - 1 {
                        try await Task.sleep(nanoseconds: 2_000_000_000)
                    }
                } catch {
                    print("   ⚠️ Failed to delete link \(link.id): \(error)")
                    
                }
            }
            
            print("✅ [AccountsViewModel] Finished deleting banks")
            
          
            await loadAccounts()
            
        } catch {
            print("❌ [AccountsViewModel] Error deleting accounts: \(error)")
            errorMessage = "Error eliminando cuentas: \(error.localizedDescription)"
        }
    }
}
