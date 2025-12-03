//
//  CategoriasViewModel.swift
//  ZyraApp
//
//  Created by DAMII on 3/12/25.
//
import SwiftUI

class CategoriasViewModel: ObservableObject {
    @Published var categorias: [CategoriaModel] = [
        CategoriaModel(icon: "fork.knife", name: "Comida"),
        CategoriaModel(icon: "car.fill", name: "Transporte"),
        CategoriaModel(icon: "bag.fill", name: "Compras"),
        CategoriaModel(icon: "cross.case.fill", name: "Salud")
    ]
    
    func agregarCategoria(icon: String, name: String) {
        let nueva = CategoriaModel(icon: icon, name: name)
        categorias.append(nueva)
    }
}
