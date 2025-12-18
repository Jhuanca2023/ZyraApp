import SwiftUI
import SafariServices
import FirebaseAuth
import FirebaseFirestore

struct BankSelectionView: View {
    @StateObject private var localViewModel = BankingViewModel()
    var sharedViewModel: BankingViewModel?
    @Environment(\.dismiss) private var dismiss
    @State private var showWidget = false
    @State private var widgetURL: URL? = nil
    @State private var showCancelAlert = false
    @State private var initialLinkCount = 0
    @State private var showMockBankPicker = false
    
    private let config = BelvoConfig.shared
    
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
                VStack(spacing: 8) {
                    Text(viewModel.isLoading ? "Se abrirá Safari en un momento..." : (config.isMockMode ? "Selecciona qué banco deseas conectar" : "Conecta bancos de prueba del sandbox de Belvo para testing"))
                        .font(.system(size: 16))
                        .foregroundColor(.gray)
                        .multilineTextAlignment(.center)
                        .padding(.horizontal, 40)
                    
                    if viewModel.isLoading {
                        Text("⚠️ NO cierres Safari hasta completar la conexión")
                            .font(.system(size: 14, weight: .semibold))
                            .foregroundColor(.orange)
                            .multilineTextAlignment(.center)
                            .padding(.horizontal, 40)
                            .padding(.top, 4)
                    }
                }
                
                // Banks info and instructions
                if !viewModel.isLoading {
                    VStack(spacing: 12) {
                        Text("🧪 Modo Sandbox - Bancos de Prueba")
                            .font(.system(size: 14, weight: .semibold))
                            .foregroundColor(.orange)
                        
                        HStack(spacing: 16) {
                            BankBadge(name: "Erebor")
                            BankBadge(name: "Gringotts")
                            BankBadge(name: "Sandbox")
                        }
                        
                        // Instructions
                        VStack(alignment: .leading, spacing: 8) {
                            Text("📝 Instrucciones:")
                                .font(.system(size: 13, weight: .semibold))
                                .foregroundColor(.black)
                            
                            InstructionRow(number: "1", text: "Se abrirá Safari con el widget de Belvo")
                            InstructionRow(number: "2", text: "Selecciona un banco de prueba (Erebor, Gringotts, etc.)")
                            InstructionRow(number: "3", text: "Ingresa las credenciales de prueba")
                            InstructionRow(number: "4", text: "Completa el proceso hasta ver 'Success'")
                            InstructionRow(number: "5", text: "Safari se cerrará automáticamente")
                        }
                        .padding()
                        .background(Color.gray.opacity(0.1))
                        .cornerRadius(12)
                        .padding(.horizontal, 24)
                        .padding(.top, 8)
                    }
                    .padding(.top, 8)
                }
                
                Spacer()
                
