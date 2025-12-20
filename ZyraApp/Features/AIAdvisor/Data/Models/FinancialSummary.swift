import Foundation

struct FinancialSummary {
    let userName: String
    let currentMonthTotal: Double
    let previousMonthTotal: Double
    let categoryBreakdown: [String: Double]
    let topCategories: [(category: String, amount: Double, percentage: Double)]
    let monthComparison: Double
    let totalIncome: Double
    let totalExpenses: Double
    let allCategories: [String]
    
    var formattedSummary: String {
        var summary = """
        Usuario: \(userName)
        
        Resumen del mes actual:
        - Total gastado: S/\(String(format: "%.2f", currentMonthTotal))
        - Total de ingresos: S/\(String(format: "%.2f", totalIncome))
        - Balance: S/\(String(format: "%.2f", totalIncome - totalExpenses))
        
        Categorías principales:
        """
        
        for (index, category) in topCategories.prefix(5).enumerated() {
            if category.amount > 0 {
                summary += "\n\(index + 1). \(category.category): S/\(String(format: "%.2f", category.amount)) (\(String(format: "%.1f", category.percentage))%)"
            }
        }
        
        summary += "\n\nTodas las categorías configuradas: \(allCategories.joined(separator: ", "))"
        
        let comparisonText = monthComparison >= 0 ? "aumentó" : "disminuyó"
        summary += "\n\nComparación con mes anterior: \(comparisonText) \(String(format: "%.1f", abs(monthComparison)))%"
        
        return summary
    }
}
