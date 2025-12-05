import SwiftUI
import FirebaseAuth
import FirebaseFirestore

class ProfileViewModel: ObservableObject {
    @Published var user: UserProfile? = nil
    private let db = Firestore.firestore()
    
    init() {
        loadUser()
    }
    
    func loadUser() {
        guard let currentUser = Auth.auth().currentUser else {
            return
        }
        
        // Cargar datos desde Firestore para obtener el username real
        db.collection("users").document(currentUser.uid).getDocument { [weak self] document, error in
            if let error = error {
                print("Error al cargar usuario: \(error.localizedDescription)")
                return
            }
            
            guard let data = document?.data() else {
                // Si no hay datos en Firestore, usar solo Auth
                DispatchQueue.main.async {
                    self?.user = UserProfile(
                        id: currentUser.uid,
                        name: currentUser.displayName,
                        email: currentUser.email ?? "",
                        photoURL: currentUser.photoURL?.absoluteString
                    )
                }
                return
            }
            
            // Cargar desde Firestore (datos reales)
            DispatchQueue.main.async {
                self?.user = UserProfile(
                    id: currentUser.uid,
                    name: data["username"] as? String,  // ← Username de Firestore
                    email: data["email"] as? String ?? currentUser.email ?? "",
                    photoURL: currentUser.photoURL?.absoluteString
                )
            }
        }
    }
    
    // 👇 MOCK PARA PREVIEW
    static func mock() -> ProfileViewModel {
        let vm = ProfileViewModel()
        vm.user = UserProfile(
            id: "123",
            name: "Juan Pérez",
            email: "juan@example.com",
            photoURL: nil
        )
        return vm
    }
}
