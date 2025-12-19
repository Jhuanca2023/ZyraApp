import Foundation
import FirebaseAuth
import FirebaseFirestore
import FirebaseCore
import GoogleSignIn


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
    
    func signInWithGoogle() async throws -> User {
        
        guard let windowScene = await UIApplication.shared.connectedScenes.first as? UIWindowScene,
              let rootViewController = await windowScene.windows.first?.rootViewController else {
            throw NSError(domain: "AuthError", code: 0, userInfo: [NSLocalizedDescriptionKey: "No se pudo obtener el view controller"])
        }
        
       
        guard let clientID = FirebaseApp.app()?.options.clientID else {
            throw NSError(domain: "AuthError", code: 0, userInfo: [NSLocalizedDescriptionKey: "No se pudo obtener el client ID"])
        }
        
        
        let config = GIDConfiguration(clientID: clientID)
        GIDSignIn.sharedInstance.configuration = config
        
        
        let result = try await GIDSignIn.sharedInstance.signIn(withPresenting: rootViewController)
        
        guard let idToken = result.user.idToken?.tokenString else {
            throw NSError(domain: "AuthError", code: 0, userInfo: [NSLocalizedDescriptionKey: "No se pudo obtener el token de Google"])
        }
        
        let accessToken = result.user.accessToken.tokenString
        
        
        let credential = GoogleAuthProvider.credential(withIDToken: idToken, accessToken: accessToken)
        
        
        let authResult = try await auth.signIn(with: credential)
        let firebaseUser = authResult.user
        
        
        let userDoc = try await db.collection("users").document(firebaseUser.uid).getDocument()
        
        if userDoc.exists {
            
            guard let data = userDoc.data(),
                  let username = data["username"] as? String,
                  let email = data["email"] as? String else {
                throw NSError(domain: "AuthError", code: 0, userInfo: [NSLocalizedDescriptionKey: "Datos de usuario no encontrados"])
            }
            
            return User(
                id: firebaseUser.uid,
                email: email,
                username: username
            )
        } else {
            
            let user = User(
                id: firebaseUser.uid,
                email: firebaseUser.email ?? "",
                username: firebaseUser.displayName ?? "Usuario"
            )
            
            let userData: [String: Any] = [
                "id": user.id,
                "email": user.email,
                "username": user.username,
                "createdAt": Timestamp(date: user.createdAt)
            ]
            
            try await db.collection("users").document(user.id).setData(userData)
            
            return user
        }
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
        
        
        do {
            try await result.user.sendEmailVerification()
        } catch {
            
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
        // Use URLSession to call Cloud Function directly (avoids missing module issue)
        let projectId = "zyra-873d8"
        let region = "us-central1"
        let functionName = "sendCustomPasswordReset"
        let urlString = "https://\(region)-\(projectId).cloudfunctions.net/\(functionName)"
        
        guard let url = URL(string: urlString) else {
            throw NSError(domain: "AuthError", code: 0, userInfo: [NSLocalizedDescriptionKey: "URL de función inválida"])
        }
        
        var request = URLRequest(url: url)
        request.httpMethod = "POST"
        request.setValue("application/json", forHTTPHeaderField: "Content-Type")
        
        // Firebase Callable Functions expect body wrapped in "data", but onRequest uses raw body
        let body: [String: Any] = [
            "email": email
        ]
        
        request.httpBody = try JSONSerialization.data(withJSONObject: body)
        
        let (data, response) = try await URLSession.shared.data(for: request)
        
        guard let httpResponse = response as? HTTPURLResponse else {
             throw NSError(domain: "AuthError", code: 0, userInfo: [NSLocalizedDescriptionKey: "Error de red"])
        }
        
        if httpResponse.statusCode != 200 {
            // Try to parse error message
            if let json = try? JSONSerialization.jsonObject(with: data) as? [String: Any],
               let message = json["error"] as? String { // onRequest returns { "error": "msg" }
                throw NSError(domain: "AuthError", code: httpResponse.statusCode, userInfo: [NSLocalizedDescriptionKey: message])
            }
            throw NSError(domain: "AuthError", code: httpResponse.statusCode, userInfo: [NSLocalizedDescriptionKey: "Error en el servidor: \(httpResponse.statusCode)"])
        }
        
        // Check for success in response
        if let json = try? JSONSerialization.jsonObject(with: data) as? [String: Any],
           let success = json["success"] as? Bool {
            return success
        }
        
        return true
    }
    
    func signOut() throws {
        try auth.signOut()
    }
    
    func deleteAccount() async throws {
        guard let user = auth.currentUser else {
            throw NSError(domain: "AuthError", code: 0, userInfo: [NSLocalizedDescriptionKey: "No hay usuario autenticado"])
        }
        
       
        try await db.collection("users").document(user.uid).delete()
        
        
        try await user.delete()
    }
}
