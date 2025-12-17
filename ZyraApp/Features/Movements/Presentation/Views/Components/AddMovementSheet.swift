import SwiftUI

struct AddMovementSheet: View {
    @Environment(\.dismiss) private var dismiss
    @ObservedObject var viewModel: MovementsViewModel
    @StateObject private var cardsViewModel = CardsViewModel()
    
    @State private var selectedType: MovementType = .income
    @State private var description: String = ""
    @State private var amount: String = ""
    @State private var selectedCategory: CategoriaModel?
    @State private var selectedIcon: String = "cart.fill"
    @State private var selectedCardId: String = ""
    
   
    var preSelectedCardId: String?
    
    private func loadCategories() {
        guard let user = authRepository.currentUser else { return }
        Task {
            do {
                let fetched = try await categoriesRepository.fetchCategories(for: user.id)
                await MainActor.run {
                    self.categories = fetched
                    
                    if let first = filteredCategories.first {
                        selectedCategory = first
                        selectedIcon = first.icon
                    }
                }
            } catch {
                print("Error cargando categorías: \(error)")
            }
        }
    }
    
    private func loadCards() {
        Task {
            await cardsViewModel.fetchCards()
            await MainActor.run {
                if let preSelected = preSelectedCardId {
                    selectedCardId = preSelected
                } else if let firstCard = cardsViewModel.cards.first {
                    selectedCardId = firstCard.id ?? ""
                }
            }
        }
    }
    
    @State private var categories: [CategoriaModel] = []
    private let categoriesRepository = CategoriesRepository()
    private let authRepository = AuthRepository()
    
    var filteredCategories: [CategoriaModel] {
        categories.filter { $0.type.rawValue == (selectedType == .income ? "Ingreso" : "Gasto") }
    }
    
