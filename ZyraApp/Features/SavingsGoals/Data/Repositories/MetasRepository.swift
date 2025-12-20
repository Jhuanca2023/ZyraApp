import Foundation
import FirebaseFirestore
import FirebaseAuth

class MetasRepository: ObservableObject {
    private let db = Firestore.firestore()
    @Published var metas: [Meta] = []
    @Published var isLoading = false
    @Published var error: String?
    
    private var listener: ListenerRegistration?
    
  
    func fetchMetas(for userId: String) {
        isLoading = true
        error = nil
        
        listener = db.collection("metas")
            .whereField("userId", isEqualTo: userId)
            .order(by: "fechaCreacion", descending: true)
            .addSnapshotListener { [weak self] snapshot, error in
                guard let self = self else { return }
                
                let errorDescription = error?.localizedDescription
                let fetchedMetas = snapshot?.documents.compactMap { document in
                    try? document.data(as: Meta.self)
                } ?? []
                
                DispatchQueue.main.async {
                    self.isLoading = false
                    if let errorMsg = errorDescription {
                        self.error = errorMsg
                    } else {
                        self.metas = fetchedMetas
                    }
                }
            }
    }
    
 
    func createMeta(_ meta: Meta) async throws {
        var metaToSave = meta
        metaToSave.id = nil
        
        let _ = try db.collection("metas").addDocument(from: metaToSave)
    }
    

    func updateMeta(_ meta: Meta) async throws {
        guard let id = meta.id else {
            throw NSError(domain: "MetasRepository", code: -1, userInfo: [NSLocalizedDescriptionKey: "Meta ID is required"])
        }
        
        try db.collection("metas").document(id).setData(from: meta)
    }
    
 
    func agregarAporte(metaId: String, monto: Double) async throws {
        guard let meta = metas.first(where: { $0.id == metaId }) else {
            throw NSError(domain: "MetasRepository", code: -1, userInfo: [NSLocalizedDescriptionKey: "Meta no encontrada"])
        }
        

        let montoRestante = meta.montoObjetivo - meta.montoActual
        if montoRestante <= 0 {
            throw NSError(domain: "MetasRepository", code: -1, userInfo: [NSLocalizedDescriptionKey: "Esta meta ya está completa"])
        }
        
        var updatedMeta = meta
        
  
        if monto > montoRestante {
            updatedMeta.montoActual = meta.montoObjetivo
        } else {
            updatedMeta.montoActual += monto
        }
        

        if updatedMeta.montoActual >= updatedMeta.montoObjetivo {
            updatedMeta.estado = .completada
        }
        
        try await updateMeta(updatedMeta)
    }
    

    func deleteMeta(_ metaId: String) async throws {
        try await db.collection("metas").document(metaId).delete()
    }
    
    
    func stopListening() {
        listener?.remove()
        listener = nil
    }
    
    deinit {
        stopListening()
    }
}
