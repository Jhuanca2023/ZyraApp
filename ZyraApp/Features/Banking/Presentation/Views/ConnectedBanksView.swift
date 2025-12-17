import SwiftUI

struct ConnectedBanksView: View {
    @StateObject private var viewModel: BankingViewModel
    @State private var showBankSelection = false
    @State private var showDeleteConfirmation = false
    @State private var linkToDelete: BankLink?
    
    @MainActor
    init(viewModel: BankingViewModel? = nil) {
        _viewModel = StateObject(wrappedValue: viewModel ?? BankingViewModel())
    }
    
    var body: some View {
        NavigationView {
            ZStack {
                Color.zyraBackground.ignoresSafeArea()
                
                if viewModel.isLoading {
                    ProgressView()
                        .scaleEffect(1.5)
                } else if viewModel.connectedBanks.isEmpty {
                    // Empty state
                    VStack(spacing: Spacing.large) {
                        Image(systemName: "building.columns")
                            .font(.system(size: 80))
                            .foregroundColor(.gray.opacity(0.5))
                        
                        Text("No tienes bancos conectados")
                            .font(.title2.weight(.semibold))
                        
                        Text("Conecta tus cuentas bancarias para ver tus saldos y movimientos")
                            .font(.body)
                            .foregroundColor(.secondary)
                            .multilineTextAlignment(.center)
                            .padding(.horizontal)
                        
                        PrimaryButton(
                            title: "Conectar banco",
                            icon: "plus.circle.fill",
                            useGradient: true
                        ) {
                            showBankSelection = true
                        }
                        .padding(.horizontal, 40)
                    }
                } else {
                    // Connected banks list
                    ScrollView {
                        VStack(spacing: Spacing.medium) {
                            // Summary card
                            VStack(spacing: Spacing.small) {
                                Text("Saldo total")
                                    .font(.caption)
                                    .foregroundColor(.secondary)
                                
                                Text("S/ \(viewModel.totalBalance, specifier: "%.2f")")
                                    .font(.system(size: 38, weight: .bold, design: .rounded))
                                    .foregroundColor(AppColors.purpleButton)
                                
                                Text("\(viewModel.connectedBanks.count) banco\(viewModel.connectedBanks.count == 1 ? "" : "s") conectado\(viewModel.connectedBanks.count == 1 ? "" : "s")")
                                    .font(.caption)
                                    .foregroundColor(.secondary)
                            }
                            .padding()
                            .frame(maxWidth: .infinity)
                            .background(
                                LinearGradient(
                                    colors: [AppColors.purpleGradientStart.opacity(0.1), AppColors.purpleGradientEnd.opacity(0.1)],
                                    startPoint: .topLeading,
                                    endPoint: .bottomTrailing
                                )
                            )
                            .cornerRadius(Borders.radiusMedium)
                            
                            // Connected banks
                            ForEach(viewModel.connectedBanks) { link in
                                ConnectedBankCard(
                                    link: link,
                                    accounts: viewModel.accounts.filter { $0.linkId == link.id },
                                    onDisconnect: {
                                        linkToDelete = link
                                        showDeleteConfirmation = true
                                    }
                                )
                            }
                        }
                        .padding()
                    }
                    .refreshable {
                        await viewModel.syncAllData()
                    }
                }
            }
            .navigationTitle("Bancos conectados")
            .toolbar {
                if !viewModel.connectedBanks.isEmpty {
                    ToolbarItem(placement: .navigationBarTrailing) {
                        Button {
                            showBankSelection = true
                        } label: {
                            Image(systemName: "plus.circle.fill")
                                .foregroundColor(AppColors.purpleButton)
                        }
                    }
                }
            }
            .alert("¿Desconectar banco?", isPresented: $showDeleteConfirmation) {
                Button("Cancelar", role: .cancel) {}
                Button("Desconectar", role: .destructive) {
                    if let link = linkToDelete {
                        Task {
                            await viewModel.disconnectBank(linkId: link.id)
                        }
                    }
                }
            } message: {
                Text("Se eliminarán todas las cuentas y transacciones asociadas a este banco")
            }
        }
        .sheet(isPresented: $showBankSelection) {
            BankSelectionView(viewModel: viewModel)
        }
        .task {
            await viewModel.loadInitialData()
        }
    }
}

// MARK: - Connected Bank Card
struct ConnectedBankCard: View {
    let link: BankLink
    let accounts: [BankAccount]
    let onDisconnect: () -> Void
    
    @State private var isExpanded = false
    
    var totalBalance: Double {
        accounts.reduce(0.0) { $0 + $1.balance.available }
    }
    
    var body: some View {
        VStack(spacing: 0) {
            // Header
            HStack {
                ZStack {
                    Circle()
                        .fill(link.status == .valid ? Color.green.opacity(0.2) : Color.red.opacity(0.2))
                        .frame(width: 50, height: 50)
                    
                    Image(systemName: "building.columns.fill")
                        .font(.title3)
                        .foregroundColor(link.status == .valid ? .green : .red)
                }
                
                VStack(alignment: .leading, spacing: 4) {
                    Text(link.institutionName)
                        .font(.body.weight(.semibold))
                    
                    HStack(spacing: 8) {
                        Circle()
                            .fill(link.status == .valid ? Color.green : Color.red)
                            .frame(width: 8, height: 8)
                        
                        Text(link.displayStatus)
                            .font(.caption)
                            .foregroundColor(.secondary)
                    }
                }
                
                Spacer()
                
                VStack(alignment: .trailing, spacing: 4) {
                    Text("S/ \(totalBalance, specifier: "%.2f")")
                        .font(.body.weight(.semibold))
                    
                    Text("\(accounts.count) cuenta\(accounts.count == 1 ? "" : "s")")
                        .font(.caption)
                        .foregroundColor(.secondary)
                }
                
                Button {
                    withAnimation {
                        isExpanded.toggle()
                    }
                } label: {
                    Image(systemName: isExpanded ? "chevron.up" : "chevron.down")
                        .foregroundColor(.gray)
                }
            }
            .padding()
            .background(Color(.systemBackground))
            
            // Expanded content: Accounts list
            if isExpanded {
                Divider()
                
                VStack(spacing: Spacing.small) {
                    ForEach(accounts) { account in
                        HStack {
                            VStack(alignment: .leading,spacing: 4) {
                                Text(account.name)
                                    .font(.caption.weight(.medium))
                                
                                Text(account.displayNumber)
                                    .font(.caption2)
                                    .foregroundColor(.secondary)
                            }
                            
                            Spacer()
                            
                            Text("S/ \(account.balance.available, specifier: "%.2f")")
                                .font(.caption.weight(.semibold))
                                .foregroundColor(account.isCredit ? .red : .primary)
                        }
                        .padding(.horizontal)
                        .padding(.vertical, 8)
                    }
                    
                    // Disconnect button
                    Button(role: .destructive) {
                        onDisconnect()
                    } label: {
                        HStack {
                            Image(systemName: "link.badge.minus")
                            Text("Desconectar banco")
                        }
                        .font(.caption.weight(.medium))
                        .foregroundColor(.red)
                    }
                    .padding()
                }
                .background(Color(.systemGray6))
            }
        }
        .cornerRadius(Borders.radiusMedium)
        .shadow(color: .black.opacity(0.05), radius: 5, x: 0, y: 2)
    }
}
