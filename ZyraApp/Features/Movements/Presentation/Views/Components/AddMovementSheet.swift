import SwiftUI

struct AddMovementSheet: View {
    @Environment(\.dismiss) private var dismiss
    @ObservedObject var viewModel: MovementsViewModel
    
    @State private var selectedType: MovementType = .income
    @State private var description: String = ""
    @State private var amount: String = ""
    @State private var selectedCategory: String = "Salario"
    @State private var selectedIcon: String = "💰"
    
    let categories = [
        ("Salario", "💰"),
        ("Compras", "🛒"),
        ("Comida", "🍔"),
        ("Transporte", "🚗")
    ]
    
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
                
               
                VStack(alignment: .leading, spacing: 12) {
                    Text("Categoria")
                        .font(.system(size: 16, weight: .semibold))
                        .foregroundColor(.black)
                    
                    HStack(spacing: 16) {
                        ForEach(categories, id: \.0) { category in
                            Button(action: {
                                selectedCategory = category.0
                                selectedIcon = category.1
                            }) {
                                VStack(spacing: 8) {
                                    Text(category.1)
                                        .font(.system(size: 28))
                                        .frame(width: 50, height: 50)
                                        .background(
                                            Circle()
                                                .fill(Color.white)
                                                .shadow(radius: selectedCategory == category.0 ? 5 : 2)
                                        )
                                    
                                    Text(category.0)
                                        .font(.system(size: 12))
                                        .foregroundColor(.gray)
                                }
                            }
                        }
                    }
                }
                .padding(.horizontal)
                
                Spacer()
                
                
                Button(action: {
                    guard !description.isEmpty,
                          !amount.isEmpty,
                          let amountValue = Double(amount) else {
                        return
                    }
                    
                    viewModel.addMovement(
                        type: selectedType,
                        description: description,
                        amount: amountValue,
                        category: selectedCategory,
                        categoryIcon: selectedIcon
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
            }
            .background(Color(.systemGray6))
        }
    }
}

#Preview {
    AddMovementSheet(viewModel: MovementsViewModel.mock())
}
