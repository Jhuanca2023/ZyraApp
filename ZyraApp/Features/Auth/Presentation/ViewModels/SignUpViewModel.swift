import Foundation
import FirebaseAuth

@MainActor
final class SignUpViewModel: ObservableObject {
    private let authRepository: AuthRepositoryProtocol
    
    @Published var username: String = ""
    @Published var email: String = ""
    @Published var password: String = ""
    @Published var isLoading: Bool = false
    @Published var alertMessage: String = ""
    @Published var showAlert: Bool = false
    @Published var signUpSuccess: Bool = false
    
    init(authRepository: AuthRepositoryProtocol = AuthRepository()) {
        self.authRepository = authRepository
    }
    
    func signUp() async {
        guard !username.isEmpty, !email.isEmpty, !password.isEmpty else {
            showError("Por favor completa todos los campos")
            return
        }
        
        guard password.count >= 6 else {
            showError("La contraseña debe tener al menos 6 caracteres")
            return
        }
        
        isLoading = true
        
        do {
            _ = try await authRepository.signUp(
                email: email,
                password: password,
                username: username
            )
            
            // El registro fue exitoso, el email de verificación ya se envió en el repositorio
            signUpSuccess = true
        } catch {
            showError(getErrorMessage(from: error))
        }
        
        isLoading = false
    }
    
    private func showError(_ message: String) {
        alertMessage = message
        showAlert = true
    }
    
    private func getErrorMessage(from error: Error) -> String {
        if let error = error as NSError? {
            if let errorCode = AuthErrorCode(_bridgedNSError: error)?.code {
                switch errorCode {
                case .emailAlreadyInUse:
                    return "Este correo ya está registrado"
                case .invalidEmail:
                    return "El correo electrónico no es válido"
                case .weakPassword:
                    return "La contraseña es muy débil"
                case .networkError:
                    return "Error de conexión. Verifica tu conexión a internet"
                default:
                    return "Error al registrar. Intenta nuevamente"
                }
            }
        }
        return error.localizedDescription
    }
}
