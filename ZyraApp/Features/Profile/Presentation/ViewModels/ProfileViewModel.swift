import SwiftUI
import FirebaseAuth

class ProfileViewModel: ObservableObject {
    @Published var user: UserProfile? = nil
    
    init() {
        loadUser()
    }
    
    func loadUser() {
        // tu lógica real con Firebase
        if let current = Auth.auth().currentUser {
            self.user = UserProfile(
                id: current.uid,
                name: current.displayName,
                email: current.email ?? "",
                photoURL: current.photoURL?.absoluteString
            )
        }
    }
    
    // 👇 MOCK PARA PREVIEW
    static func mock() -> ProfileViewModel {
        let vm = ProfileViewModel()
        vm.user = UserProfile(
            id: "123",
            name: "Juan Pérez",
            email: "juan@example.com",
            photoURL: nil        // aquí forzamos que use AvatarView con letra / imagen p
        )
        return vm
    }
}
