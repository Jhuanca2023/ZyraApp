import SwiftUI

struct CategoriasView: View {
    @Environment(\.dismiss) var dismiss
    @StateObject private var viewModel = CategoriasViewModel()
    @State private var mostrarSheet = false
    
    var body: some View {
        ZStack {
            Color.white
                .ignoresSafeArea()
            
            if viewModel.isLoading {
                ProgressView()
            } else {
                VStack(spacing: 0) {
                   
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
                    .padding(.bottom, 10)
                    .background(Color.white)
                    
                    List {
                        Section(header: 
                            Text("Gastos")
                                .font(.system(size: 18, weight: .bold))
                                .foregroundColor(Color(hex: "#363853"))
                                .padding(.leading, 0)
                                .padding(.bottom, 5)
                                .textCase(nil)
                                .listRowInsets(EdgeInsets(top: 0, leading: 20, bottom: 0, trailing: 0))
                        ) {
                            ForEach(viewModel.gastos) { categoria in
                                NavigationLink(destination: CategoryHistoryView(category: categoria)) {
                                    CategoryItem(
                                        icon: categoria.icon,
                                        name: categoria.name,
                                        color: categoria.color
                                    )
                                }
                                .listRowSeparator(.hidden)
                                .listRowBackground(Color.clear)
                                .listRowInsets(EdgeInsets())
                                .swipeActions(edge: .trailing, allowsFullSwipe: true) {
                                    Button(role: .destructive) {
                                        viewModel.deleteCategory(categoria)
                                    } label: {
                                        Label("Eliminar", systemImage: "trash")
                                    }
                                    .tint(.red)
                                }
                            }
                        }
                        
                        Section(header: 
                            Text("Ingresos")
                                .font(.system(size: 18, weight: .bold))
                                .foregroundColor(Color(hex: "#363853"))
                                .padding(.leading, 0)
                                .padding(.bottom, 5)
                                .textCase(nil)
                                .listRowInsets(EdgeInsets(top: 15, leading: 20, bottom: 0, trailing: 0))
                        ) {
                            ForEach(viewModel.ingresos) { categoria in
                                NavigationLink(destination: CategoryHistoryView(category: categoria)) {
                                    CategoryItem(
                                        icon: categoria.icon,
                                        name: categoria.name,
                                        color: categoria.color
                                    )
                                }
                                .listRowSeparator(.hidden)
                                .listRowBackground(Color.clear)
                                .listRowInsets(EdgeInsets())
                                .swipeActions(edge: .trailing, allowsFullSwipe: true) {
                                    Button(role: .destructive) {
                                        viewModel.deleteCategory(categoria)
                                    } label: {
                                        Label("Eliminar", systemImage: "trash")
                                    }
                                    .tint(.red)
                                }
                            }
                        }
                        

                        Color.clear
                            .frame(height: 80)
                            .listRowSeparator(.hidden)
                            .listRowBackground(Color.clear)
                    }
                    .listStyle(.plain)
                    .scrollContentBackground(.hidden)
                    .refreshable {
                        viewModel.fetchCategories()
                    }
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
        .onAppear {
            viewModel.fetchCategories()
        }
    }
}

#Preview {
    CategoriasView()
        .environmentObject(CategoriasViewModel())
}
