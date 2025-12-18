import SwiftUI

struct BankAccountsSettingsView: View {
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
                    
                    Spacer()
                    
                    Text("Cuentas Conectadas")
                        .font(.system(size: 24, weight: .bold))
                        .foregroundColor(.black)
                    
                    Spacer()
                    
                    Color.clear.frame(width: 36, height: 36)
                }
                .padding(.horizontal, 20)
                .padding(.top, 20)
                .padding(.bottom, 30)
                
                ScrollView(showsIndicators: false) {
                    VStack(spacing: 20) {
                        
                        // Connected accounts count
                        if !viewModel.accounts.isEmpty {
                            HStack {
                                VStack(alignment: .leading, spacing: 4) {
                                    Text("\(viewModel.accounts.count)")
                                        .font(.system(size: 32, weight: .bold))
                                        .foregroundColor(Color(hex: "#5B259F"))
                                    Text("Cuentas conectadas")
                                        .font(.system(size: 14))
                                        .foregroundColor(.gray)
                                }
                                Spacer()
                            }
                            .padding()
                            .background(Color.white)
                            .cornerRadius(12)
                        }
                        
                        // View all accounts button
                        if !viewModel.accounts.isEmpty {
                            NavigationLink(destination: AccountsListView()) {
                                HStack {
                                    ZStack {
                                        Circle()
                                            .fill(Color(hex: "#5B259F").opacity(0.1))
                                            .frame(width: 44, height: 44)
                                        
                                        Image(systemName: "building.columns")
                                            .font(.system(size: 18, weight: .semibold))
                                            .foregroundColor(Color(hex: "#5B259F"))
                                    }
                                    
                                    VStack(alignment: .leading, spacing: 4) {
                                        Text("Ver mis cuentas")
                                            .font(.system(size: 16, weight: .semibold))
                                            .foregroundColor(.black)
                                        Text("Administra tus cuentas conectadas")
                                            .font(.system(size: 14))
                                            .foregroundColor(.gray)
                                    }
                                    
                                    Spacer()
                                    
                                    Image(systemName: "chevron.right")
                                        .font(.system(size: 14))
                                        .foregroundColor(.gray)
                                }
                                .padding()
                                .background(Color.white)
                                .cornerRadius(12)
                            }
                        }
                        
                        // Development tools section
                        #if DEBUG
                        VStack(spacing: 12) {
                            HStack {
                                Text("Herramientas de Desarrollo")
                                    .font(.system(size: 12, weight: .semibold))
                                    .foregroundColor(.gray)
                                    .textCase(.uppercase)
                                Spacer()
                            }
                            
                            Button(action: {
                                viewModel.showDeleteAllAlert = true
                            }) {
                                HStack {
                                    ZStack {
                                        Circle()
                                            .fill(Color.red.opacity(0.1))
                                            .frame(width: 44, height: 44)
                                        
                                        Image(systemName: "trash.fill")
                                            .font(.system(size: 18, weight: .semibold))
                                            .foregroundColor(.red)
                                    }
                                    
                                    VStack(alignment: .leading, spacing: 4) {
                                        Text("Limpiar Sandbox")
                                            .font(.system(size: 16, weight: .semibold))
                                            .foregroundColor(.black)
                                        Text("Elimina todas las cuentas de prueba")
                                            .font(.system(size: 14))
                                            .foregroundColor(.gray)
                                    }
                                    
                                    Spacer()
                                    
                                    Image(systemName: "chevron.right")
                                        .font(.system(size: 14))
                                        .foregroundColor(.gray)
                                }
                                .padding()
                                .background(Color.white)
                                .cornerRadius(12)
                            }
                        }
                        .padding(.top, 20)
                        #endif
                    }
                    .padding(.horizontal, 20)
                    .padding(.bottom, 40)
                }
            }
        }
        .navigationBarHidden(true)
        .onAppear {
            Task {
                await viewModel.loadAccounts()
            }
        }
        .alert("Eliminar todas las cuentas", isPresented: $viewModel.showDeleteAllAlert) {
            Button("Cancelar", role: .cancel) { }
            Button("Eliminar Todo", role: .destructive) {
                Task {
                    await viewModel.deleteAllConnectedAccounts()
                }
            }
        } message: {
            Text("Esto eliminará todas las cuentas del sandbox (toma ~20 segundos). Si falla por rate limiting, espera 1 minuto e intenta de nuevo.")
        }
        .alert("Error", isPresented: Binding(
            get: { viewModel.errorMessage != nil },
            set: { if !$0 { viewModel.errorMessage = nil } }
        )) {
            Button("OK") {
                viewModel.errorMessage = nil
            }
        } message: {
            if let error = viewModel.errorMessage {
                Text(error)
            }
        }
    }
}

#Preview {
    BankAccountsSettingsView()
}
