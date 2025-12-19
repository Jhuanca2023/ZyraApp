import SwiftUI

struct NotificationsView: View {
    @Environment(\.dismiss) private var dismiss
    @EnvironmentObject var tabBarManager: TabBarManager
    @StateObject private var viewModel = NotificationsViewModel()
    
    var body: some View {
        ZStack {
            Color(.systemGray6).ignoresSafeArea()
            
            VStack(spacing: 0) {
              
                HStack {
                    BackButton(action: {
                        withAnimation {
                            tabBarManager.selectedTab = 0
                        }
                    })
                    
                    Spacer()
                    
                    Text("Notificaciones")
                        .font(.system(size: 20, weight: .bold))
                        .foregroundColor(.black)
                    
                    Spacer()
                    
                    Color.clear.frame(width: 36, height: 36)
                }
                .padding(.horizontal, 20)
                .padding(.top, 20)
                .padding(.bottom, 10)
                
                ScrollView {
                    VStack(alignment: .leading) {
                        
                        Text("Nuevo")
                            .font(.system(size: 18, weight: .light))
                            .foregroundColor(.gray.opacity(0.6))
                            .padding(.top, 10)
                        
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
        .navigationBarHidden(true)
        .onAppear {
            tabBarManager.show()
        }
    }
}

#Preview {
    NotificationsView()
}
