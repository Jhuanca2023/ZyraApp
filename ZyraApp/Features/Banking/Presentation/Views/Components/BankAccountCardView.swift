import SwiftUI

struct BankAccountCardView: View {
    let account: BankAccount
    
    var gradientColors: [Color] {
        switch account.accountTypeEnum ?? .other {
        case .savings:
            return [Color(hex: "#667eea"), Color(hex: "#764ba2")]
        case .checking:
            return [Color(hex: "#f093fb"), Color(hex: "#f5576c")]
        case .credit:
            return [Color(hex: "#fa709a"), Color(hex: "#fee140")]
        case .loan, .pension, .other:
            return [AppColors.purpleGradientStart, AppColors.purpleGradientEnd]
        }
    }
    
    var accountTypeDisplay: String {
        switch account.accountTypeEnum {
        case .checking:
            return "Cuenta Corriente"
        case .savings:
            return "Cuenta de Ahorros"
        case .credit:
            return "Tarjeta de Crédito"
        case .loan:
            return "Préstamo"
        case .pension:
            return "Cuenta de Pensión"
        case .other:
            return "Otra"
        case .none:
            return account.accountType.replacingOccurrences(of: "_", with: " ").capitalized
        }
    }
    
    var body: some View {
        ZStack {
            // Background gradient
            LinearGradient(
                colors: gradientColors,
                startPoint: .topLeading,
                endPoint: .bottomTrailing
            )
            
            VStack(alignment: .leading, spacing: Spacing.medium) {
                // Header
                HStack {
                    VStack(alignment: .leading, spacing: 4) {
                        Text(account.institutionName ?? account.institution)
                            .font(.caption.weight(.semibold))
                            .foregroundColor(.white.opacity(0.9))
                        
                        Text(accountTypeDisplay)
                            .font(.caption2)
                            .foregroundColor(.white.opacity(0.7))
                    }
                    
                    Spacer()
                    
                    Image(systemName: account.isCredit ? "creditcard.fill" : "building.columns.fill")
                        .font(.title2)
                        .foregroundColor(.white.opacity(0.9))
                }
                
                Spacer()
                
                // Account number
                Text(account.displayNumber)
                    .font(.caption)
                    .foregroundColor(.white.opacity(0.8))
                    .tracking(2)
                
                // Balance
                VStack(alignment: .leading, spacing: 4) {
                    Text(account.isCredit ? "Disponible" : "Saldo")
                        .font(.caption2)
                        .foregroundColor(.white.opacity(0.7))
                    
                    HStack(alignment: .firstTextBaseline, spacing: 4) {
                        Text(account.currency)
                            .font(.caption.weight(.semibold))
                            .foregroundColor(.white)
                        
                        Text("\(account.displayBalance, specifier: "%.2f")")
                            .font(.title2.weight(.bold))
                            .foregroundColor(.white)
                    }
                    
                    if account.isCredit, let limit = account.balance.limit {
                        Text("Límite: \(account.currency) \(limit, specifier: "%.2f")")
                            .font(.caption2)
                            .foregroundColor(.white.opacity(0.7))
                    }
                }
            }
            .padding(Spacing.medium)
        }
        .frame(height: 200)
        .cornerRadius(Borders.radiusMedium)
        .shadow(color: gradientColors[0].opacity(0.3), radius: 10, x: 0, y: 5)
    }
}

// MARK: - Preview
#if DEBUG
struct BankAccountCardView_Previews: PreviewProvider {
    static var previews: some View {
        VStack(spacing: Spacing.medium) {
            ForEach(BankAccount.mockAccounts) { account in
                BankAccountCardView(account: account)
            }
        }
        .padding()
        .background(Color.zyraBackground)
    }
}
#endif
