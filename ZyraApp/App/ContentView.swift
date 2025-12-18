import SwiftUI

struct ContentView: View {
    @EnvironmentObject private var authCoordinator: AuthCoordinator
    
    var body: some View {
        if authCoordinator.showOnboarding {
            OnboardingView()
                .environmentObject(authCoordinator)
        } else if authCoordinator.isAuthenticated {
            FloatingTabBarView()
                .environmentObject(authCoordinator)
        } else {
            NavigationStack(path: $authCoordinator.path) {
                if authCoordinator.showForgotPassword {
                    ForgotPasswordView(onBack: authCoordinator.navigateBackToLogin)
                } else if authCoordinator.showLogin {
                    LoginView(
                        showSuccessModal: $authCoordinator.showSuccessModal,
                        onNavigateToSignUp: {
                            authCoordinator.showSignUp()
                        },
                        onNavigateToForgotPassword: {
                            authCoordinator.navigateToForgotPassword()
                        }
                    )
                    .environmentObject(authCoordinator)
                } else {
                    SignUpView(
                        showSuccessModal: $authCoordinator.showSuccessModal,
                        onNavigateToLogin: {
                            authCoordinator.navigateToLogin()
                        }
                    )
                    .environmentObject(authCoordinator)
                }
            }
            .overlay {
                if authCoordinator.showSuccessModal {
                    SuccessModal(
                        isPresented: $authCoordinator.showSuccessModal,
                        title: authCoordinator.showLogin ? "¡Inicio de sesión exitoso!" : "¡Registro exitoso!",
                        message: authCoordinator.showLogin ? "Has iniciado sesión correctamente." : "Tu cuenta ha sido creada. Por favor verifica tu correo electrónico.",
                        onContinue: {
                            authCoordinator.showSuccessModal = false
                            if !authCoordinator.showLogin {
                                // Después del registro, ir al login
                                authCoordinator.navigateToLogin()
                            } else {
                                // Después del login, autenticar
                                authCoordinator.handleAuthSuccess()
                            }
                        }
                    )
                }
            }
        }
    }
}

#Preview {
    ContentView()
        .environmentObject(AuthCoordinator())
}
