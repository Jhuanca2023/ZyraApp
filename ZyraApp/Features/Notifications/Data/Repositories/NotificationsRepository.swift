import Foundation
import FirebaseFirestore
import FirebaseAuth

class NotificationsRepository {
    private let db = Firestore.firestore()
    private let collection = "notifications"
    
    func fetchNotifications(for userId: String) async throws -> [NotificationModel] {
        let snapshot = try await db.collection("users")
            .document(userId)
            .collection(collection)
            .order(by: "date", descending: true)
            .getDocuments()
        
        return snapshot.documents.compactMap { try? $0.data(as: NotificationModel.self) }
    }
    
    func addNotification(userId: String, notification: NotificationModel) async throws {
        _ = try db.collection("users")
            .document(userId)
            .collection(collection)
            .addDocument(from: notification)
    }
    
    func listenToNotifications(for userId: String, completion: @escaping ([NotificationModel]) -> Void) -> ListenerRegistration {
        return db.collection("users")
            .document(userId)
            .collection(collection)
            .order(by: "date", descending: true)
            .addSnapshotListener { snapshot, error in
                guard let documents = snapshot?.documents else {
                    print("Error fetching notifications: \(error?.localizedDescription ?? "Unknown error")")
                    return
                }
                
                let notifications = documents.compactMap { try? $0.data(as: NotificationModel.self) }
                completion(notifications)
            }
    }
    
    func deleteNotification(userId: String, notificationId: String) async throws {
        try await db.collection("users")
            .document(userId)
            .collection(collection)
            .document(notificationId)
            .delete()
    }
}
