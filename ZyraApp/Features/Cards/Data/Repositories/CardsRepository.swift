import Foundation
import FirebaseFirestore

class CardsRepository {
    private let db = Firestore.firestore()
    private let collection = "cards"
    
    func fetchCards(for userId: String) async throws -> [CardModel] {
        let snapshot = try await db.collection(collection)
            .whereField("userId", isEqualTo: userId)
            .order(by: "createdAt", descending: true)
            .getDocuments()
        
        return snapshot.documents.compactMap { doc in
            CardModel.fromDictionary(doc.data(), id: doc.documentID)
        }
    }
    
    func addCard(_ card: CardModel) async throws {
        let docRef = db.collection(collection).document(card.id)
        try await docRef.setData(card.toDictionary())
    }
    
    func updateBalance(cardId: String, newBalance: Double) async throws {
        let docRef = db.collection(collection).document(cardId)
        try await docRef.updateData(["balance": newBalance])
    }
    
    func deleteCard(_ cardId: String) async throws {
        try await db.collection(collection).document(cardId).delete()
    }
    
    // Para establecer una tarjeta como predeterminada y quitar la anterior
    func setAsDefault(cardId: String, userId: String) async throws {
        let batch = db.batch()
        
        // 1. Buscar tarjetas del usuario
        let snapshot = try await db.collection(collection)
            .whereField("userId", isEqualTo: userId)
            .getDocuments()
        
        // 2. Actualizar todas a false excepto la elegida
        for doc in snapshot.documents {
            let ref = db.collection(collection).document(doc.documentID)
            let isTarget = doc.documentID == cardId
            batch.updateData(["isDefault": isTarget], forDocument: ref)
        }
        
        try await batch.commit()
    }
}
