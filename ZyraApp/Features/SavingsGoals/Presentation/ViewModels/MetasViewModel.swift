import Foundation
import FirebaseAuth
import Combine

@MainActor
class MetasViewModel: ObservableObject {
    @Published var repository = MetasRepository()
    @Published var showError = false
    @Published var errorMessage = ""
    @Published var isLoading = false
    @Published var metas: [Meta] = []
    
    private var cancellables = Set<AnyCancellable>()
    
    var metasEnProgreso: [Meta] {
        metas.filter { $0.estado == .enProgreso }
    }
    
    var metasCompletadas: [Meta] {
        metas.filter { $0.estado == .completada }
    }
    
    init() {
        setupSubscribers()
        fetchMetas()
    }
    
    private func setupSubscribers() {
        // Observar cambios en las metas del repositorio
        repository.$metas
            .assign(to: \.metas, on: self)
            .store(in: &cancellables)
        
        // Observar estado de carga
        repository.$isLoading
            .assign(to: \.isLoading, on: self)
            .store(in: &cancellables)
        
        // Observar errores
        repository.$error
            .compactMap { $0 }
            .sink { [weak self] message in
                self?.showErrorMessage(message)
            }
            .store(in: &cancellables)
    }
    
    func fetchMetas() {
        guard let userId = Auth.auth().currentUser?.uid else {
            showErrorMessage("Usuario no autenticado")
            return
        }
        
        print("📋 [MetasViewModel] Fetching metas for user: \(userId)")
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
    
    func deleteMeta(_ metaId: String) {
        Task {
            isLoading = true
            do {
                try await repository.deleteMeta(metaId)
                isLoading = false
            } catch {
                isLoading = false
                showErrorMessage("Error al eliminar la meta: \(error.localizedDescription)")
            }
        }
    }
    
    private func showErrorMessage(_ message: String) {
        errorMessage = message
        showError = true
    }
}
