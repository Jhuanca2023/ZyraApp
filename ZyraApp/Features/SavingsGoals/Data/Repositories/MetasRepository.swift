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
        guard monto > 0 else {
            throw NSError(domain: "MetasRepository", code: -1, userInfo: [NSLocalizedDescriptionKey: "El monto debe ser mayor a 0"])
        }

        guard let meta = metas.first(where: { $0.id == metaId }) else {
            throw NSError(domain: "MetasRepository", code: -1, userInfo: [NSLocalizedDescriptionKey: "Meta no encontrada"])
        }
        

        let montoRestante = meta.montoObjetivo - meta.montoActual
        if montoRestante <= 0 {
            throw NSError(domain: "MetasRepository", code: -1, userInfo: [NSLocalizedDescriptionKey: "Esta meta ya está completa"])
        }

        if monto > montoRestante {
            throw NSError(domain: "MetasRepository", code: -1, userInfo: [NSLocalizedDescriptionKey: "El aporte no puede ser mayor al monto restante: \(montoRestante)"])
        }
        
        var updatedMeta = meta
        
  
        updatedMeta.montoActual += monto
        
        // Notification Logic
        let nuevoProgreso = (updatedMeta.montoActual / updatedMeta.montoObjetivo)
        let notificationsRepo = NotificationsRepository()
        
        if updatedMeta.montoActual >= updatedMeta.montoObjetivo {
            updatedMeta.estado = .completada
            
            // Send Completed Notification
            let notificacion = NotificationModel(
                date: Date(),
                message: "¡Felicidades! Has completado tu meta: \(updatedMeta.nombre)",
                app: "Zyra",
                type: .meta,
                amount: updatedMeta.montoObjetivo,
                category: "Metas"
            )
            try? await notificationsRepo.addNotification(userId: updatedMeta.userId, notification: notificacion)
            
        } else if nuevoProgreso >= 0.8 && !updatedMeta.notificado80 {
            updatedMeta.notificado80 = true
            
            // Send 80% Notification
            let notificacion = NotificationModel(
                date: Date(),
                message: "¡Casi lo logras! Tu meta \(updatedMeta.nombre) está al \(Int(nuevoProgreso * 100))%",
                app: "Zyra",
                type: .meta,
                amount: updatedMeta.montoActual,
                category: "Metas"
            )
            try? await notificationsRepo.addNotification(userId: updatedMeta.userId, notification: notificacion)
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
