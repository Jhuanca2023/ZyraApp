import SwiftUI
import FirebaseAuth
import FirebaseFirestore

struct BankSelectionView: View {
    @StateObject private var localViewModel = BankingViewModel()
    var sharedViewModel: BankingViewModel?
    @Environment(\.dismiss) private var dismiss
    @State private var showWidget = false
    @State private var widgetURL: URL?
    @StateObject private var widgetManager = FintocWidgetManager()
    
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
                
                // Icon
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
                
                // Title
                Text(viewModel.isLoading ? "Conectando..." : "Conecta tu banco")
                    .font(.system(size: 28, weight: .bold))
                    .foregroundColor(.black)
                
                // Description
                Text("Selecciona qué banco deseas conectar")
                    .font(.system(size: 16))
                    .foregroundColor(.gray)
                    .multilineTextAlignment(.center)
                    .padding(.horizontal, 40)
                
                // Banks info
                VStack(spacing: 12) {
                    Text("🇵🇪 Bancos Peruanos")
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
                
                // Connect button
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
                
                // Security notice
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
            if let url = widgetURL {
                FintocWidgetView(
                    url: url,
                    onSuccess: { linkId in
                        print("✅ [Fintoc Widget] Account linked successfully: \(linkId)")
                        Task {
                            await viewModel.syncAllData()
                            await MainActor.run {
                                showWidget = false
                                dismiss()
                            }
                        }
                    },
                    onError: { error in
                        print("❌ [Fintoc Widget] Error: \(error)")
                        viewModel.errorMessage = error
                        viewModel.showError = true
                        showWidget = false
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
            let url = try await widgetManager.getWidgetURL()
            
            await MainActor.run {
                self.widgetURL = url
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

// MARK: - Bank Badge Component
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

// MARK: - Instruction Row Component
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

