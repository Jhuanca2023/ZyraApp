import Foundation
import FirebaseAuth

@MainActor
class MetasViewModel: ObservableObject {
    @Published var repository = MetasRepository()
    @Published var showError = false
    @Published var errorMessage = ""
    @Published var isLoading = false
    
    var metas: [Meta] {
        repository.metas
    }
    
    var metasEnProgreso: [Meta] {
        metas.filter { $0.estado == .enProgreso }
    }
    
    var metasCompletadas: [Meta] {
        metas.filter { $0.estado == .completada }
    }
    
    init() {
        fetchMetas()
    }
    
    func fetchMetas() {
        guard let userId = Auth.auth().currentUser?.uid else {
            showErrorMessage("Usuario no autenticado")
            return
        }
        
        repository.fetchMetas(for: userId)
    }
    
    func createMeta(nombre: String, montoObjetivo: Double, fechaLimite: Date?) async {
        guard let userId = Auth.auth().currentUser?.uid else {
            showErrorMessage("Usuario no autenticado")
            return
        }
        
        guard !nombre.isEmpty else {
            showErrorMessage("El nombre de la meta es requerido")
            return
        }
        
        guard montoObjetivo > 0 else {
            showErrorMessage("El monto objetivo debe ser mayor a 0")
            return
        }
        
        isLoading = true
        
        let meta = Meta(
            userId: userId,
            nombre: nombre,
            montoObjetivo: montoObjetivo,
            fechaLimite: fechaLimite
        )
        
        do {
            try await repository.createMeta(meta)
            isLoading = false
        } catch {
            isLoading = false
            showErrorMessage("Error al crear la meta: \(error.localizedDescription)")
        }
    }
    
    func agregarAporte(metaId: String, monto: Double) async {
        guard monto > 0 else {
            showErrorMessage("El monto debe ser mayor a 0")
            return
        }
        
        isLoading = true
        
        do {
            try await repository.agregarAporte(metaId: metaId, monto: monto)
            isLoading = false
        } catch {
            isLoading = false
            showErrorMessage("Error al agregar aporte: \(error.localizedDescription)")
        }
    }
    
    func deleteMeta(_ metaId: String) async {
        isLoading = true
        
        do {
            try await repository.deleteMeta(metaId)
            isLoading = false
        } catch {
            isLoading = false
            showErrorMessage("Error al eliminar la meta: \(error.localizedDescription)")
        }
    }
    
    private func showErrorMessage(_ message: String) {
        errorMessage = message
        showError = true
    }
}
