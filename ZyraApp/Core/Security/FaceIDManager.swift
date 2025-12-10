import LocalAuthentication

final class FaceIDManager {
    static let shared = FaceIDManager()
    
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
}
