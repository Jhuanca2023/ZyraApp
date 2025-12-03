import SwiftUI

struct NotificationsView: View {
    
    @StateObject private var viewModel = NotificationsViewModel()
    
    var body: some View {
        ScrollView {
            VStack(alignment: .leading) {
                
                Text("Notificaciones")
                    .font(.system(size: 30, weight: .bold))
                    .padding(.bottom, 20)
                
                Text("Nuevo")
                    .font(.system(size: 18, weight: .light))
                    .foregroundColor(.gray.opacity(0.6))
                    .padding(.top, 30)
                
             
                ForEach(viewModel.notifications.prefix(2)) { item in
                    NotificationItem(notification: item)
                }
                
                Text("Reciente")
                    .font(.system(size: 18, weight: .light))
                    .foregroundColor(.gray.opacity(0.6))
                    .padding(.top, 10)
                
            
                ForEach(viewModel.notifications) { item in
                    NotificationItem(notification: item)
                }
            }
            .padding()
        }
    }
}

#Preview {
    NotificationsView()
}
