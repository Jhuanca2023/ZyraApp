import SwiftUI

struct MovementsView: View {
    @StateObject private var viewModel = MovementsViewModel()
    @EnvironmentObject var tabBarManager: TabBarManager
    @Environment(\.dismiss) private var dismiss
    @State private var showAddSheet = false
    @State private var showFilters = false
    @State private var showExport = false
    @State private var selectedMovement: Movement?
    @State private var showCategoryPicker = false
    
    var body: some View {
        ZStack {
            Color(.systemGray6).ignoresSafeArea()
            
            VStack(spacing: 0) {
                
                HStack {
                    BackButton(action: {
                        dismiss()
                    })
                    
                    Spacer()
                    
                    Text("Movimientos")
                        .font(.system(size: 24, weight: .bold))
                        .foregroundColor(.black)
                    
                    Spacer()
                    
                    HStack(spacing: 12) {
                        Button {
                           showFilters = true
                        } label: {
                            Image(systemName: "line.3.horizontal.decrease.circle")
                                .font(.system(size: 22))
                                .foregroundColor(.black)
                        }
                        
                        Button {
                           showExport = true
                        } label: {
                            Image(systemName: "square.and.arrow.up")
                                .font(.system(size: 22))
                                .foregroundColor(.black)
                        }
                    }
                }
                .padding(.horizontal, 20)
                .padding(.top, 20)
                .padding(.bottom, 20)
                
                
                if !viewModel.filterViewModel.selectedCategories.isEmpty || viewModel.filterViewModel.minAmount != "" {
                     HStack {
                         Text("Filtros activos")
                             .font(.caption)
                             .foregroundColor(.white)
                             .padding(.horizontal, 10)
                             .padding(.vertical, 4)
                             .background(Color.blue)
                             .cornerRadius(10)
                         Spacer()
                         Button("Borrar") {
                             viewModel.filterViewModel.reset()
                         }
                         .font(.caption)
                         .foregroundColor(.red)
                     }
                     .padding(.horizontal, 20)
                     .padding(.bottom, 10)
                }
                
               
                HStack(spacing: 12) {
                    TabButton(
                        title: "Todos",
                        isSelected: viewModel.selectedTab == 0,
                        action: { viewModel.selectedTab = 0 }
                    )
                    
                    TabButton(
                        title: "Gastos",
                        isSelected: viewModel.selectedTab == 1,
                        action: { viewModel.selectedTab = 1 }
                    )
                    
                    TabButton(
                        title: "Ingresos",
                        isSelected: viewModel.selectedTab == 2,
                        action: { viewModel.selectedTab = 2 }
                    )
                }
                .padding(.horizontal)
                .padding(.bottom, 20)
                
               
                if viewModel.filteredMovements.isEmpty {
                   
                    VStack(spacing: 16) {
                        Text("No hay movimientos registrados")
                            .font(.system(size: 16))
                            .foregroundColor(.gray)
                            .padding(.top, 60)
                        
                        Spacer()
                    }
                } else {
                   
                    List {
                        ForEach(viewModel.filteredMovements, id: \.id) { movement in
                            MovementItem(movement: movement)
                                .listRowSeparator(.hidden)
                                .listRowBackground(Color.clear)
                                .listRowInsets(EdgeInsets(top: 8, leading: 20, bottom: 8, trailing: 20))
                                .onTapGesture {
                                    selectedMovement = movement
                                    showCategoryPicker = true
                                }
                                .swipeActions(edge: .trailing, allowsFullSwipe: true) {
                                    Button(role: .destructive) {
                                        viewModel.deleteMovement(movement)
                                    } label: {
                                        Label("Eliminar", systemImage: "trash")
                                    }
                                    .tint(.red)
                                }
                        }
                    }
                    .listStyle(.plain)
                    .scrollContentBackground(.hidden)
                    .padding(.bottom, 80)
                }
            }
            
           
            VStack {
                Spacer()
                HStack {
                    Spacer()
                    FloatingActionButton(action: {
                        showAddSheet = true
                    })
                    .padding(.trailing, 20)
                    .padding(.bottom, 110)
                }
            }
        }
        .navigationBarHidden(true)
        .onAppear {
            tabBarManager.show()
        }
        .sheet(isPresented: $showAddSheet) {
            AddMovementSheet(viewModel: viewModel)
                .presentationDetents([.large])
        }
        .sheet(isPresented: $showFilters) {
            AdvancedFiltersView(
                viewModel: viewModel.filterViewModel,
                isPresented: $showFilters,
                onApply: {
                  
                }
            )
        }
        .sheet(isPresented: $showExport) {
            ExportOptionsView(isPresented: $showExport) { format in
                viewModel.exportData(format: format)
            }
            .presentationDetents([.height(300)])
        }
        .sheet(isPresented: $showCategoryPicker) {
            if let movement = selectedMovement {
                CategoryPickerSheet(
                    movement: movement,
                    categories: viewModel.categories,
                    onSelect: { category in
                        Task {
                            await viewModel.updateCategory(for: movement, to: category)
                        }
                        showCategoryPicker = false
                    }
                )
            }
        }
        .sheet(isPresented: $viewModel.showShareSheet) {
            if let url = viewModel.exportedFileURL {
                ShareSheet(activityItems: [url])
            }
        }
    }
}

struct CategoryPickerSheet: View {
    let movement: Movement
    let categories: [CategoriaModel]
    let onSelect: (CategoriaModel) -> Void

    private var filteredCategories: [CategoriaModel] {
        categories.filter { $0.type == (movement.type == .expense ? .expense : .income) }
    }

    var body: some View {
        NavigationStack {
            List {
                ForEach(filteredCategories) { category in
                    Button {
                        onSelect(category)
                    } label: {
                        HStack {
                            Text(category.icon)
                            Text(category.name)
                            Spacer()
                            if category.name == movement.category {
                                Image(systemName: "checkmark")
                            }
                        }
                    }
                }
            }
            .navigationTitle("Categoría")
        }
    }
}


struct ShareSheet: UIViewControllerRepresentable {
    var activityItems: [Any]
    var applicationActivities: [UIActivity]? = nil

    func makeUIViewController(context: Context) -> UIActivityViewController {
        let controller = UIActivityViewController(activityItems: activityItems, applicationActivities: applicationActivities)
        return controller
    }

    func updateUIViewController(_ uiViewController: UIActivityViewController, context: Context) {}
}

struct TabButton: View {
    let title: String
    let isSelected: Bool
    let action: () -> Void
    
    var body: some View {
        Button(action: action) {
            Text(title)
                .font(.system(size: 16, weight: .semibold))
                .foregroundColor(isSelected ? .white : .gray)
                .frame(maxWidth: .infinity)
                .padding(.vertical, 12)
                .background(
                    isSelected
                    ? Color(hex: "#5B259F")
                    : Color.gray.opacity(0.2)
                )
                .cornerRadius(20)
        }
    }
}

#Preview {
    NavigationStack {
        MovementsView()
    }
}
