
import SwiftUI
import StripePaymentSheet
import FirebaseAuth

struct PremiumView: View {
    @Environment(\.dismiss) var dismiss
    @StateObject private var viewModel = SubscriptionViewModel()
    @EnvironmentObject var tabBarManager: TabBarManager
    @State private var paymentSheet: PaymentSheet?
    @State private var isProcessingPayment = false
    @State private var currentClientSecret: String?
    private let paymentService = PaymentService()

    
    var body: some View {
        ZStack {
            // Background
            Color.white.ignoresSafeArea()
            
            VStack(spacing: 0) {
                // Custom Header
                HStack {
                    Button(action: {
                        dismiss()
                    }) {
                        Image(systemName: "xmark")
                            .font(.system(size: 20, weight: .semibold))
                            .foregroundColor(.black)
                            .padding(10)
                            .background(Color.gray.opacity(0.1))
                            .clipShape(Circle())
                    }
                    
                    Spacer()
                }
                .padding(.horizontal)
                .padding(.top, 10)
                
                ScrollView(showsIndicators: false) {
                    VStack(spacing: 30) {
                        // Current Plan (if subscription exists)
                        if let subscription = viewModel.subscription {
                            VStack(alignment: .leading, spacing: 8) {
                                Text("Plan Actual")
                                    .font(.caption)
                                    .foregroundColor(.gray)
                                    .padding(.horizontal)
                                
                                HStack {
                                    Image(systemName: subscription.isPremium ? "crown.fill" : "person.fill")
                                        .foregroundColor(subscription.isPremium ? .yellow : .gray)
                                    
                                    Text(subscription.plan.displayName)
                                        .font(.headline)
                                    
                                    Spacer()
                                    
                                    if subscription.isPremium {
                                        Text("Activo")
                                            .font(.caption)
                                            .padding(.horizontal, 12)
                                            .padding(.vertical, 6)
                                            .background(Color.green.opacity(0.2))
                                            .foregroundColor(.green)
                                            .cornerRadius(12)
                                    }
                                }
                                .padding()
                                .background(Color(.systemGray6))
                                .cornerRadius(12)
                                .padding(.horizontal)
                            }
                        }
                        
                        // Hero Section
                        VStack(spacing: 20) {
                            ZStack {
                                Circle()
                                    .fill(
                                        LinearGradient(
                                            colors: [Color(hex: "#FFD700").opacity(0.2), Color(hex: "#FFA500").opacity(0.2)],
                                            startPoint: .topLeading,
                                            endPoint: .bottomTrailing
                                        )
                                    )
                                    .frame(width: 120, height: 120)
                                    .blur(radius: 20)
                                
                                Image(systemName: "crown.fill")
                                    .font(.system(size: 60))
                                    .foregroundStyle(
                                        LinearGradient(
                                            colors: [Color(hex: "#FFD700"), Color(hex: "#FFA500")],
                                            startPoint: .topLeading,
                                            endPoint: .bottomTrailing
                                        )
                                    )
                                    .shadow(color: Color.orange.opacity(0.5), radius: 10, x: 0, y: 5)
                            }
                            
                            VStack(spacing: 8) {
                                Text("Zyra Premium")
                                    .font(.system(size: 32, weight: .bold))
                                    .foregroundColor(.black)
                                
                                Text("Desbloquea todo tu potencial financiero")
                                    .font(.system(size: 16))
                                    .foregroundColor(.gray)
                                    .multilineTextAlignment(.center)
                            }
                        }
                        .padding(.top, 20)
                        
                        // Features List
                        VStack(spacing: 24) {
                            FeatureRow(icon: "sparkles", title: "Zyra AI Advisor", description: "Inteligencia Artificial integrada para analizar tus finanzas.")
                            FeatureRow(icon: "creditcard.fill", title: "Tarjetas Ilimitadas", description: "Crea todas las tarjetas virtuales que necesites.")
                            FeatureRow(icon: "doc.text.fill", title: "Exportación PDF", description: "Descarga tus movimientos en formato PDF.")
                            FeatureRow(icon: "chart.xyaxis.line", title: "Análisis Avanzados", description: "Gráficos detallados y reportes mensuales.")
                            FeatureRow(icon: "star.fill", title: "Soporte Prioritario", description: "Atención preferencial para resolver tus dudas.")
                            FeatureRow(icon: "eye.slash.fill", title: "Sin Anuncios", description: "Experiencia premium sin interrupciones.")
                        }
                        .padding(.horizontal)
                        
                        // Pricing Plan
                        VStack(spacing: 16) {
                            Text("Plan Mensual")
                                .font(.caption)
                                .fontWeight(.bold)
                                .foregroundColor(.white)
                                .padding(.horizontal, 12)
                                .padding(.vertical, 6)
                                .background(Color(hex: "#5B259F"))
                                .cornerRadius(20)
                                .padding(.bottom, -10)
                                .zIndex(1)
                            
                            VStack(spacing: 10) {
                                Text("$9.99 / mes")
                                    .font(.system(size: 24, weight: .bold))
                                    .foregroundColor(.black)
                                
                                Text("Modo de prueba - Sin cargos reales")
                                    .font(.system(size: 12))
                                    .foregroundColor(.orange)
                            }
                            .frame(maxWidth: .infinity)
                            .padding(.vertical, 30)
                            .background(
                                RoundedRectangle(cornerRadius: 24)
                                    .fill(Color.white)
                                    .shadow(color: Color.black.opacity(0.08), radius: 15, x: 0, y: 5)
                                    .overlay(
                                        RoundedRectangle(cornerRadius: 24)
                                            .stroke(Color(hex: "#5B259F"), lineWidth: 2)
                                    )
                            )
                            .padding(.horizontal)
                        }
                        .padding(.top, 20)
                        
                        Spacer(minLength: 40)
                    }
                }
                
                // Action Button
                VStack {
                    if let subscription = viewModel.subscription {
                        if subscription.isPremium {
                            Button(action: {
                                Task {
                                    _ = await viewModel.cancelSubscription()
                                }
                            }) {
                                HStack {
                                    if viewModel.isLoading {
                                        ProgressView()
                                            .tint(.white)
                                    } else {
                                        Text("Cancelar Suscripción")
                                            .font(.system(size: 18, weight: .bold))
                                            .foregroundColor(.white)
                                    }
                                }
                                .frame(maxWidth: .infinity)
                                .padding()
                                .background(Color.red)
                                .cornerRadius(16)
                                .shadow(color: Color.red.opacity(0.4), radius: 10, x: 0, y: 5)
                            }
                            .disabled(viewModel.isLoading)
                            .padding(.horizontal, 24)
                            .padding(.bottom, 30)
                        } else {
                            Button(action: {
                                Task {
                                    await presentPaymentSheet()
                                }
                            }) {
                                HStack {
                                    if isProcessingPayment {
                                        ProgressView()
                                            .tint(.white)
                                    } else {
                                        Image(systemName: "crown.fill")
                                        Text("Obtener Premium")
                                            .font(.system(size: 18, weight: .bold))
                                    }
                                }
                                .foregroundColor(.white)
                                .frame(maxWidth: .infinity)
                                .padding()
                                .background(
                                    LinearGradient(
                                        colors: [Color(hex: "#5B259F"), Color(hex: "#7B3FC9")],
                                        startPoint: .leading,
                                        endPoint: .trailing
                                    )
                                )
                                .cornerRadius(16)
                                .shadow(color: Color(hex: "#5B259F").opacity(0.4), radius: 10, x: 0, y: 5)
                                .overlay(
                                    RoundedRectangle(cornerRadius: 16)
                                        .stroke(Color.white.opacity(0.2), lineWidth: 1)
                                )
                            }
                            .disabled(isProcessingPayment)
                            .padding(.horizontal, 24)
                            .padding(.bottom, 30)
                        }
                    }
                }
                .background(
                    LinearGradient(
                        colors: [Color.white.opacity(0), Color.white],
                        startPoint: .top,
                        endPoint: .bottom
                    )
                )
            }
        }
        .navigationBarHidden(true)
        .onAppear {
            tabBarManager.hide()
        }
        .task {
            await viewModel.fetchSubscription()
        }
        .alert("Error", isPresented: $viewModel.showError) {
            Button("OK", role: .cancel) {}
        } message: {
            Text(viewModel.errorMessage ?? "Error desconocido")
        }
        .alert("¡Éxito!", isPresented: $viewModel.showSuccess) {
            Button("OK", role: .cancel) {}
        } message: {
            Text(viewModel.successMessage ?? "")
        }
    }
    
