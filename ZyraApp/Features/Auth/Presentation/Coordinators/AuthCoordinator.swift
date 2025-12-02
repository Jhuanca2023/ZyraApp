import SwiftUI

final class AuthCoordinator: ObservableObject {
    // Estados de navegación
    @Published var showOnboarding = true
    @Published var isAuthenticated = false
    @Published var showLogin = true
    @Published var showSuccessModal = false
    
    // Callback para cuando la autenticación es exitosa
    var onAuthSuccess: (() -> Void)?
    
    // Navegación
    @Published var path = NavigationPath()
    
    // MARK: - Navegación Pública
    
    /// Saltar el onboarding y mostrar el login
    func skipOnboarding() {
        withAnimation {
            showOnboarding = false
        }
    }
    
    /// Navegar a la pantalla de registro
    func showSignUp() {
        withAnimation {
            showLogin = false
        }
    }
    
    /// Navegar a la pantalla de login
    func navigateToLogin() {
        withAnimation {
            showLogin = true
        }
    }
    
    /// Manejar inicio de sesión exitoso
    func handleAuthSuccess() {
        withAnimation {
            isAuthenticated = true
            showSuccessModal = true
        }
    }
    
    /// Cerrar sesión
    func logout() {
        withAnimation {
            isAuthenticated = false
            path.removeLast(path.count)
        }
    }
    
    /// Cerrar el modal de éxito
    func dismissSuccessModal() {
        showSuccessModal = false
    }
}

struct AuthCoordinatorView: View {
    @StateObject private var coordinator = AuthCoordinator()
    let onAuthSuccess: (() -> Void)?
    
    var body: some View {
        ZStack {
            if coordinator.showLogin {
                LoginView(
                    showSuccessModal: $coordinator.showSuccessModal,
                    onNavigateToSignUp: coordinator.showSignUp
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
