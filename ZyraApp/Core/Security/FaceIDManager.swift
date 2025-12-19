import LocalAuthentication

final class FaceIDManager {
    static let shared = FaceIDManager()
    
    private let kIsFaceIDEnabled = "IsFaceIDEnabled"
    private let kKeychainService = "com.zyraapp.auth"
    private let kKeychainAccountEmail = "userEmail"
    private let kKeychainAccountPassword = "userPassword"
    
   
    
    var isFaceIDEnabled: Bool {
        get {
            UserDefaults.standard.bool(forKey: kIsFaceIDEnabled)
        }
        set {
            UserDefaults.standard.set(newValue, forKey: kIsFaceIDEnabled)
        }
    }
    
    private init() {}
    
  
    func authenticate() async throws -> Bool {
        let context = LAContext()
        var error: NSError?

        guard context.canEvaluatePolicy(.deviceOwnerAuthenticationWithBiometrics, error: &error) else {
            throw NSError(domain: "BiometricError", code: -1, userInfo: [
                NSLocalizedDescriptionKey: error?.localizedDescription ?? "Face ID / Touch ID no está disponible"
            ])
        }
        
        return try await withCheckedThrowingContinuation { continuation in
            let reason = "Verifica tu identidad con Face ID"
            
            context.evaluatePolicy(.deviceOwnerAuthenticationWithBiometrics, localizedReason: reason) { success, authError in
                DispatchQueue.main.async {
                    if success {
                        continuation.resume(returning: true)
                    } else {
                        continuation.resume(throwing: authError ?? NSError(
                            domain: "BiometricError",
                            code: -2,
                            userInfo: [NSLocalizedDescriptionKey: "Autenticación fallida"]
                        ))
                    }
                }
            }
        }
    }
    
    
    func enableFaceID(email: String, pword: String) async throws {
        
        let success = try await authenticate()
        
        guard success else {
            throw NSError(domain: "BiometricError", code: -3, userInfo: [NSLocalizedDescriptionKey: "No se pudo verificar la identidad"])
        }
        
        
        try KeychainHelper.shared.save(email, service: kKeychainService, account: kKeychainAccountEmail)
        try KeychainHelper.shared.save(pword, service: kKeychainService, account: kKeychainAccountPassword)
        
      
        isFaceIDEnabled = true
        print("✅ Face ID habilitado y credenciales guardadas")
    }
    
    
    func disableFaceID() {
        isFaceIDEnabled = false
        KeychainHelper.shared.delete(service: kKeychainService, account: kKeychainAccountEmail)
        KeychainHelper.shared.delete(service: kKeychainService, account: kKeychainAccountPassword)
        print("🚫 Face ID deshabilitado y credenciales borradas")
    }
    
   
    func getCredentials() -> (email: String, password: String)? {
        guard isFaceIDEnabled else { return nil }
        
        guard let email = KeychainHelper.shared.readString(service: kKeychainService, account: kKeychainAccountEmail),
              let password = KeychainHelper.shared.readString(service: kKeychainService, account: kKeychainAccountPassword) else {
            return nil
        }
        
        return (email, password)
    }
}
