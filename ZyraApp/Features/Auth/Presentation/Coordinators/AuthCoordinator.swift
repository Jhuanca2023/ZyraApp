import SwiftUI

final class AuthCoordinator: ObservableObject {
   
    @Published var showOnboarding = true
    @Published var isAuthenticated = false
    @Published var showLogin = true
    @Published var showSuccessModal = false
    @Published var showForgotPassword = false
    
    
    var onAuthSuccess: (() -> Void)?
    
    
    @Published var path = NavigationPath()
    
    private let authRepository = AuthRepository()
    
    
    private let sessionPersistentKey = "isSessionPersistent"
    
    init() {
       
        checkPersistedSession()
    }
    
    
    
    var isSessionPersistent: Bool {
        get { UserDefaults.standard.bool(forKey: sessionPersistentKey) }
        set { UserDefaults.standard.set(newValue, forKey: sessionPersistentKey) }
    }
    
    func checkPersistedSession() {
        if isSessionPersistent {
           
            if authRepository.currentUser != nil {
                isAuthenticated = true
                showOnboarding = false
            }
        } else {
            
            if authRepository.currentUser != nil {
                do {
                    try authRepository.signOut()
                } catch {
                    print("Error limpiando sesión no persistente: \(error.localizedDescription)")
                }
            }
        }
    }
    
    func skipOnboarding() {
        withAnimation {
            showOnboarding = false
        }
    }
    
    
    func showSignUp() {
        withAnimation {
            showLogin = false
        }
    }
    
    func navigateToForgotPassword() {
        withAnimation {
            showForgotPassword = true
        }
    }
    
    func navigateBackToLogin() {
        withAnimation {
            showForgotPassword = false
        }
    }
    
    
    func navigateToLogin() {
        withAnimation {
            showLogin = true
            showForgotPassword = false
        }
    }
    
    
    func handleAuthSuccess() {
        withAnimation {
            isAuthenticated = true
            
        }
    }
    
    
    func logout() {
        do {
            try authRepository.signOut()
            
            isSessionPersistent = false
            
            withAnimation {
                isAuthenticated = false
                showOnboarding = false
                showLogin = true
                showSuccessModal = false
                path.removeLast(path.count)
            }
        } catch {
            print("Error al cerrar sesión: \(error.localizedDescription)")
        }
    }
    
   
    func deleteAccount() async throws {
        try await authRepository.deleteAccount()
        
       
        isSessionPersistent = false
        
        await MainActor.run {
            withAnimation {
                isAuthenticated = false
                showOnboarding = false
                showLogin = true
                path.removeLast(path.count)
            }
        }
    }
    
    
    func dismissSuccessModal() {
        showSuccessModal = false
    }
}

struct AuthCoordinatorView: View {
    @StateObject private var coordinator = AuthCoordinator()
    let onAuthSuccess: (() -> Void)?
    
    var body: some View {
        ZStack {
            if coordinator.showForgotPassword {
                ForgotPasswordView(onBack: coordinator.navigateBackToLogin)
            } else if coordinator.showLogin {
                LoginView(
                    showSuccessModal: $coordinator.showSuccessModal,
                    onNavigateToSignUp: coordinator.showSignUp,
                    onNavigateToForgotPassword: coordinator.navigateToForgotPassword
                )
            } else {
                SignUpView(
                    showSuccessModal: $coordinator.showSuccessModal,
                    onNavigateToLogin: coordinator.navigateToLogin
                )
            }
        }
        .overlay(alignment: .top) {
            if coordinator.showSuccessModal {
                SuccessModal(
                    isPresented: $coordinator.showSuccessModal,
                    title: coordinator.showLogin ? "¡Inicio de sesión exitoso!" : "¡Registro exitoso!",
                    message: coordinator.showLogin ? "Has iniciado sesión correctamente." : "Tu cuenta ha sido creada. Por favor verifica tu correo electrónico.",
                    onContinue: {
                        coordinator.dismissSuccessModal()
                        coordinator.onAuthSuccess?()
                    }
                )
            }
        }
        .onAppear {
            coordinator.onAuthSuccess = onAuthSuccess
        }
    }
}

struct AuthCoordinatorView_Previews: PreviewProvider {
    static var previews: some View {
        AuthCoordinatorView(onAuthSuccess: {})
    }
}