    private func presentPaymentSheet() async {
        isProcessingPayment = true
        
        do {
            let response = try await paymentService.createPaymentIntent()
            currentClientSecret = response.clientSecret
            
            var configuration = PaymentSheet.Configuration()
            configuration.merchantDisplayName = "Zyra App"
            configuration.allowsDelayedPaymentMethods = false
            configuration.appearance = createPaymentSheetAppearance()
            
            await MainActor.run {
                paymentSheet = PaymentSheet(
                    paymentIntentClientSecret: response.clientSecret,
                    configuration: configuration
                )
                
                if let windowScene = UIApplication.shared.connectedScenes.first as? UIWindowScene,
                   let window = windowScene.windows.first {
                    
                    // Find the top-most view controller to present from
                    var topController = window.rootViewController
                    while let presentedViewController = topController?.presentedViewController {
                        topController = presentedViewController
                    }
                    
                    if let topController = topController {
                        paymentSheet?.present(from: topController) { result in
                            Task {
                                await handlePaymentResult(result)
                            }
                        }
                    } else {
                        print("❌ [PremiumView] Error: Could not find top view controller")
                        isProcessingPayment = false
                    }
                }
            }
        } catch {
            await MainActor.run {
                viewModel.errorMessage = error.localizedDescription
                viewModel.showError = true
                isProcessingPayment = false
            }
        }
    }
    
