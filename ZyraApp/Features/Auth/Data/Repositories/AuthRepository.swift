import Foundation
import FirebaseAuth
import FirebaseFirestore

final class AuthRepository: AuthRepositoryProtocol {
    private let auth: Auth
    private let db = Firestore.firestore()
    
    var currentUser: User? {
        guard let firebaseUser = auth.currentUser else { return nil }
        return User(
            id: firebaseUser.uid,
            email: firebaseUser.email ?? "",
            username: firebaseUser.displayName ?? ""
        )
    }
    
    init(auth: Auth = .auth()) {
        self.auth = auth
    }
    
    func login(email: String, password: String) async throws -> User {
        let result = try await auth.signIn(withEmail: email, password: password)
        let userDoc = try await db.collection("users").document(result.user.uid).getDocument()
        
        guard let data = userDoc.data(),
              let username = data["username"] as? String,
              let email = data["email"] as? String else {
            throw NSError(domain: "AuthError", code: 0, userInfo: [NSLocalizedDescriptionKey: "Datos de usuario no encontrados"])
        }
        
        return User(
            id: result.user.uid,
            email: email,
            username: username
        )
    }
    
    func signUp(email: String, password: String, username: String) async throws -> User {
        let result = try await auth.createUser(withEmail: email, password: password)
        let user = User(id: result.user.uid, email: email, username: username)
        
        let userData: [String: Any] = [
            "id": user.id,
            "email": user.email,
            "username": user.username,
            "createdAt": Timestamp(date: user.createdAt)
        ]
        
        try await db.collection("users").document(user.id).setData(userData)
        
        // Enviar email de verificación
        // Si usas Cloud Functions, esto se enviará automáticamente
        // Si no, Firebase enviará el email con el template personalizado de la consola
        do {
            try await result.user.sendEmailVerification()
        } catch {
            // Si falla, no bloqueamos el registro
            print("No se pudo enviar el email de verificación: \(error.localizedDescription)")
        }
        
        return user
    }
    
    func sendEmailVerification() async throws -> Bool {
        guard let user = auth.currentUser, !user.isEmailVerified else { return false }
        try await user.sendEmailVerification()
        return true
    }
    
    func sendPasswordReset(email: String) async throws -> Bool {
        try await auth.sendPasswordReset(withEmail: email)
        return true
    }
    
    func signOut() throws {
        try auth.signOut()
    }
    
    func deleteAccount() async throws {
        guard let user = auth.currentUser else {
            throw NSError(domain: "AuthError", code: 0, userInfo: [NSLocalizedDescriptionKey: "No hay usuario autenticado"])
        }
        
        // eliminar
        try await db.collection("users").document(user.uid).delete()
        
        
        try await user.delete()
    }
}
