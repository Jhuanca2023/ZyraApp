import SwiftUI

struct CategoriasView: View {
    @Environment(\.dismiss) var dismiss
    @StateObject private var viewModel = CategoriasViewModel()
    @State private var mostrarSheet = false
    
    var body: some View {
        NavigationStack {
            ZStack {
                Color(.systemGray6)
                    .ignoresSafeArea()
                
                if viewModel.isLoading {
                    ProgressView()
                } else {
                    ScrollView {
                        VStack(alignment: .leading, spacing: 25) {
                            
                           
                            HStack {
                                BackButton(action: {
                                    dismiss()
                                })
                                
                                Spacer()
                                
                                Text("Categoría")
                                    .font(.system(size: 20, weight: .bold))
                                    .foregroundColor(.black)
                                
                                Spacer()
                                
                                
                                Color.clear.frame(width: 40, height: 40)
                            }
                            .padding(.horizontal)
                            .padding(.top, 10)
                            
                            
                            VStack(alignment: .leading, spacing: 15) {
                                Text("Gastos")
                                    .font(.system(size: 18, weight: .bold))
                                    .foregroundColor(Color(hex: "#363853"))
                                    .padding(.leading, 20)
                                
                                VStack(spacing: 12) {
                                    ForEach(viewModel.gastos) { categoria in
                                        CategoryItem(
                                            icon: categoria.icon,
                                            name: categoria.name,
                                            color: categoria.color
                                        )
                                    }
                                    .onDelete { indexSet in
                                        indexSet.forEach { index in
                                            let categoria = viewModel.gastos[index]
                                            viewModel.deleteCategory(categoria)
                                        }
                                    }
                                }
                            }
                            
                            
                            VStack(alignment: .leading, spacing: 15) {
                                Text("Ingresos")
                                    .font(.system(size: 18, weight: .bold))
                                    .foregroundColor(Color(hex: "#363853"))
                                    .padding(.leading, 20)
                                
                                VStack(spacing: 12) {
                                    ForEach(viewModel.ingresos) { categoria in
                                        CategoryItem(
                                            icon: categoria.icon,
                                            name: categoria.name,
                                            color: categoria.color
                                        )
                                    }
                                    .onDelete { indexSet in
                                        indexSet.forEach { index in
                                            let categoria = viewModel.ingresos[index]
                                            viewModel.deleteCategory(categoria)
                                        }
                                    }
                                }
                            }
                            
                            Spacer(minLength: 100)
                        }
                        .padding(.top, 10)
                    }
                    .refreshable {
                        viewModel.fetchCategories()
                    }
                }
                
               
                VStack {
                    Spacer()
                    HStack {
                        Spacer()
                        FloatingActionButton(action: {
                            mostrarSheet = true
                        })
                        .padding(.trailing, 20)
                        .padding(.bottom, 110)
                    }
                }
            }
            .navigationBarHidden(true)
            .sheet(isPresented: $mostrarSheet) {
                AgregarCategoriaView { nombre, icono, color, tipo in
                    viewModel.addCategory(
                        name: nombre,
                        icon: icono,
                        color: color,
                        type: tipo
                    )
                }
            }
        }
        .onAppear {
            viewModel.fetchCategories()
        }
    }
}

#Preview {
    CategoriasView()
        .environmentObject(CategoriasViewModel())
}

