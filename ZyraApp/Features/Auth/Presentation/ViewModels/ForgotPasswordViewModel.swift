import Foundation
import Combine
import FirebaseAuth

@MainActor
final class ForgotPasswordViewModel: ObservableObject {
    private let authRepository: AuthRepositoryProtocol
    
    @Published var email: String = ""
    @Published var isLoading: Bool = false
    @Published var alertMessage: String = ""
    @Published var showAlert: Bool = false
    @Published var isSuccess: Bool = false
    
    init(authRepository: AuthRepositoryProtocol = AuthRepository()) {
        self.authRepository = authRepository
    }
    
    func sendPasswordReset() async {
        guard !email.isEmpty else {
            showError("Por favor ingresa tu correo electrónico")
            return
        }
        
        isLoading = true
        
        do {
            _ = try await authRepository.sendPasswordReset(email: email)
            isSuccess = true
            showAlert("Correo enviado", "Revisa tu bandeja de entrada para restablecer tu contraseña")
        } catch {
            showError(getErrorMessage(from: error))
        }
        
        isLoading = false
    }
    
    private func showError(_ message: String) {
        alertMessage = message
        showAlert = true
    }
    
    // Helper to reuse alert with title
    func showAlert(_ title: String, _ message: String) {
        alertMessage = message
        showAlert = true
    }

    private func getErrorMessage(from error: Error) -> String {
        if let error = error as NSError? {
            if let errorCode = AuthErrorCode(_bridgedNSError: error)?.code {
                switch errorCode {
                case .invalidEmail, .userNotFound:
                    return "Correo electrónico no válido o no registrado"
                case .networkError:
                    return "Error de conexión. Verifica tu internet"
                default:
                    return "Error al enviar el correo. Intenta nuevamente"
                }
            }
        }
        return error.localizedDescription
    }
}
