import SwiftUI
import FirebaseFirestore
import FirebaseAuth

class NotificationsViewModel: ObservableObject {
    @Published var notifications: [NotificationModel] = []
    @Published var isLoading = false
    
    private let repository = NotificationsRepository()
    private var listener: ListenerRegistration?
    
    init() {
        startListening()
    }
    
    func startListening() {
        guard let userId = Auth.auth().currentUser?.uid else { return }
        
        isLoading = true
        listener = repository.listenToNotifications(for: userId) { [weak self] notifications in
            self?.notifications = notifications
            self?.isLoading = false
        }
    }
    
    deinit {
        listener?.remove()
    }
}
