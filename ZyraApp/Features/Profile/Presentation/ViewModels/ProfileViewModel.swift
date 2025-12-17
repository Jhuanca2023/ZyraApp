import SwiftUI
import FirebaseAuth
import FirebaseFirestore

class ProfileViewModel: ObservableObject {
    @Published var user: UserProfile? = nil
    // @Published var isUploadingImage = false
    
    private let db = Firestore.firestore()
    // private let imageService = ImageUploadService()
    
    init() {
        loadUser()
    }
    
    func loadUser() {
        guard let currentUser = Auth.auth().currentUser else {
            return
        }
        
        
        db.collection("users").document(currentUser.uid).getDocument { [weak self] document, error in
            if let error = error {
                print("Error al cargar usuario: \(error.localizedDescription)")
                return
            }
            
            guard let data = document?.data() else {
               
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
            
           
            DispatchQueue.main.async {
                self?.user = UserProfile(
                    id: currentUser.uid,
                    name: data["username"] as? String,
                    email: data["email"] as? String ?? currentUser.email ?? "",
                    photoURL: currentUser.photoURL?.absoluteString
                )
            }
        }
    }
    
    
    // FirebaseStorage imagen perfil
    /*
    func updateProfileImage(_ image: UIImage) async {
        guard let currentUser = Auth.auth().currentUser else {
            print("No hay usuario autenticado")
            return
        }
        
        await MainActor.run {
            isUploadingImage = true
        }
        
        do {
            
            let downloadURL = try await imageService.uploadProfileImage(userId: currentUser.uid, image: image)
            
            
            let changeRequest = currentUser.createProfileChangeRequest()
            changeRequest.photoURL = URL(string: downloadURL)
            try await changeRequest.commitChanges()
            
           
            try await db.collection("users").document(currentUser.uid).updateData([
                "photoURL": downloadURL
            ])
            
           
            loadUser()
            
            print("Imagen de perfil actualizada exitosamente")
        } catch {
            print("Error al actualizar imagen de perfil: \(error.localizedDescription)")
        }
        
        await MainActor.run {
            isUploadingImage = false
        }
    }
    */
    
    
    
    
    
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
