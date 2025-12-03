import SwiftUI

struct AgregarCategoriaView: View {
    
    @Environment(\.dismiss) var dismiss
    
    @State private var nombre = ""
    @State private var icono = "tag"
    
    var onSave: (CategoriaModel) -> Void
    
    var body: some View {
        NavigationView {
            Form {
                Section(header: Text("Nombre de la categoría")) {
                    TextField("Ej: Mascotas, Viajes, Ropa...", text: $nombre)
                }
                
                Section(header: Text("Ícono (SF Symbol)")) {
                    TextField("Ej: cart.fill, house, car.fill...", text: $icono)
                }
            }
            .navigationTitle("Nueva Categoría")
            .navigationBarItems(
                leading: Button("Cancelar") {
                    dismiss()
                },
                trailing: Button("Guardar") {
                    let nueva = CategoriaModel(icon: icono, name: nombre)
                    onSave(nueva)
                    dismiss()
                }
                .disabled(nombre.isEmpty)
            )
        }
    }
}
