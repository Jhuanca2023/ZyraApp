import SwiftUI

struct CreateBudgetView: View {
    @ObservedObject var viewModel: BudgetsViewModel
    @Environment(\.dismiss) var dismiss
    
    @State private var selectedCategory = ""
    @State private var limitAmount = ""
    @State private var isLoading = false
    
    var body: some View {
        NavigationStack {
            Form {
                Section(header: Text("Detalles del Presupuesto")) {
                    Picker("Categoría", selection: $selectedCategory) {
                        if viewModel.availableCategories.isEmpty {
                            Text("Cargando categorías...").tag("")
                        } else {
                            ForEach(viewModel.availableCategories, id: \.self) { category in
                                Text(category).tag(category)
                            }
                        }
                    }
                    
                    TextField("Límite Mensual (S/.)", text: $limitAmount)
                        .keyboardType(.decimalPad)
                }
                
                Section {
                    Button(action: createBudget) {
                        if isLoading {
                            ProgressView()
                        } else {
                            Text("Guardar Presupuesto")
                                .frame(maxWidth: .infinity)
                                .foregroundColor(Color(hex: "#5B259F"))
                        }
                    }
                    .disabled(limitAmount.isEmpty || isLoading)
                }
            }
            .navigationTitle("Nuevo Presupuesto")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .cancellationAction) {
                    Button("Cancelar") { dismiss() }
                }
            }
            .onAppear {
                if selectedCategory.isEmpty && !viewModel.availableCategories.isEmpty {
                    selectedCategory = viewModel.availableCategories[0]
                }
            }
            .onChange(of: viewModel.availableCategories) { oldValue, newValue in
                if selectedCategory.isEmpty && !newValue.isEmpty {
                    selectedCategory = newValue[0]
                }
            }
        }
    }
    
    private func createBudget() {
        guard let amount = Double(limitAmount) else { return }
        
        isLoading = true
        Task {
            let success = await viewModel.addBudget(category: selectedCategory, amount: amount)
            isLoading = false
            if success {
                dismiss()
            }
        }
    }
}
