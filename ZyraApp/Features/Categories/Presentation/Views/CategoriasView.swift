import SwiftUI

struct CategoriasView: View {
    
    @StateObject private var viewModel = CategoriasViewModel()
    @State private var mostrarSheet = false
    
    var body: some View {
        NavigationView {
            ZStack {
                
                VStack(alignment: .leading, spacing: 25) {
                    
                    Text("Categoría")
                        .font(.system(size: 30, weight: .bold))
                        .frame(maxWidth: .infinity, alignment: .center)
                        .padding(.top, 20)
                    
                    Text("Gastos")
                        .font(.system(size: 20, weight: .semibold))
                        .padding(.leading, 30)
                    
                    ScrollView {
                        VStack(spacing: 18) {
                            ForEach(viewModel.categorias) { categoria in
                                NavigationLink(destination: Text(categoria.name)) {
                                    CategoryItem(icon: categoria.icon,
                                                 name: categoria.name)
                                }
                            }
                        }
                        .padding(.top, 10)
                    }
                    
                    Spacer()
                }
                .navigationBarHidden(true)
                
                VStack {
                    Spacer()
                    HStack {
                        Spacer()
                        FAB {
                            mostrarSheet = true
                        }
                        .padding()
                        .padding(.bottom,100)
                    }
                }
            }
            .sheet(isPresented: $mostrarSheet) {
                AgregarCategoriaView { nueva in
                    viewModel.categorias.append(nueva)
                }
            }
        }
    }
}

#Preview {
    CategoriasView()
        .environmentObject(CategoriasViewModel())
}