    private func handlePaymentResult(_ result: PaymentSheetResult) async {
        switch result {
        case .completed:
            print("✅ [PremiumView] Payment completed")
            
            // Extract PaymentIntentID from Client Secret
            // Format: pi_123456789_secret_987654321
            if let clientSecret = currentClientSecret {
                let components = clientSecret.components(separatedBy: "_secret_")
                if let paymentIntentId = components.first {
                    do {
                        try await paymentService.confirmPremiumSubscription(paymentIntentId: paymentIntentId)
                        print("✅ [PremiumView] Subscription confirmed with backend")
                        
                        // Trigger notification
                        if let userId = Auth.auth().currentUser?.uid {
                            let notificationsRepo = NotificationsRepository()
                            let notification = NotificationModel(
                                date: Date(),
                                message: "¡Bienvenido a Zyra Premium! 🎉 Disfruta de todas las funciones ilimitadas.",
                                app: "Zyra",
                                type: .suscripcion,
                                amount: 9.99,
                                category: "Suscripción"
                            )
                            try? await notificationsRepo.addNotification(userId: userId, notification: notification)
                        }
                    } catch {
                        print("❌ [PremiumView] Failed to confirm subscription: \(error.localizedDescription)")
                        // Even if this fails, we should try to fetch subscription as it might have been updated by webhook (if configured)
                    }
                }
            }
            
            await viewModel.fetchSubscription()
            await MainActor.run {
                viewModel.successMessage = "¡Bienvenido a Premium! 🎉"
                viewModel.showSuccess = true
                isProcessingPayment = false
                
                DispatchQueue.main.asyncAfter(deadline: .now() + 2) {
                    dismiss()
                }
            }
            
        case .canceled:
            print("ℹ️ [PremiumView] Payment canceled by user")
            await MainActor.run {
                isProcessingPayment = false
            }
            
        case .failed(let error):
            print("❌ [PremiumView] Payment failed: \(error.localizedDescription)")
            await MainActor.run {
                viewModel.errorMessage = "Error al procesar el pago: \(error.localizedDescription)"
                viewModel.showError = true
                isProcessingPayment = false
            }
        }
    }
    
    private func createPaymentSheetAppearance() -> PaymentSheet.Appearance {
        var appearance = PaymentSheet.Appearance()
        
        appearance.colors.primary = UIColor(Color(hex: "#5B259F"))
        appearance.colors.background = .white
        appearance.colors.componentBackground = .systemGray6
        
        appearance.font.base = UIFont.systemFont(ofSize: 16)
        appearance.font.sizeScaleFactor = 1.0
        
        appearance.cornerRadius = 12
        appearance.borderWidth = 1
        
        return appearance
    }
}

struct FeatureRow: View {
    let icon: String
    let title: String
    let description: String
    
    var body: some View {
        HStack(alignment: .top, spacing: 16) {
            Image(systemName: icon)
                .font(.system(size: 24))
                .foregroundColor(Color(hex: "#5B259F"))
                .frame(width: 50, height: 50)
                .background(Color(hex: "#5B259F").opacity(0.1))
                .clipShape(Circle())
            
            VStack(alignment: .leading, spacing: 4) {
                Text(title)
                    .font(.system(size: 16, weight: .bold))
                    .foregroundColor(.black)
                
                Text(description)
                    .font(.system(size: 14))
                    .foregroundColor(.gray)
                    .lineLimit(2)
            }
        }
        .frame(maxWidth: .infinity, alignment: .leading)
    }
}

#Preview {
    PremiumView()
}
