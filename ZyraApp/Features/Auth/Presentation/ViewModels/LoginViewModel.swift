import Foundation
import FirebaseAuth
import LocalAuthentication

@MainActor
final class LoginViewModel: ObservableObject {
    private let authRepository: AuthRepositoryProtocol
    
    @Published var email: String = ""
    @Published var password: String = ""
    @Published var isLoading: Bool = false
    @Published var alertMessage: String = ""
    @Published var showAlert: Bool = false
    @Published var loginSuccess: Bool = false
    @Published var isAuthenticated = false
    
    @Published var isFaceIDEnabled: Bool = false
    
    init(authRepository: AuthRepositoryProtocol = AuthRepository()) {
        self.authRepository = authRepository
        self.isFaceIDEnabled = FaceIDManager.shared.isFaceIDEnabled
    }
    
    func login() async {
        guard !email.isEmpty, !password.isEmpty else {
            showError("Por favor ingresa tu correo y contraseña")
            return
        }
        
        isLoading = true
        
        do {
            _ = try await authRepository.login(email: email, password: password)
            loginSuccess = true
        } catch {
            showError(getErrorMessage(from: error))
        }
        
        isLoading = false
    }
    
    

    func signInWithGoogle() async {
        isLoading = true
        
        do {
            _ = try await authRepository.signInWithGoogle()
            loginSuccess = true
        } catch {
            showError(getErrorMessage(from: error))
        }
        
        isLoading = false
    }

    func signInWithFacebook() async {
        isLoading = true
        
        do {
            _ = try await authRepository.signInWithFacebook()
            loginSuccess = true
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
        let errorDescription = error.localizedDescription
        
        
        if errorDescription.contains("auth credential is malformed or has expired") {
            return "Las credenciales son inválidas o han expirado. Intenta de nuevo"
        }
        
        if let error = error as NSError? {
            if let errorCode = AuthErrorCode(_bridgedNSError: error)?.code {
                switch errorCode {
                case .userNotFound, .invalidEmail:
                    return "El correo electrónico no es válido o el usuario no existe"
                case .wrongPassword:
                    return "La contraseña es incorrecta"
                case .invalidCredential:
                    return "Las credenciales son inválidas o han expirado. Intenta de nuevo"
                case .userDisabled:
                    return "Esta cuenta ha sido deshabilitada"
                case .networkError:
                    return "Error de conexión. Verifica tu conexión a internet"
                case .emailAlreadyInUse:
                    return "Este correo electrónico ya está registrado"
                case .weakPassword:
                    return "La contraseña es muy débil"
                case .operationNotAllowed:
                    return "Esta operación no está permitida"
                case .tooManyRequests:
                    return "Demasiados intentos. Intenta más tarde"
                default:
                    return "Error al procesar la solicitud. Intenta nuevamente (\(errorCode.rawValue))"
                }
            }
        }
        return errorDescription
    }
    
    func authenticateWithFaceID() async {
        do {
            
            guard let credentials = FaceIDManager.shared.getCredentials() else {
               showError("Face ID no está configurado o las credenciales expiraron.")
               return
            }
            
           
            let success = try await FaceIDManager.shared.authenticate()
            
            if success {
                
                self.email = credentials.email
                self.password = credentials.password
                await login()
            }
        } catch {
            showError("No se pudo autenticar con Face ID")
        }
    }
    
    func debugBiometrics() {
        let context = LAContext()
        var error: NSError?

        if context.canEvaluatePolicy(.deviceOwnerAuthenticationWithBiometrics, error: &error) {
        } else {
        }
    }
}
