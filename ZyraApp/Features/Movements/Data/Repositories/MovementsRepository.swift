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
        let db = Firestore.firestore()
        let movementRef = db.collection(collection).document(movement.id)
        
        let cardRef = db.collection("users").document(movement.userId).collection("cards").document(movement.cardId)
        
        _ = try await db.runTransaction({ (transaction, errorPointer) -> Any? in
          
            let cardDocument: DocumentSnapshot
            do {
                try cardDocument = transaction.getDocument(cardRef)
            } catch let fetchError as NSError {
                errorPointer?.pointee = fetchError
                return nil
            }
            
            
            var newBalance: Double = 0.0
            if let currentBalance = cardDocument.data()?["balance"] as? Double {
                newBalance = currentBalance
            }
            
            if movement.type == .income {
                newBalance += movement.amount
            } else {
                newBalance -= movement.amount
            }
            
          
            let movementData: [String: Any] = [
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
            transaction.setData(movementData, forDocument: movementRef)
            
            
            transaction.updateData(["balance": newBalance], forDocument: cardRef)
            
            return nil
        })
    }
    
    func deleteMovement(_ movementId: String) async throws {
        let db = Firestore.firestore()
        let movementRef = db.collection(collection).document(movementId)
        
        _ = try await db.runTransaction({ (transaction, errorPointer) -> Any? in
            // 1. Get movement document
            let movementSnapshot: DocumentSnapshot
            do {
                try movementSnapshot = transaction.getDocument(movementRef)
            } catch let fetchError as NSError {
                errorPointer?.pointee = fetchError
                return nil
            }
            
            guard let data = movementSnapshot.data(),
                  let userId = data["userId"] as? String,
                  let cardId = data["cardId"] as? String,
                  let typeRaw = data["type"] as? String,
                  let amount = data["amount"] as? Double else {
                return nil
            }
            
            
            let cardRef = db.collection("users").document(userId).collection("cards").document(cardId)
            let cardSnapshot: DocumentSnapshot
            do {
                try cardSnapshot = transaction.getDocument(cardRef)
            } catch let fetchError as NSError {
                errorPointer?.pointee = fetchError
                return nil
            }
            
            
            var newBalance: Double = 0.0
            if let currentBalance = cardSnapshot.data()?["balance"] as? Double {
                newBalance = currentBalance
            }
            
            if typeRaw == MovementType.income.rawValue {
                newBalance -= amount
            } else {
                newBalance += amount
            }
            
          
            transaction.deleteDocument(movementRef)
            transaction.updateData(["balance": newBalance], forDocument: cardRef)
            
            return nil
        })
    }
}
