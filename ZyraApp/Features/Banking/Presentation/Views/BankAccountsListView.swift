import SwiftUI

struct BankAccountsListView: View {
    @StateObject private var viewModel: BankingViewModel
    @State private var selectedAccount: BankAccount?
    
    @MainActor
    init(viewModel: BankingViewModel? = nil) {
        _viewModel = StateObject(wrappedValue: viewModel ?? BankingViewModel())
    }
    
    var groupedAccounts: [String: [BankAccount]] {
        viewModel.getAccountsGroupedByInstitution()
    }
    
    var body: some View {
        NavigationView {
            ZStack {
                Color.zyraBackground.ignoresSafeArea()
                
                if viewModel.isLoading {
                    ProgressView()
                        .scaleEffect(1.5)
                } else if viewModel.accounts.isEmpty {
                    // Empty state
                    VStack(spacing: Spacing.large) {
                        Image(systemName: "wallet.pass")
                            .font(.system(size: 80))
                            .foregroundColor(.gray.opacity(0.5))
                        
                        Text("No tienes cuentas conectadas")
                            .font(.title2.weight(.semibold))
                        
                        Text("Conecta un banco para ver tus cuentas")
                            .font(.body)
                            .foregroundColor(.secondary)
                    }
                } else {
                    ScrollView {
                        VStack(spacing: Spacing.large) {
                            // Total balance card
                            VStack(spacing: Spacing.small) {
                                Text("Saldo Total")
                                    .font(.caption)
                                    .foregroundColor(.secondary)
                                
                                Text("S/ \(viewModel.totalBalance, specifier: "%.2f")")
                                    .font(.system(size: 42, weight: .bold, design: .rounded))
                                    .foregroundColor(AppColors.titlePurple)
                                
                                Text("\(viewModel.accounts.count) cuenta\(viewModel.accounts.count == 1 ? "" : "s")")
                                    .font(.caption)
                                    .foregroundColor(.secondary)
                            }
                            .padding()
                            .frame(maxWidth: .infinity)
                            .background(
                                RoundedRectangle(cornerRadius: Borders.radiusMedium)
                                    .fill(Color(.systemBackground))
                                    .shadow(color: .black.opacity(0.05), radius: 10, x: 0, y: 2)
                            )
                            
                            // Accounts by institution
                            ForEach(groupedAccounts.keys.sorted(), id: \.self) { institutionName in
                                VStack(alignment: .leading, spacing: Spacing.small) {
                                    Text(institutionName)
                                        .font(.headline)
                                        .padding(.horizontal)
                                    
                                    if let accounts = groupedAccounts[institutionName] {
                                        ForEach(accounts) { account in
                                            BankAccountCardView(account: account)
                                                .padding(.horizontal)
                                                .onTapGesture {
                                                    selectedAccount = account
                                                }
                                        }
                                    }
                                }
                            }
                        }
                        .padding(.vertical)
                    }
                    .refreshable {
                        await viewModel.syncAllData()
                    }
                }
            }
            .navigationTitle("Mis cuentas")
        }
        .task {
            await viewModel.loadInitialData()
        }
    }
}
