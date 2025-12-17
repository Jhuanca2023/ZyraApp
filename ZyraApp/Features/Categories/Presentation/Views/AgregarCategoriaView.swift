import SwiftUI

struct AgregarCategoriaView: View {
    
    @Environment(\.dismiss) var dismiss
    
    @State private var nombre = ""
    @State private var icono = "🍔"
    @State private var color = "#5B259F"
    @State private var tipo: CategoriaType = .expense
    @State private var showIconPicker = false
    
    var onSave: (String, String, String, CategoriaType) -> Void
    
    var body: some View {
        NavigationView {
            ScrollView {
                VStack(spacing: 24) {
                    
                    
                    VStack(spacing: 10) {
                        Text("Preview")
                            .font(.system(size: 14))
                            .foregroundColor(.gray)
                        
                        HStack(spacing: 15) {
                            ZStack {
                                Circle()
                                    .fill(Color.white)
                                    .frame(width: 45, height: 45)
                                    .shadow(color: Color.black.opacity(0.1), radius: 4, x: 0, y: 2)
                                
                                Text(icono)
                                    .font(.system(size: 24))
                            }
                            
                            Text(nombre.isEmpty ? "Nueva Categoría" : nombre)
                                .font(.system(size: 16, weight: .medium))
                                .foregroundColor(.black)
                            
                            Spacer()
                        }
                        .padding()
                        .background(Color.white)
                        .cornerRadius(16)
                        .shadow(color: .black.opacity(0.05), radius: 5, x: 0, y: 2)
                    }
                    .padding(.top, 20)
                    
                    
                    VStack(alignment: .leading, spacing: 8) {
                        Text("Nombre de la categoria")
                            .font(.system(size: 14, weight: .bold))
                            .foregroundColor(.black)
                        
                        TextField("Ej: Compras", text: $nombre)
                            .padding()
                            .background(Color.white)
                            .cornerRadius(12)
                            .overlay(
                                RoundedRectangle(cornerRadius: 12)
                                    .stroke(Color.gray.opacity(0.2), lineWidth: 1)
                            )
                    }
                    
                    
                    VStack(alignment: .leading, spacing: 8) {
                        Text("Tipo")
                            .font(.system(size: 14, weight: .bold))
                            .foregroundColor(.black)
                        
                        HStack(spacing: 15) {
                            Button(action: { tipo = .income }) {
                                Text("Ingreso")
                                    .fontWeight(.medium)
                                    .foregroundColor(tipo == .income ? .white : .black)
                                    .frame(maxWidth: .infinity)
                                    .padding(.vertical, 12)
                                    .background(tipo == .income ? Color(hex: "#5B259F") : Color(.systemGray6))
                                    .cornerRadius(12)
                            }
                            
                            Button(action: { tipo = .expense }) {
                                Text("Gasto")
                                    .fontWeight(.medium)
                                    .foregroundColor(tipo == .expense ? .white : .black)
                                    .frame(maxWidth: .infinity)
                                    .padding(.vertical, 12)
                                    .background(tipo == .expense ? Color(hex: "#5B259F") : Color(.systemGray6))
                                    .cornerRadius(12)
                            }
                        }
                    }
                    
                    
                    VStack(alignment: .leading, spacing: 8) {
                        Text("Icono")
                            .font(.system(size: 14, weight: .bold))
                            .foregroundColor(.black)
                        
                        Button(action: { showIconPicker = true }) {
                            HStack {
                                ZStack {
                                    Circle()
                                        .fill(Color.white)
                                        .frame(width: 40, height: 40)
                                        .shadow(color: Color.black.opacity(0.1), radius: 2, x: 0, y: 1)
                                    
                                    Text(icono)
                                        .font(.system(size: 20))
                                }
                                
                                Text("Seleccionar icono")
                                    .foregroundColor(.black)
                                
                                Spacer()
                                
                                Image(systemName: "chevron.right")
                                    .foregroundColor(.gray)
                                    .font(.system(size: 14))
                            }
                            .padding()
                            .background(Color.white)
                            .cornerRadius(16)
                            .shadow(color: .black.opacity(0.05), radius: 5, x: 0, y: 2)
                        }
                    }
                    
                    
                    VStack(alignment: .leading, spacing: 12) {
                        Text("Color (Opcional)")
                            .font(.system(size: 14, weight: .bold))
                            .foregroundColor(.black)
                        
                        ColorPickerView(selectedColor: $color)
                    }
                    
                    Spacer(minLength: 30)
                    
                    
                    Button(action: {
                        onSave(nombre, icono, color, tipo)
                        dismiss()
                    }) {
                        Text("Guardar Categoria")
                            .font(.system(size: 16, weight: .bold))
                            .foregroundColor(.white)
                            .frame(maxWidth: .infinity)
                            .padding()
                            .background(Color(hex: "#5B259F"))
                            .cornerRadius(16)
                    }
                    .disabled(nombre.isEmpty)
                    .opacity(nombre.isEmpty ? 0.6 : 1)
                    
                }
                .padding(24)
            }
            .navigationBarTitle("Crear Categoria", displayMode: .inline)
            .navigationBarItems(
                leading: Button(action: { dismiss() }) {
                    Image(systemName: "chevron.left")
                        .foregroundColor(.black)
                }
            )
            .sheet(isPresented: $showIconPicker) {
                EmojiPickerView(selectedEmoji: $icono)
            }
        }
    }
}
