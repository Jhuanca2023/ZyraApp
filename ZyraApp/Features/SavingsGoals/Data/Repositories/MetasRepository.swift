import Foundation
import FirebaseFirestore
import FirebaseAuth

class MetasRepository: ObservableObject {
    private let db = Firestore.firestore()
    @Published var metas: [Meta] = []
    @Published var isLoading = false
    @Published var error: String?
    
    private var listener: ListenerRegistration?
    
    // MARK: - Fetch Metas
    func fetchMetas(for userId: String) {
        isLoading = true
        error = nil
        
        listener = db.collection("metas")
            .whereField("userId", isEqualTo: userId)
            .order(by: "fechaCreacion", descending: true)
            .addSnapshotListener { [weak self] snapshot, error in
                guard let self = self else { return }
                self.isLoading = false
                
                if let error = error {
                    self.error = error.localizedDescription
                    return
                }
                
                guard let documents = snapshot?.documents else {
                    self.metas = []
                    return
                }
                
                self.metas = documents.compactMap { document in
                    try? document.data(as: Meta.self)
                }
            }
    }
    
    // MARK: - Create Meta
    func createMeta(_ meta: Meta) async throws {
        var metaToSave = meta
        metaToSave.id = nil
        
        let _ = try db.collection("metas").addDocument(from: metaToSave)
    }
    
    // MARK: - Update Meta
    func updateMeta(_ meta: Meta) async throws {
        guard let id = meta.id else {
            throw NSError(domain: "MetasRepository", code: -1, userInfo: [NSLocalizedDescriptionKey: "Meta ID is required"])
        }
        
        try db.collection("metas").document(id).setData(from: meta)
    }
    
    // MARK: - Add Aporte
    func agregarAporte(metaId: String, monto: Double) async throws {
        guard let meta = metas.first(where: { $0.id == metaId }) else {
            throw NSError(domain: "MetasRepository", code: -1, userInfo: [NSLocalizedDescriptionKey: "Meta no encontrada"])
        }
        
        // Validar que no se exceda el objetivo
        let montoRestante = meta.montoObjetivo - meta.montoActual
        if montoRestante <= 0 {
            throw NSError(domain: "MetasRepository", code: -1, userInfo: [NSLocalizedDescriptionKey: "Esta meta ya está completa"])
        }
        
        var updatedMeta = meta
        
        // Si el aporte excede lo que falta, solo agregar lo que falta
        if monto > montoRestante {
            updatedMeta.montoActual = meta.montoObjetivo // Completar exactamente
        } else {
            updatedMeta.montoActual += monto
        }
        
        // Actualizar estado si se completó la meta
        if updatedMeta.montoActual >= updatedMeta.montoObjetivo {
            updatedMeta.estado = .completada
        }
        
        try await updateMeta(updatedMeta)
    }
    
    // MARK: - Delete Meta
    func deleteMeta(_ metaId: String) async throws {
        try await db.collection("metas").document(metaId).delete()
    }
    
    // MARK: - Stop Listening
    func stopListening() {
        listener?.remove()
        listener = nil
    }
    
    deinit {
        stopListening()
    }
}
