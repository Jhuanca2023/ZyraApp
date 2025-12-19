import SwiftUI

struct NotificationItem: View {
    
    let notification: NotificationModel
    
    var iconColor: Color {
        switch notification.type {
        case .ingreso: return .green
        case .retiro: return .red
        }
    }
    
    var iconSymbol: String {
        switch notification.type {
        case .ingreso: return "arrow.down"
        case .retiro: return "arrow.up"
        }
    }
    
    var body: some View {
        HStack(alignment: .top, spacing: 12) {
            
            ZStack {
                Circle()
                    .stroke(iconColor, lineWidth: 3)
                    .frame(width: 36, height: 36)
                
                Image(systemName: iconSymbol)
                    .font(.system(size: 14, weight: .bold))
                    .foregroundColor(iconColor)
            }
            
            VStack(alignment: .leading, spacing: 4) {
                Text(notification.date)
                    .font(.system(size: 13))
                    .foregroundColor(.gray.opacity(0.7))
                
                Text(notification.message)
                    .font(.system(size: 17, weight: .semibold))
                    .foregroundColor(.black)
                
                Text(notification.app)
                    .font(.system(size: 14))
                    .foregroundColor(.gray.opacity(0.6))
            }
            
            Spacer()
        }
        .padding()
        .frame(maxWidth: .infinity)     // 🔥 Hace que TODOS los cards midan igual
        .background(Color.white)
        .cornerRadius(18)
        .shadow(color: .black.opacity(0.08), radius: 10, x: 0, y: 4)
        .padding(.horizontal)           // 🔥 Mantiene margen uniforme
    }
}