    var body: some View {
        NavigationStack {
            VStack(spacing: 24) {
                
                HStack {
                    Text("Nueva Transaccion")
                        .font(.system(size: 24, weight: .bold))
                        .foregroundColor(.black)
                    
                    Spacer()
                    
                    Button(action: { dismiss() }) {
                        Image(systemName: "xmark")
                            .font(.system(size: 18, weight: .semibold))
                            .foregroundColor(.gray)
                    }
                }
                .padding(.horizontal)
                .padding(.top, 20)
                
               
                HStack(spacing: 12) {
                    Button(action: {
                        selectedType = .expense
                    }) {
                        Text("Gastos")
                            .font(.system(size: 16, weight: . semibold))
                            .foregroundColor(selectedType == .expense ? .white : .black)
                            .frame(maxWidth: .infinity)
                            .padding(.vertical, 14)
                            .background(
                                selectedType == .expense
                                ? Color.gray.opacity(0.3)
                                : Color.clear
                            )
                            .cornerRadius(15)
                    }
                    
                    Button(action: {
                        selectedType = .income
                    }) {
                        Text("Ingresos")
                            .font(.system(size: 16, weight: .semibold))
                            .foregroundColor(selectedType == .income ? .white : .black)
                            .frame(maxWidth: .infinity)
                            .padding(.vertical, 14)
                            .background(
                                selectedType == .income
                                ? Color(hex: "#5B259F")
                                : Color.clear
                            )
                            .cornerRadius(15)
                    }
                }
                .padding(.horizontal)
                
               
                VStack(alignment: .leading, spacing: 8) {
                    Text("Descripcion")
                        .font(.system(size: 16, weight: .semibold))
                        .foregroundColor(.black)
                    
                    TextField("ej. Compra en Supermercado", text: $description)
                        .padding()
                        .background(Color.gray.opacity(0.1))
                        .cornerRadius(12)
                }
                .padding(.horizontal)
                
               
                VStack(alignment: .leading, spacing: 8) {
                    Text("Monto")
                        .font(.system(size: 16, weight: .semibold))
                        .foregroundColor(.black)
                    
                    TextField("5000", text: $amount)
                        .keyboardType(.numberPad)
                        .padding()
                        .background(Color.gray.opacity(0.1))
                        .cornerRadius(12)
                }
                .padding(.horizontal)
                
                // Card Selection
                VStack(alignment: .leading, spacing: 8) {
                    Text("Tarjeta")
                        .font(.system(size: 16, weight: .semibold))
                        .foregroundColor(.black)
                    
                    if cardsViewModel.isLoading {
                        ProgressView()
                    } else {
                        Menu {
                            ForEach(cardsViewModel.cards) { card in
                                Button(action: {
                                    selectedCardId = card.id ?? ""
                                }) {
                                    HStack {
                                        Text(card.cardName)
                                        Spacer()
                                        if card.id == selectedCardId {
                                            Image(systemName: "checkmark")
                                        }
                                    }
                                }
                            }
                        } label: {
                            HStack {
                                if let card = cardsViewModel.cards.first(where: { $0.id == selectedCardId }) {
                                    Text(card.cardName)
                                        .foregroundColor(.black)
                                    Spacer()
                                    Text(card.maskedCardNumber)
                                        .foregroundColor(.gray)
                                        .font(.caption)
                                } else {
                                    Text("Seleccionar Tarjeta")
                                        .foregroundColor(.gray)
                                }
                                
                                Spacer()
                                Image(systemName: "chevron.down")
                                    .font(.caption)
                                    .foregroundColor(.gray)
                            }
                            .padding()
                            .background(Color.gray.opacity(0.1))
                            .cornerRadius(12)
                        }
                    }
                }
                .padding(.horizontal)
                
               
                VStack(alignment: .leading, spacing: 12) {
                    Text("Categoria")
                        .font(.system(size: 16, weight: .semibold))
                        .foregroundColor(.black)
                    
                    ScrollView(.horizontal, showsIndicators: false) {
                        HStack(spacing: 16) {
                            ForEach(filteredCategories) { category in
                                Button(action: {
                                    selectedCategory = category
                                    selectedIcon = category.icon
                                }) {
                                    VStack(spacing: 8) {
                                        Image(systemName: category.icon)
                                            .font(.system(size: 20))
                                            .foregroundColor(.white)
                                            .frame(width: 50, height: 50)
                                            .background(
                                                Circle()
                                                    .fill(Color(hex: category.color))
                                            )
                                            .overlay(
                                                Circle()
                                                    .stroke(selectedCategory?.id == category.id ? Color.black : Color.clear, lineWidth: 2)
                                            )
                                            .shadow(radius: selectedCategory?.id == category.id ? 4 : 1)
                                        
                                        Text(category.name)
                                            .font(.system(size: 12))
                                            .foregroundColor(.gray)
                                    }
                                }
                            }
                            
                            
                            if filteredCategories.isEmpty {
                                Text("No hay categorías")
                                    .foregroundColor(.gray)
                                    .padding()
                            }
                        }
                        .padding(.vertical, 5)
                    }
                }
                .padding(.horizontal)
                
                Spacer()
                
                
                Button(action: {
                    guard !description.isEmpty,
                          !amount.isEmpty,
                          let amountValue = Double(amount),
                          !selectedCardId.isEmpty else {
                        return
                    }
                    
                    viewModel.addMovement(
                        type: selectedType,
                        description: description,
                        amount: amountValue,
                        category: selectedCategory?.name ?? "General",
                        categoryIcon: selectedIcon,
                        cardId: selectedCardId
                    )
                    
                    dismiss()
                }) {
                    Text("Agregar Transaccion")
                        .font(.system(size: 18, weight: .semibold))
                        .foregroundColor(.white)
                        .frame(maxWidth: .infinity)
                        .padding()
                        .background(Color(hex: "#5B259F"))
                        .cornerRadius(15)
                }
                .padding(.horizontal)
                .padding(.bottom, 30)
                .disabled(selectedCardId.isEmpty)
                .opacity(selectedCardId.isEmpty ? 0.6 : 1.0)
            }
            .background(Color(.systemGray6))
        }

        .onAppear {
            loadCategories()
            loadCards()
        }
        .onChange(of: selectedType) {
            
            if let first = filteredCategories.first {
                selectedCategory = first
                selectedIcon = first.icon
            } else {
                selectedCategory = nil
            }
        }
    }
}

#Preview {
    AddMovementSheet(viewModel: MovementsViewModel())
}
