import Foundation
import Combine
import FirebaseAuth

@MainActor
class AccountsViewModel: ObservableObject {
    @Published var accounts: [BankAccount] = []
    @Published var isLoading = false
    @Published var errorMessage: String?
    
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
}
