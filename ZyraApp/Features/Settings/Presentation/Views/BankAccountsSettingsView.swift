import SwiftUI
import FirebaseAuth

struct BankAccountsSettingsView: View {
    @StateObject private var viewModel = AccountsViewModel()
    @StateObject private var bankingViewModel = BankingViewModel()
    @StateObject private var widgetManager = FintocWidgetManager()
    @Environment(\.dismiss) private var dismiss
    @State private var showWidget = false
    @State private var widgetToken: String?
    @State private var isLoadingWidget = false
    
    var body: some View {
        ZStack {
            Color(.systemGray6).ignoresSafeArea()
            
            VStack(spacing: 0) {
               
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
                        
                        
                        Button(action: {
                            Task {
                                await openWidget()
                            }
                        }) {
                            HStack {
                                ZStack {
                                    Circle()
                                        .fill(
                                            LinearGradient(
                                                colors: [
                                                    Color(hex: "#45197D"),
                                                    Color(hex: "#5B259F")
                                                ],
                                                startPoint: .topLeading,
                                                endPoint: .bottomTrailing
                                            )
                                        )
                                        .frame(width: 44, height: 44)
                                    
                                    if isLoadingWidget {
                                        ProgressView()
                                            .tint(.white)
                                    } else {
                                        Image(systemName: "plus.circle.fill")
                                            .font(.system(size: 20, weight: .semibold))
                                            .foregroundColor(.white)
                                    }
                                }
                                
                                VStack(alignment: .leading, spacing: 4) {
                                    Text("Conectar Banco")
                                        .font(.system(size: 16, weight: .semibold))
                                        .foregroundColor(.black)
                                    Text("Sincroniza una nueva cuenta bancaria")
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
                        .disabled(isLoadingWidget)
                        
                       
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
        .sheet(isPresented: $showWidget) {
            if let widgetToken {
                FintocWidgetView(
                    widgetToken: widgetToken,
                    onSuccess: { exchangeToken in
                        print("✅ [Settings] Widget succeeded. Exchange token: \(exchangeToken)")
                        Task {
                            do {
                                _ = try await widgetManager.exchange(exchangeToken: exchangeToken)
                            } catch {
                                await MainActor.run {
                                    viewModel.errorMessage = "Error al finalizar conexión con Fintoc: \(error.localizedDescription)"
                                }
                            }
                            await bankingViewModel.syncAllData()
                            await viewModel.loadAccounts()
                            await MainActor.run {
                                showWidget = false
                            }
                        }
                    },
                    onError: { error in
                        print("❌ [Settings] Fintoc Widget error: \(error)")
                        Task { @MainActor in
                            viewModel.errorMessage = error
                            showWidget = false
                            try? await Task.sleep(nanoseconds: 250_000_000)
                        }
                    },
                    onExit: {
                        print("🚪 [Settings] User exited Fintoc Widget")
                        showWidget = false
                    }
                )
            }
        }
    }
    
    private func openWidget() async {
        isLoadingWidget = true
        
        do {
            let token = try await widgetManager.getWidgetToken()
            
            await MainActor.run {
                self.widgetToken = token
                self.showWidget = true
                self.isLoadingWidget = false
            }
        } catch {
            await MainActor.run {
                isLoadingWidget = false
                viewModel.errorMessage = "Error al abrir Fintoc: \(error.localizedDescription)"
            }
        }
    }
}

#Preview {
    BankAccountsSettingsView()
}
