import Foundation
import FirebaseFirestore

class CategoriesRepository {
    private let db = Firestore.firestore()
    private let collection = "categories"
    
    func fetchCategories(for userId: String) async throws -> [CategoriaModel] {
        let snapshot = try await db.collection(collection)
            .whereField("userId", isEqualTo: userId)
            .order(by: "createdAt", descending: false)
            .getDocuments()
        
        return snapshot.documents.compactMap { doc in
            CategoriaModel.fromDictionary(doc.data(), id: doc.documentID)
        }
    }
    
    func addCategory(_ category: CategoriaModel) async throws {
        let docRef = db.collection(collection).document(category.id)
        try await docRef.setData(category.toDictionary())
    }
    
    func updateCategory(_ category: CategoriaModel) async throws {
        let docRef = db.collection(collection).document(category.id)
        try await docRef.updateData(category.toDictionary())
    }
    
    func deleteCategory(_ categoryId: String) async throws {
        try await db.collection(collection).document(categoryId).delete()
    }
    
    func createDefaultCategories(for userId: String) async throws {
        let defaultCategories = DefaultCategories.createDefault(for: userId)
        
        let batch = db.batch()
        for category in defaultCategories {
            let docRef = db.collection(collection).document(category.id)
            batch.setData(category.toDictionary(), forDocument: docRef)
        }
        
        try await batch.commit()
    }
    
    func hasCategories(for userId: String) async throws -> Bool {
        let snapshot = try await db.collection(collection)
            .whereField("userId", isEqualTo: userId)
            .limit(to: 1)
            .getDocuments()
        
        return !snapshot.documents.isEmpty
    }
}
