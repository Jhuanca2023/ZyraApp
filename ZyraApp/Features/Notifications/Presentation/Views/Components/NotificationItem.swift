import SwiftUI

struct NotificationItem: View {
    
    let notification: NotificationModel
    
    var iconColor: Color {
        switch notification.type {
        case .ingreso: return .green
        case .retiro: return .red
        case .suscripcion: return .purple
        case .exportacion: return .blue
        case .meta: return Color(hex: "#5B259F")
        }
    }
    
    var iconSymbol: String {
        switch notification.type {
        case .ingreso: return "arrow.down"
        case .retiro: return "arrow.up"
        case .suscripcion: return "star.fill"
        case .exportacion: return "doc.fill"
        case .meta: return "target"
        }
    }
    
    var body: some View {
        HStack(alignment: .top, spacing: 12) {
            
            ZStack {
                Circle()
                    .stroke(iconColor.opacity(0.2), lineWidth: 3)
                    .frame(width: 40, height: 40)
                
                Image(systemName: iconSymbol)
                    .font(.system(size: 16, weight: .bold))
                    .foregroundColor(iconColor)
            }
            
            VStack(alignment: .leading, spacing: 4) {
                Text(notification.formattedDate)
                    .font(.system(size: 12))
                    .foregroundColor(.gray)
                
                Text(notification.message)
                    .font(.system(size: 16, weight: .semibold))
                    .foregroundColor(.black)
                    .fixedSize(horizontal: false, vertical: true)
                
                if let amount = notification.amount {
                    Text("Monto: S/ \(String(format: "%.2f", amount))")
                        .font(.system(size: 14))
                        .foregroundColor(.gray)
                }
                
                Text(notification.app)
                    .font(.system(size: 12))
                    .foregroundColor(.gray.opacity(0.6))
            }
            
            Spacer()
        }
        .padding()
        .frame(maxWidth: .infinity)
        .background(Color.white)
        .cornerRadius(18)
        .shadow(color: .black.opacity(0.05), radius: 8, x: 0, y: 4)
        .padding(.horizontal)
    }
}

