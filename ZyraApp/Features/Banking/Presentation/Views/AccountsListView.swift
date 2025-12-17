import SwiftUI

struct AccountsListView: View {
    @StateObject private var viewModel = AccountsViewModel()
    @Environment(\.dismiss) private var dismiss
    
    var body: some View {
        ZStack {
            Color(.systemGray6).ignoresSafeArea()
            
            VStack(spacing: 0) {
                // Header
                HStack {
                    BackButton(action: {
                        dismiss()
                    })
                    
                    Text("Mis Cuentas")
                        .font(.title2)
                        .fontWeight(.bold)
                        .frame(maxWidth: .infinity, alignment: .leading)
                        .padding(.leading, 8)
                    
                    Spacer()
                    
                    // Add Account Button
                    NavigationLink(destination: BankSelectionView()) {
                        Image(systemName: "plus.circle.fill")
                            .font(.system(size: 28))
                            .foregroundColor(Color(hex: "#5B259F"))
                    }
                }
                .padding(.horizontal, 20)
                .padding(.top, 20)
                .padding(.bottom, 10)
                
                if viewModel.isLoading {
                    Spacer()
                    ProgressView()
                    Spacer()
                } else if viewModel.accounts.isEmpty {
                    VStack(spacing: 20) {
                        Spacer()
                        Image(systemName: "building.columns")
                            .font(.system(size: 60))
                            .foregroundColor(.gray.opacity(0.5))
                        
                        Text("No tienes cuentas conectadas")
                            .font(.headline)
                            .foregroundColor(.gray)
                        
                        NavigationLink(destination: BankSelectionView()) {
                            Text("Conectar banco")
                                .font(.headline)
                                .foregroundColor(.white)
                                .padding()
                                .frame(width: 200)
                                .background(Color(hex: "#5B259F"))
                                .cornerRadius(12)
                        }
                        Spacer()
                    }
                } else {
                    ScrollView {
                        LazyVStack(spacing: 16) {
                            ForEach(viewModel.accounts, id: \.id) { account in
                                AccountRow(
                                    account: account,
                                    logoName: viewModel.getInstitutionLogo(for: account.institutionName)
                                )
                            }
                        }
                        .padding(20)
                    }
                    .refreshable {
                        await viewModel.loadAccounts()
                    }
                }
            }
        }
        .navigationBarHidden(true)
        .onAppear {
            Task {
                await viewModel.loadAccounts()
            }
        }
    }
}

#Preview {
    AccountsListView()
}
