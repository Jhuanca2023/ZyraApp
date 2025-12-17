import SwiftUI

struct MovementItem: View {
    let movement: Movement
    
    var body: some View {
        HStack(spacing: 16) {
           
            Image(systemName: movement.categoryIcon)
                .font(.system(size: 24))
                .foregroundColor(Color(hex: "#5B259F"))
                .frame(width: 50, height: 50)
                .background(Color(hex: "#5B259F").opacity(0.1))
                .clipShape(Circle())
            
            
            VStack(alignment: .leading, spacing: 4) {
                Text(movement.description)
                    .font(.system(size: 16, weight: .semibold))
                    .foregroundColor(.black)
                
                Text(movement.category)
                    .font(.system(size: 14))
                    .foregroundColor(.gray)
            }
            
            Spacer()
            
           
            Text("\(movement.type.prefix)$\(Int(movement.amount))")
                .font(.system(size: 18, weight: .bold))
                .foregroundColor(Color(hex: movement.type.color))
        }
        .padding()
        .background(Color.white)
        .cornerRadius(12)
        .shadow(color: Color.black.opacity(0.05), radius: 5, x: 0, y: 2)
    }
}

#Preview {
    VStack(spacing: 12) {
        MovementItem(
            movement: Movement(
                userId: "123",
                type: .income,
                description: "Compra supermercado",
                amount: 5000,
                category: "Compras",
                categoryIcon: "🛒"
            )
        )
        
        MovementItem(
            movement: Movement(
                userId: "123",
                type: .expense,
                description: "Netflix",
                amount: 400,
                category: "Entretenimiento",
                categoryIcon: "🎬"
            )
        )
    }
    .padding()
    .background(Color.gray.opacity(0.1))
}
