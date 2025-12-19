import SwiftUI

struct BudgetProgressCard: View {
    let budget: Budget
    
    // Computed color based on progress
    var progressColor: Color {
        if budget.progress >= 1.0 { return .red }
        if budget.progress >= 0.8 { return .orange }
        return Color(hex: "#5B259F")
    }
    
    var body: some View {
        VStack(alignment: .leading, spacing: 12) {
            HStack {
                Text(budget.category)
                    .font(.system(size: 16, weight: .semibold))
                    .foregroundColor(.black)
                
                Spacer()
                
                Text(String(format: "%.0f%%", budget.progress * 100))
                    .font(.system(size: 14, weight: .bold))
                    .foregroundColor(progressColor)
            }
            
            // Progress Bar
            GeometryReader { geometry in
                ZStack(alignment: .leading) {
                    RoundedRectangle(cornerRadius: 10)
                        .fill(Color.gray.opacity(0.1))
                        .frame(height: 10)
                    
                    RoundedRectangle(cornerRadius: 10)
                        .fill(progressColor)
                        .frame(width: min(geometry.size.width * budget.progress, geometry.size.width), height: 10)
                        .animation(.linear(duration: 0.5), value: budget.progress)
                }
            }
            .frame(height: 10)
            
            HStack {
                VStack(alignment: .leading) {
                    Text("Gastado")
                        .font(.system(size: 12))
                        .foregroundColor(.gray)
                    Text(((budget.spent ?? 0.0) as NSNumber), formatter: currencyFormatter)
                        .font(.system(size: 14, weight: .semibold))
                        .foregroundColor(.black)
                }
                
                Spacer()
                
                VStack(alignment: .trailing) {
                    Text("Límite")
                        .font(.system(size: 12))
                        .foregroundColor(.gray)
                    Text((budget.amountLimit as NSNumber), formatter: currencyFormatter)
                        .font(.system(size: 14, weight: .semibold))
                        .foregroundColor(.gray)
                }
            }
        }
        .padding()
        .background(Color.white)
        .cornerRadius(20)
        .shadow(color: Color.black.opacity(0.05), radius: 10, x: 0, y: 4)
    }
    
    private var currencyFormatter: NumberFormatter {
        let formatter = NumberFormatter()
        formatter.numberStyle = .currency
        formatter.currencyCode = "PEN"
        return formatter
    }
}
