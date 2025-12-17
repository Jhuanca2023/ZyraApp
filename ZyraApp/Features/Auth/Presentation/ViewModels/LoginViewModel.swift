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
    
    func sendPasswordReset() async -> Bool {
        guard !email.isEmpty else {
            showError("Por favor ingresa tu correo electrónico")
            return false
        }
        
        do {
            _ = try await authRepository.sendPasswordReset(email: email)
            return true
        } catch {
            showError(getErrorMessage(from: error))
            return false
        }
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
    
    private func showError(_ message: String) {
        alertMessage = message
        showAlert = true
    }
    
    private func getErrorMessage(from error: Error) -> String {
        if let error = error as NSError? {
            if let errorCode = AuthErrorCode(_bridgedNSError: error)?.code {
                switch errorCode {
                case .userNotFound, .invalidEmail, .invalidCredential:
                    return "Correo o contraseña incorrectos"
                case .wrongPassword:
                    return "Contraseña incorrecta"
                case .userDisabled:
                    return "Esta cuenta ha sido deshabilitada"
                case .networkError:
                    return "Error de conexión. Verifica tu conexión a internet"
                default:
                    return "Error al iniciar sesión. Intenta nuevamente"
                }
            }
        }
        return error.localizedDescription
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
            print("Error Face ID: \(error.localizedDescription)")
            showError("No se pudo autenticar con Face ID")
        }
    }
    
    func debugBiometrics() {
        let context = LAContext()
        var error: NSError?

        if context.canEvaluatePolicy(.deviceOwnerAuthenticationWithBiometrics, error: &error) {
            print("✅ Biometría disponible. Tipo:", context.biometryType.rawValue)
        } else {
            print("❌ Biometría NO disponible:", error?.localizedDescription ?? "Sin info")
        }
    }
}