                // Connect button
                PrimaryButton(
                    title: viewModel.isLoading ? "Conectando..." : (config.isMockMode ? "Seleccionar Banco" : "Sincronizar Bancos"),
                    isEnabled: !viewModel.isLoading,
                    isLoading: viewModel.isLoading,
                    useGradient: true
                ) {
                    if config.isMockMode {
                        showMockBankPicker = true
                    } else {
                        Task {
                            await connectWithBelvoWidget()
                        }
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
        .alert("Conexión cancelada", isPresented: $showCancelAlert) {
            Button("Entendido", role: .cancel) {}
            Button("Reintentar") {
                Task {
                    await connectWithBelvoWidget()
                }
            }
        } message: {
            Text("Cancelaste la conexión con el banco. Para conectar tu cuenta, debes completar el proceso en Safari sin cerrar la ventana.\n\nPresiona 'Reintentar' para volver a intentarlo.")
        }
        .sheet(isPresented: $showWidget) {
            if let url = widgetURL {
                SafariView(url: url) {
                    // Called when Safari is dismissed
                    print("🚪 [BelvoWidget] Safari dismissed, checking for connections...")
                    Task {
                        await checkForNewConnections()
                    }
                }
            }
        }
        .sheet(isPresented: $showMockBankPicker) {
            MockBankPickerView(viewModel: viewModel) {
                dismiss()
            }
        }
    }
    
    private func connectWithBelvoWidget() async {
        print("🎯 [BelvoWidget] connectWithBelvoWidget() called")
        viewModel.isLoading = true
        
        // Store initial link count to detect new connections
        initialLinkCount = viewModel.connectedBanks.count
        print("📊 [BelvoWidget] Initial link count: \(initialLinkCount)")
        
        do {
            // Get current user's UID to pass as external_id
            guard let userId = Auth.auth().currentUser?.uid else {
                throw BankingError.unknownError("Usuario no autenticado")
            }
            
            print("🔑 [BelvoWidget] Creating widget token for user: \(userId)")
            let service = BelvoAPIService()
            let token = try await service.createWidgetToken(externalId: userId)
            print("✅ [BelvoWidget] Token created successfully")
            
            if let url = service.generateWidgetURL(token: token, country: "PE") {
                print("🔗 [BelvoWidget] Generated URL: \(url)")
                await MainActor.run {
                    widgetURL = url
                    showWidget = true
                    viewModel.isLoading = false
                }
            } else {
                viewModel.isLoading = false
                throw BankingError.unknownError("Error generando URL del widget")
            }
        } catch {
            print("❌ [BelvoWidget] Error: \(error)")
            await MainActor.run {
                viewModel.isLoading = false
                viewModel.errorMessage = error.localizedDescription
                viewModel.showError = true
            }
        }
    }
    
    private func checkForNewConnections() async {
        print("🔍 [BelvoWidget] Checking for new connections...")
        // Wait a moment for Belvo to finish processing
        try? await Task.sleep(nanoseconds: 2_000_000_000) // 2 seconds
        
        // Check if new links were added
        await viewModel.syncAllData()
        
        await MainActor.run {
            if viewModel.connectedBanks.count > initialLinkCount {
                print("✅ [BelvoWidget] New connection detected!")
                dismiss()
            } else {
                print("ℹ️ [BelvoWidget] No new connections found")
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

// MARK: - Mock Bank Picker
struct MockBankPickerView: View {
    @ObservedObject var viewModel: BankingViewModel
    let onDismiss: () -> Void
    @Environment(\.dismiss) private var dismiss
    @State private var isConnecting = false
    
    private let availableBanks = BankLink.mockLinks
    
    var body: some View {
        NavigationView {
            VStack(spacing: 0) {
                // Header
                VStack(spacing: 12) {
                    Text("Selecciona un Banco")
                        .font(.system(size: 24, weight: .bold))
                        .foregroundColor(.black)
                    
                    Text("Elige qué banco deseas conectar")
                        .font(.system(size: 14))
                        .foregroundColor(.gray)
                }
                .padding(.top, 24)
                .padding(.bottom, 20)
                
                // Bank list
                ScrollView {
                    VStack(spacing: 12) {
                        ForEach(availableBanks) { bank in
                            MockBankRow(bank: bank, isConnecting: isConnecting) {
                                Task {
                                    await connectMockBank(bank)
                                }
                            }
                        }
                    }
                    .padding(.horizontal, 20)
                }
            }
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .navigationBarTrailing) {
                    Button("Cerrar") {
                        dismiss()
                    }
                }
            }
        }
    }
    
    private func connectMockBank(_ bank: BankLink) async {
        isConnecting = true
        
        do {
            guard let userId = Auth.auth().currentUser?.uid else { return }
            
            // Save to Firebase
            let db = Firestore.firestore()
            try await db.collection("users")
                .document(userId)
                .collection("connectedMockBanks")
                .document(bank.id)
                .setData([
                    "linkId": bank.id,
                    "connectedAt": Date()
                ])
            
            // Refresh data
            await viewModel.syncAllData()
            
            await MainActor.run {
                isConnecting = false
                dismiss()
                onDismiss()
            }
        } catch {
            await MainActor.run {
                isConnecting = false
                viewModel.errorMessage = "Error conectando banco: \(error.localizedDescription)"
                viewModel.showError = true
            }
        }
    }
}

struct MockBankRow: View {
    let bank: BankLink
    let isConnecting: Bool
    let onTap: () -> Void
    
    var body: some View {
        Button(action: onTap) {
            HStack(spacing: 16) {
                // Bank icon
                ZStack {
                    Circle()
                        .fill(Color(hex: "#5B259F").opacity(0.1))
                        .frame(width: 50, height: 50)
                    
                    Text(String(bank.institutionName?.prefix(1) ?? "B"))
                        .font(.system(size: 24, weight: .bold))
                        .foregroundColor(Color(hex: "#5B259F"))
                }
                
                // Bank info
                VStack(alignment: .leading, spacing: 4) {
                    Text(bank.institutionName ?? bank.institution)
                        .font(.system(size: 16, weight: .semibold))
                        .foregroundColor(.black)
                    
                    Text(bank.status == .valid ? "Disponible" : "No disponible")
                        .font(.system(size: 14))
                        .foregroundColor(bank.status == .valid ? .green : .gray)
                }
                
                Spacer()
                
                // Arrow
                if isConnecting {
                    ProgressView()
                } else {
                    Image(systemName: "chevron.right")
                        .foregroundColor(.gray)
                }
            }
            .padding()
            .background(Color.white)
            .cornerRadius(12)
            .shadow(color: Color.black.opacity(0.05), radius: 5, x: 0, y: 2)
        }
        .disabled(isConnecting || bank.status != .valid)
    }
}

// MARK: - Safari View Controller
struct SafariView: UIViewControllerRepresentable {
    let url: URL
    let onDismiss: () -> Void
    
    func makeUIViewController(context: Context) -> SFSafariViewController {
        let config = SFSafariViewController.Configuration()
        config.entersReaderIfAvailable = false
        
        let safari = SFSafariViewController(url: url, configuration: config)
        safari.delegate = context.coordinator
        safari.preferredControlTintColor = UIColor(red: 0.27, green: 0.15, blue: 0.62, alpha: 1.0)
        
        return safari
    }
    
    func updateUIViewController(_ uiViewController: SFSafariViewController, context: Context) {}
    
    func makeCoordinator() -> Coordinator {
        Coordinator(onDismiss: onDismiss)
    }
    
    class Coordinator: NSObject, SFSafariViewControllerDelegate {
        let onDismiss: () -> Void
        
        init(onDismiss: @escaping () -> Void) {
            self.onDismiss = onDismiss
        }
        
        func safariViewControllerDidFinish(_ controller: SFSafariViewController) {
            onDismiss()
        }
    }
}
