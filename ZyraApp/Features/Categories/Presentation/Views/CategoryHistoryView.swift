import SwiftUI
import FirebaseAuth

struct CategoryHistoryView: View {
    let category: CategoriaModel
    @StateObject private var movementsViewModel = MovementsViewModel()
    @Environment(\.dismiss) private var dismiss
    @EnvironmentObject var tabBarManager: TabBarManager
    
    var filteredMovements: [Movement] {
        movementsViewModel.movements.filter { $0.category == category.name }
    }
    
    var totalAmount: Double {
        filteredMovements.reduce(0.0) { total, movement in
            if movement.type == .income {
                return total + movement.amount
            } else {
                return total - movement.amount
            }
        }
    }
    
    var totalIncome: Double {
        filteredMovements.filter { $0.type == .income }.reduce(0.0) { $0 + $1.amount }
    }
    
    var totalExpense: Double {
        filteredMovements.filter { $0.type == .expense }.reduce(0.0) { $0 + $1.amount }
    }
    
    var body: some View {
        ZStack {
            Color(.systemGray6).ignoresSafeArea()
            
            VStack(spacing: 0) {
                // Header
                HStack {
                    BackButton(action: {
                        dismiss()
                    })
                    
                    Spacer()
                    
                    Text(category.name)
                        .font(.system(size: 20, weight: .bold))
                        .foregroundColor(.black)
                    
                    Spacer()
                    
                    Color.clear.frame(width: 36, height: 36)
                }
                .padding(.horizontal, 20)
                .padding(.top, 20)
                .padding(.bottom, 10)
                
                // Category Icon
                CategoryIconView(icon: category.icon, colorHex: category.color, size: 80, fontSize: 40)
                    .padding(.top, 20)
                
                // Statistics
                VStack(spacing: 12) {
                    HStack(spacing: 20) {
                        StatCard(title: "Total", amount: totalAmount, color: totalAmount >= 0 ? .green : .red)
                        StatCard(title: "Ingresos", amount: totalIncome, color: .green)
                        StatCard(title: "Gastos", amount: totalExpense, color: .red)
                    }
                    .padding(.horizontal)
                    
                    Text("\(filteredMovements.count) transacciones")
                        .font(.system(size: 14))
                        .foregroundColor(.gray)
                }
                .padding(.vertical, 20)
                
                // Transactions List
                if filteredMovements.isEmpty {
                    VStack(spacing: 20) {
                        Spacer()
                        Image(systemName: "tray")
                            .font(.system(size: 50))
                            .foregroundColor(.gray.opacity(0.3))
                        Text("No hay transacciones en esta categoría")
                            .font(.system(size: 16))
                            .foregroundColor(.gray)
                        Spacer()
                    }
                } else {
                    ScrollView {
                        VStack(spacing: 12) {
                            ForEach(filteredMovements) { movement in
                                MovementRow(movement: movement)
                            }
                        }
                        .padding(.horizontal)
                        .padding(.bottom, 100)
                    }
                }
            }
        }
        .navigationBarHidden(true)
        .onAppear {
            tabBarManager.hide()
        }
    }
}

// MARK: - Helper Functions
private func formatMovementDate(_ date: Date) -> String {
    let formatter = DateFormatter()
    formatter.dateFormat = "dd MMM yyyy, h:mm a"
    formatter.locale = Locale(identifier: "es_ES")
    return formatter.string(from: date)
}

struct StatCard: View {
    let title: String
    let amount: Double
    let color: Color
    
    var body: some View {
        VStack(spacing: 4) {
            Text(title)
                .font(.system(size: 12))
                .foregroundColor(.gray)
            Text("S/. \(String(format: "%.2f", abs(amount)))")
                .font(.system(size: 16, weight: .bold))
                .foregroundColor(color)
        }
        .frame(maxWidth: .infinity)
        .padding(.vertical, 12)
        .background(Color.white)
        .cornerRadius(12)
        .shadow(color: .black.opacity(0.05), radius: 4, x: 0, y: 2)
    }
}

struct MovementRow: View {
    let movement: Movement
    
    var body: some View {
        HStack(spacing: 12) {
            CategoryIconView(icon: movement.categoryIcon, colorHex: movement.categoryColor, size: 50, fontSize: 20)
            
            VStack(alignment: .leading, spacing: 4) {
                Text(movement.description)
                    .font(.system(size: 16, weight: .semibold))
                    .foregroundColor(.black)
                
                Text(formatMovementDate(movement.date))
                    .font(.system(size: 12))
                    .foregroundColor(.gray)
            }
            
            Spacer()
            
            Text("\(movement.type == .income ? "+" : "-") S/. \(String(format: "%.2f", movement.amount))")
                .font(.system(size: 16, weight: .bold))
                .foregroundColor(movement.type == .income ? .green : .red)
        }
        .padding()
        .background(Color.white)
        .cornerRadius(12)
        .shadow(color: .black.opacity(0.05), radius: 4, x: 0, y: 2)
    }
}
