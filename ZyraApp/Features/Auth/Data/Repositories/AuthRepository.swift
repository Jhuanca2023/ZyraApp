import Foundation
import FirebaseAuth
import FirebaseFirestore
import FirebaseCore
import GoogleSignIn
import FacebookLogin
import FacebookCore
import FirebaseFunctions


final class AuthRepository: AuthRepositoryProtocol {
    private let auth: Auth
    private let db = Firestore.firestore()
    private let functions = Functions.functions()
    private let fintocService = FintocAPIService()
    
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
    
    @MainActor
    func signInWithGoogle() async throws -> User {
        
        guard let windowScene = UIApplication.shared.connectedScenes.first as? UIWindowScene,
              let rootViewController = windowScene.windows.first?.rootViewController else {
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
        return try await handleFirebaseUser(authResult.user)
    }

    @MainActor
    func signInWithFacebook() async throws -> User {
        guard let windowScene = UIApplication.shared.connectedScenes.first as? UIWindowScene,
              let rootViewController = windowScene.windows.first?.rootViewController else {
            throw NSError(domain: "AuthError", code: 0, userInfo: [NSLocalizedDescriptionKey: "No se pudo obtener el view controller"])
        }
        
        let loginManager = LoginManager()
        
        return try await withCheckedThrowingContinuation { continuation in
            loginManager.logIn(permissions: ["public_profile", "email"], from: rootViewController) { result, error in
                if let error = error {
                    continuation.resume(throwing: error)
                    return
                }
                
                guard let result = result, !result.isCancelled else {
                    continuation.resume(throwing: NSError(domain: "AuthError", code: 0, userInfo: [NSLocalizedDescriptionKey: "Inicio de sesión cancelado"]))
                    return
                }
                
                guard let accessToken = AccessToken.current?.tokenString else {
                    continuation.resume(throwing: NSError(domain: "AuthError", code: 0, userInfo: [NSLocalizedDescriptionKey: "No se pudo obtener el token de Facebook"]))
                    return
                }
                
                let credential = FacebookAuthProvider.credential(withAccessToken: accessToken)
                
                Task {
                    do {
                        let authResult = try await self.auth.signIn(with: credential)
                        let user = try await self.handleFirebaseUser(authResult.user)
                        continuation.resume(returning: user)
                    } catch {
                        continuation.resume(throwing: error)
                    }
                }
            }
        }
    }
    
    private func handleFirebaseUser(_ firebaseUser: FirebaseAuth.User) async throws -> User {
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
        }
        
        return user
    }
    
    func sendEmailVerification() async throws -> Bool {
        guard let user = auth.currentUser, !user.isEmailVerified else { return false }
        try await user.sendEmailVerification()
        return true
    }
    
    func sendPasswordReset(email: String) async throws -> Bool {
        let callable = functions.httpsCallable("sendCustomPasswordReset")
        
        do {
            let result = try await callable.call(["email": email])
            
            if let data = result.data as? [String: Any],
               let success = data["success"] as? Bool {
                return success
            }
            return true
        } catch {
            throw error
        }
    }
    
    func signOut() throws {
        try auth.signOut()
    }
    
    func deleteAccount() async throws {
        guard let user = auth.currentUser else {
            throw NSError(domain: "AuthError", code: 0, userInfo: [NSLocalizedDescriptionKey: "No hay usuario autenticado"])
        }

        let userId = user.uid

        try await deleteUserData(userId: userId)

        try await db.collection("users").document(userId).delete()

        clearLocalUserData()

        try await user.delete()
    }

    private func deleteUserData(userId: String) async throws {
        let userRef = db.collection("users").document(userId)

        try await deleteDocuments(query: userRef.collection("cards").limit(to: 500))
        try await deleteDocuments(query: userRef.collection("budgets").limit(to: 500))
        try await deleteDocuments(query: userRef.collection("notifications").limit(to: 500))

        try await deleteDocuments(query: db.collection("movements").whereField("userId", isEqualTo: userId).limit(to: 500))
        try await deleteDocuments(query: db.collection("metas").whereField("userId", isEqualTo: userId).limit(to: 500))
        try await deleteDocuments(query: db.collection("categories").whereField("userId", isEqualTo: userId).limit(to: 500))
        try await deleteDocuments(query: db.collection("subscriptions").whereField("userId", isEqualTo: userId).limit(to: 500))

        do {
            let links = try await fintocService.getLinks()
            for link in links {
                do {
                    try await fintocService.deleteLink(linkId: link.id)
                } catch {
                }
            }
        } catch {
        }
    }

    private func deleteDocuments(query: Query) async throws {
        var currentQuery: Query? = query

        while let q = currentQuery {
            let snapshot = try await q.getDocuments()
            if snapshot.documents.isEmpty {
                break
            }

            let batch = db.batch()
            snapshot.documents.forEach { doc in
                batch.deleteDocument(doc.reference)
            }
            try await batch.commit()
            currentQuery = q
        }
    }

    private func clearLocalUserData() {
        let defaults = UserDefaults.standard
        defaults.removeObject(forKey: "smartCategorization.userRules.v1")
        defaults.removeObject(forKey: "fintoc.linkTokensByLinkId")
        defaults.removeObject(forKey: "activeCardId")
    }
}
