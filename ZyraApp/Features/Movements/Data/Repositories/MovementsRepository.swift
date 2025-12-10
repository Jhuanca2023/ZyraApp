import Foundation
import FirebaseFirestore

class MovementsRepository {
    private let db = Firestore.firestore()
    private let collection = "movements"
    
    func fetchMovements(for userId: String, cardId: String? = nil) async throws -> [Movement] {
        var query = db.collection(collection)
            .whereField("userId", isEqualTo: userId)
            
        if let cardId = cardId {
            query = query.whereField("cardId", isEqualTo: cardId)
        }
        
        let snapshot = try await query
            .order(by: "date", descending: true)
            .getDocuments()
        
        return snapshot.documents.compactMap { doc in
            // Manual decoding to handle safely missing cardId in legacy data
            let dict = doc.data()
            guard let userId = dict["userId"] as? String,
                  let typeString = dict["type"] as? String,
                  let type = MovementType(rawValue: typeString),
                  let description = dict["description"] as? String,
                  let amount = dict["amount"] as? Double,
                  let category = dict["category"] as? String else {
                return nil
            }
            
            let categoryIcon = dict["categoryIcon"] as? String ?? "💰"
            let cardId = dict["cardId"] as? String ?? "default"
            
            let date: Date
            if let timestamp = dict["date"] as? Timestamp {
                date = timestamp.dateValue()
            } else if let d = dict["date"] as? Date {
                date = d
            } else {
                date = Date()
            }
            
            return Movement(
                id: doc.documentID,
                userId: userId,
                type: type,
                description: description,
                amount: amount,
                category: category,
                categoryIcon: categoryIcon,
                date: date,
                cardId: cardId
            )
        }
    }
    
    func addMovement(_ movement: Movement) async throws {
        let docRef = db.collection(collection).document(movement.id)
        let data: [String: Any] = [
            "id": movement.id,
            "userId": movement.userId,
            "type": movement.type.rawValue,
            "description": movement.description,
            "amount": movement.amount,
            "category": movement.category,
            "categoryIcon": movement.categoryIcon,
            "date": movement.date,
            "cardId": movement.cardId
        ]
        try await docRef.setData(data)
    }
    
    func deleteMovement(_ movementId: String) async throws {
        try await db.collection(collection).document(movementId).delete()
    }
}
