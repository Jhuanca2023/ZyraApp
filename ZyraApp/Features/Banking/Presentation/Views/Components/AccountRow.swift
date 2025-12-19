                                                   import SwiftUI

struct AccountRow: View {
    let account: BankAccount
    let logoName: String
    
    var body: some View {
        HStack(spacing: 16) {
            // Logo
            ZStack {
                Circle()
                    .fill(Color.gray.opacity(0.1))
                    .frame(width: 48, height: 48)
                
                // If using SF Symbols for fallback
                if logoName == "building.columns.circle.fill" {
                    Image(systemName: logoName)
                        .font(.system(size: 24))
                        .foregroundColor(.blue)
                } else {
                    // Placeholder for asset images
                    // In a real app, use Image(logoName) if assets exist
                    Text(String((account.institutionName ?? account.institution).prefix(1)))
                        .font(.title2)
                        .fontWeight(.bold)
                        .foregroundColor(.blue)
                }
            }
            
            VStack(alignment: .leading, spacing: 4) {
                Text(account.name)
                    .font(.headline)
                    .foregroundColor(.primary)
                
                Text(account.institutionName ?? account.institution)
                    .font(.caption)
                    .foregroundColor(.gray)
                
                Text("•••• \(String(account.number.suffix(4)))")
                    .font(.caption2)
                    .foregroundColor(.gray)
            }
            
            Spacer()
            
            VStack(alignment: .trailing, spacing: 4) {
                Text(formatCurrency(account.balance.current, currency: account.currency))
                    .font(.system(size: 16, weight: .bold))
                    .foregroundColor(account.balance.current >= 0 ? .green : .red)
                
                Text(account.accountType.replacingOccurrences(of: "_", with: " ").capitalized)
                    .font(.caption2)
                    .padding(.horizontal, 8)
                    .padding(.vertical, 2)
                    .background(Color.gray.opacity(0.1))
                    .cornerRadius(8)
            }
        }
        .padding()
        .background(Color.white)
        .cornerRadius(16)
        .shadow(color: Color.black.opacity(0.05), radius: 5, x: 0, y: 2)
    }
    
    private func formatCurrency(_ amount: Double, currency: String) -> String {
        let formatter = NumberFormatter()
        formatter.numberStyle = .currency
        formatter.currencyCode = currency
        return formatter.string(from: NSNumber(value: amount)) ?? "\(currency) \(amount)"
    }
}
