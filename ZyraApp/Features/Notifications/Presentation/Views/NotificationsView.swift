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
                    VStack(alignment: .leading, spacing: 16) {
                        ForEach(viewModel.notifications) { item in
                            NotificationItem(notification: item)
                        }
                        
                        if viewModel.notifications.isEmpty && !viewModel.isLoading {
                            VStack(spacing: 20) {
                                Spacer().frame(height: 100)
                                Image(systemName: "bell.slash")
                                    .font(.system(size: 50))
                                    .foregroundColor(.gray.opacity(0.3))
                                Text("No tienes notificaciones")
                                    .font(.system(size: 16))
                                    .foregroundColor(.gray)
                                Spacer()
                            }
                            .frame(maxWidth: .infinity)
                        }
                    }
                    .padding(.vertical)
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
