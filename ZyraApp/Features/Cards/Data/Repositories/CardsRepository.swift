import Foundation
import FirebaseFirestore
import FirebaseAuth

class CardsRepository {
    private let db = Firestore.firestore()
    
    func addCard(card: Card) async throws -> String {
        guard let userId = Auth.auth().currentUser?.uid else {
            throw NSError(domain: "CardsRepository", code: 401, userInfo: [NSLocalizedDescriptionKey: "Usuario no autenticado"])
        }
        
        var newCard = card
        newCard.userId = userId
        
        let docRef = try db.collection("users").document(userId).collection("cards").addDocument(from: newCard)
        return docRef.documentID
    }
    
    func getCards(userId: String) async throws -> [Card] {
        let snapshot = try await db.collection("users").document(userId).collection("cards")
            .order(by: "createdAt", descending: true)
            .getDocuments()
        
        return snapshot.documents.compactMap { document in
            try? document.data(as: Card.self)
        }
    }
    
    func deleteCard(userId: String, cardId: String) async throws {
        try await db.collection("users").document(userId).collection("cards").document(cardId).delete()
    }
    
    func updateCardBalance(userId: String, cardId: String, balance: Double) async throws {
        try await db.collection("users").document(userId).collection("cards").document(cardId).updateData([
            "balance": balance
        ])
    }
    
    func getCard(userId: String, cardId: String) async throws -> Card? {
        let document = try await db.collection("users").document(userId).collection("cards").document(cardId).getDocument()
        return try? document.data(as: Card.self)
    }
    
    func updateCardConnectionStatus(userId: String, cardId: String, isConnected: Bool) async throws {
        try await db.collection("users").document(userId).collection("cards").document(cardId).updateData([
            "isConnected": isConnected
        ])
    }
}
