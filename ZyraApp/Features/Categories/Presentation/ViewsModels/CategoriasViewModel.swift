//
//  CategoriasViewModel.swift
//  ZyraApp
//
//  Created by DAMII on 3/12/25.
//
import SwiftUI

@MainActor
class CategoriasViewModel: ObservableObject {
    @Published var categorias: [CategoriaModel] = []
    @Published var isLoading = false
    @Published var errorMessage: String?
    
    var gastos: [CategoriaModel] {
        categorias.filter { $0.type == .expense }
    }
    
    var ingresos: [CategoriaModel] {
        categorias.filter { $0.type == .income }
    }
    
    private let repository = CategoriesRepository()
    private let authRepository = AuthRepository()
    
    func fetchCategories() {
        guard let user = authRepository.currentUser else { return }
        
        isLoading = true
        errorMessage = nil
        
        Task {
            do {
                // let hasCategories = try await repository.hasCategories(for: user.id)
                // if !hasCategories {
                //    try await repository.createDefaultCategories(for: user.id)
                // }
                
                let fetchedCategories = try await repository.fetchCategories(for: user.id)
                
                self.categorias = fetchedCategories
                self.isLoading = false
            } catch {
                self.errorMessage = "Error al cargar categorías: \(error.localizedDescription)"
                self.isLoading = false
            }
        }
    }
    
    func addCategory(name: String, icon: String, color: String, type: CategoriaType) {
        guard let user = authRepository.currentUser else { return }
        
        let newCategory = CategoriaModel(
            userId: user.id,
            name: name,
            icon: icon,
            color: color,
            type: type
        )
        
        Task {
            do {
                try await repository.addCategory(newCategory)
                fetchCategories()
            } catch {
                self.errorMessage = "Error al guardar: \(error.localizedDescription)"
            }
        }
    }
    
    func deleteCategory(_ category: CategoriaModel) {
        Task {
            do {
                try await repository.deleteCategory(category.id)
                if let index = categorias.firstIndex(where: { $0.id == category.id }) {
                    categorias.remove(at: index)
                }
            } catch {
                self.errorMessage = "Error al eliminar: \(error.localizedDescription)"
            }
        }
    }
}
