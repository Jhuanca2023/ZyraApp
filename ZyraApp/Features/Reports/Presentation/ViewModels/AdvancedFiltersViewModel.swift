import SwiftUI
import Combine
import FirebaseAuth

class AdvancedFiltersViewModel: ObservableObject {
    @Published var startDate: Date = Calendar.current.date(byAdding: .month, value: -1, to: Date())!
    @Published var endDate: Date = Date()
    @Published var minAmount: String = ""
    @Published var maxAmount: String = ""
    @Published var selectedCategories: Set<String> = []
    @Published var allCategories: [String] = []
    
    private let categoriesRepository = CategoriesRepository()
    
    func loadCategories() async {
        guard let userId = Auth.auth().currentUser?.uid else { return }
        
        do {
            let categories = try await categoriesRepository.fetchCategories(for: userId)
            self.allCategories = categories.map { $0.name }
            
            if !allCategories.contains("General") {
                allCategories.append("General")
            }
        } catch {
            print("Error loading categories for filters: \(error)")
            self.allCategories = ["Alimentación", "Transporte", "Compras", "Entretenimiento", "Servicios", "Salud", "Educación", "Hogar", "Ingresos", "General"]
        }
    }

    
    
    func setDateRange(_ range: DateRangeOption) {
        let calendar = Calendar.current
        let today = Date()
        endDate = today
        
        switch range {
        case .last7Days:
            startDate = calendar.date(byAdding: .day, value: -7, to: today)!
        case .thisMonth:
            startDate = calendar.date(from: calendar.dateComponents([.year, .month], from: today))!
        case .lastMonth:
            let lastMonth = calendar.date(byAdding: .month, value: -1, to: today)!
            let components = calendar.dateComponents([.year, .month], from: lastMonth)
            startDate = calendar.date(from: components)!
            endDate = calendar.date(byAdding: DateComponents(month: 1, day: -1), to: startDate)!
        case .last3Months:
            startDate = calendar.date(byAdding: .month, value: -3, to: today)!
        }
    }
    
    func reset() {
        startDate = Calendar.current.date(byAdding: .month, value: -1, to: Date())!
        endDate = Date()
        minAmount = ""
        maxAmount = ""
        selectedCategories = []
    }
}

enum DateRangeOption: String, CaseIterable, Identifiable {
    case last7Days = "Últimos 7 días"
    case thisMonth = "Este mes"
    case lastMonth = "Mes pasado"
    case last3Months = "Últimos 3 meses"
    
    var id: String { self.rawValue }
}
