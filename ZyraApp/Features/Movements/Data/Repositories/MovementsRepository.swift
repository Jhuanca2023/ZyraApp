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
            let categoryColor = dict["categoryColor"] as? String ?? "#5B259F"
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
                categoryColor: categoryColor,
                date: date,
                cardId: cardId
            )
        }
    }

    func updateMovementCategory(movementId: String, category: String, categoryIcon: String, categoryColor: String) async throws {
        let movementRef = db.collection(collection).document(movementId)
        try await movementRef.updateData([
            "category": category,
            "categoryIcon": categoryIcon,
            "categoryColor": categoryColor
        ])
    }
    
    func addMovement(_ movement: Movement) async throws {
        let db = Firestore.firestore()
        let movementRef = db.collection(collection).document(movement.id)
        
       
        let movementData: [String: Any] = [
            "id": movement.id,
            "userId": movement.userId,
            "type": movement.type.rawValue,
            "description": movement.description,
            "amount": movement.amount,
            "category": movement.category,
            "categoryIcon": movement.categoryIcon,
            "categoryColor": movement.categoryColor,
            "date": movement.date,
            "cardId": movement.cardId
        ]
        
        try await movementRef.setData(movementData)
        
        
        let cardRef = db.collection("users").document(movement.userId).collection("cards").document(movement.cardId)
        
        do {
            let cardSnapshot = try await cardRef.getDocument()
            
            if cardSnapshot.exists, let cardData = cardSnapshot.data() {
                var newBalance: Double = cardData["balance"] as? Double ?? 0.0
                
                if movement.type == .income {
                    newBalance += movement.amount
                } else {
                    newBalance -= movement.amount
                }
                
                try await cardRef.updateData(["balance": newBalance])
            }
            
        } catch {
            
            print("⚠️ [MovementsRepository] Could not update card balance (card may not exist): \(error.localizedDescription)")
        }
    }
    
    func deleteMovement(_ movementId: String) async throws {
        let db = Firestore.firestore()
        let movementRef = db.collection(collection).document(movementId)
        
        _ = try await db.runTransaction({ (transaction, errorPointer) -> Any? in
            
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
    
    func deleteMovements(for cardId: String) async throws {
        let snapshot = try await db.collection(collection)
            .whereField("cardId", isEqualTo: cardId)
            .getDocuments()
        
        let batch = db.batch()
        snapshot.documents.forEach { doc in
            batch.deleteDocument(doc.reference)
        }
        
        try await batch.commit()
    }
}
