import SwiftUI
import FirebaseAuth
import FirebaseFirestore

struct ConnectedBank: Identifiable {
    let id: String
    let name: String
    let accountNumber: String
    let isConnected: Bool
}


class ProfileViewModel: ObservableObject {
    @Published var user: UserProfile? = nil
    @Published var connectedBanks: [ConnectedBank] = []

    // @Published var isUploadingImage = false
    
    private let db = Firestore.firestore()
    // private let imageService = ImageUploadService()
    
    init() {
        loadUser()
        loadCards()
    }
    
    private let cardsRepository = CardsRepository()
    private let movementsRepository = MovementsRepository()
    
    func loadCards() {
        guard let userId = Auth.auth().currentUser?.uid else { return }
        
        Task { [weak self] in
            do {
                let manualCards = try await self?.cardsRepository.getCards(userId: userId) ?? []
                await MainActor.run {
                    // Map manual cards to ConnectedBank items
                    let cardBanks = manualCards.map { card in
                        ConnectedBank(
                            id: card.id ?? UUID().uuidString,
                            name: card.cardName,
                            accountNumber: "**** " + String(card.cardNumber.suffix(4)),
                            isConnected: card.isConnected
                        )
                    }
                    
                    self?.connectedBanks = cardBanks
                }
            } catch {
                print("Error al cargar tarjetas para el perfil: \(error)")
            }
        }
    }
    
    func connectBank(id: String) {
        guard let userId = Auth.auth().currentUser?.uid else { return }
        
        Task {
            do {
                try await cardsRepository.updateCardConnectionStatus(userId: userId, cardId: id, isConnected: true)
                loadCards()
            } catch {
                print("Error al conectar banco/tarjeta: \(error)")
            }
        }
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

    func disconnectBank(id: String) {
        guard let userId = Auth.auth().currentUser?.uid else { return }
        
        Task {
            do {
                // Instead of deleting everything, we just toggle the flag
                try await cardsRepository.updateCardConnectionStatus(userId: userId, cardId: id, isConnected: false)
                
                // Update local UI
                await MainActor.run {
                    if let index = connectedBanks.firstIndex(where: { $0.id == id }) {
                        connectedBanks.remove(at: index)
                    }
                }
            } catch {
                print("Error al desconectar banco/tarjeta: \(error)")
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
