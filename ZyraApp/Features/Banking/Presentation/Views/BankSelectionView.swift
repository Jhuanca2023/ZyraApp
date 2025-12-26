import SwiftUI
import FirebaseAuth
import FirebaseFirestore

struct BankSelectionView: View {
    @StateObject private var localViewModel = BankingViewModel()
    var sharedViewModel: BankingViewModel?
    @Environment(\.dismiss) private var dismiss
    @State private var showWidget = false
    @State private var widgetToken: String?
    @StateObject private var widgetManager = FintocWidgetManager()
    private let fintocConfig = FintocConfig.shared
    
    private var viewModel: BankingViewModel {
        sharedViewModel ?? localViewModel
    }
    
    private var showErrorBinding: Binding<Bool> {
        Binding(
            get: { self.viewModel.showError },
            set: { self.viewModel.showError = $0 }
        )
    }
    
    @MainActor
    init(viewModel: BankingViewModel? = nil) {
        self.sharedViewModel = viewModel
    }
    
    var body: some View {
        ZStack {
            Color.white.ignoresSafeArea()
            
            VStack(spacing: 24) {
                Spacer()
                
            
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
                        .frame(width: 100, height: 100)
                    
                    if viewModel.isLoading {
                        ProgressView()
                            .tint(.white)
                            .scaleEffect(1.5)
                    } else {
                        Image(systemName: "building.columns.fill")
                            .font(.system(size: 50))
                            .foregroundColor(.white)
                    }
                }
                
               
                Text(viewModel.isLoading ? "Conectando..." : "Conecta tu banco")
                    .font(.system(size: 28, weight: .bold))
                    .foregroundColor(.black)
                
                
                Text("Selecciona qué banco deseas conectar")
                    .font(.system(size: 16))
                    .foregroundColor(.gray)
                    .multilineTextAlignment(.center)
                    .padding(.horizontal, 40)
                
              
                VStack(spacing: 12) {
                    Text(fintocConfig.country.lowercased() == "cl" ? "🇨🇱 Bancos Chilenos" : "🇵🇪 Bancos Peruanos")
                        .font(.system(size: 14, weight: .semibold))
                        .foregroundColor(Color(hex: "#5B259F"))
                    
                    HStack(spacing: 16) {
                        BankBadge(name: "BCP")
                        BankBadge(name: "Interbank")
                        BankBadge(name: "BBVA")
                    }
                    
                    Text("Conecta de forma segura con Fintoc")
                        .font(.system(size: 12))
                        .foregroundColor(.gray)
                }
                .padding(.top, 8)
                
                Spacer()
                
              
                PrimaryButton(
                    title: viewModel.isLoading ? "Conectando..." : "Conectar Banco",
                    isEnabled: !viewModel.isLoading,
                    isLoading: viewModel.isLoading,
                    useGradient: true
                ) {
                    Task {
                        await openWidget()
                    }
                }
                .padding(.horizontal, 24)
                .padding(.bottom, 40)
                
                
                HStack(spacing: 8) {
                    Image(systemName: "lock.shield.fill")
                        .foregroundColor(Color(hex: "#5B259F"))
                    Text("Conexión segura y encriptada")
                        .font(.system(size: 12))
                        .foregroundColor(.gray)
                }
                .padding(.bottom, 20)
            }
        }
        .navigationTitle("Conectar Banco")
        .navigationBarTitleDisplayMode(.inline)
        .navigationBarBackButtonHidden(true)
        .toolbar {
            ToolbarItem(placement: .navigationBarLeading) {
                BackButton(action: { dismiss() })
            }
        }
        .alert("Error", isPresented: showErrorBinding) {
            Button("OK") {}
        } message: {
            Text(viewModel.errorMessage ?? "Error")
        }
        .sheet(isPresented: $showWidget) {
            if let widgetToken {
                FintocWidgetView(
                    widgetToken: widgetToken,
                    onSuccess: { exchangeToken in
                        print("✅ [Fintoc Widget] Widget succeeded. Exchange token: \(exchangeToken)")
                        Task {
                            do {
                                _ = try await widgetManager.exchange(exchangeToken: exchangeToken)
                            } catch {
                                await MainActor.run {
                                    viewModel.errorMessage = "Error al finalizar conexión con Fintoc: \(error.localizedDescription)"
                                }
                            }
                            await viewModel.syncAllData()
                            await MainActor.run {
                                showWidget = false
                                dismiss()
                            }
                        }
                    },
                    onError: { error in
                        print("❌ [Fintoc Widget] Error: \(error)")
                        Task { @MainActor in
                            viewModel.errorMessage = error
                            showWidget = false
                            try? await Task.sleep(nanoseconds: 250_000_000)
                            viewModel.showError = true
                        }
                    },
                    onExit: {
                        print("🚪 [Fintoc Widget] User exited")
                        showWidget = false
                    }
                )
            }
        }
    }
    
    private func openWidget() async {
        viewModel.isLoading = true
        
        do {
            let token = try await widgetManager.getWidgetToken()
            
            await MainActor.run {
                self.widgetToken = token
                self.showWidget = true
                self.viewModel.isLoading = false
            }
        } catch {
            await MainActor.run {
                viewModel.isLoading = false
                viewModel.errorMessage = "Error al abrir Fintoc: \(error.localizedDescription)"
                viewModel.showError = true
            }
        }
    }
}


struct BankBadge: View {
    let name: String
    
    var body: some View {
        Text(name)
            .font(.system(size: 12, weight: .medium))
            .foregroundColor(Color(hex: "#5B259F"))
            .padding(.horizontal, 12)
            .padding(.vertical, 6)
            .background(Color(hex: "#5B259F").opacity(0.1))
            .cornerRadius(12)
    }
}

struct InstructionRow: View {
    let number: String
    let text: String
    
    var body: some View {
        HStack(alignment: .top, spacing: 8) {
            Text(number)
                .font(.system(size: 12, weight: .bold))
                .foregroundColor(.white)
                .frame(width: 20, height: 20)
                .background(Color(hex: "#5B259F"))
                .cornerRadius(10)
            
            Text(text)
                .font(.system(size: 12))
                .foregroundColor(.black)
                .fixedSize(horizontal: false, vertical: true)
            
            Spacer()
        }
    }
}

