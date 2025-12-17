import SwiftUI

struct FloatingTabBarView: View {
    @State private var selectedTab = 0
    @StateObject private var tabBarManager = TabBarManager()
    
    var body: some View {
        ZStack {
            
            Group {
                switch selectedTab {
                case 0:
                    DashboardView()
                case 1:
                    BudgetsView()
                case 2:
                    NotificationsView()
                case 3:
                    SettingsView()
                default:
                    DashboardView()
                }
            }
            .environmentObject(tabBarManager) // Inject manager to children
            
            
            if tabBarManager.isVisible {
                VStack {
                    Spacer()
                    
                    HStack {
                        TabBarButton(
                            iconType: .wallet,
                            index: 0,
                            selectedTab: $selectedTab
                        )
                        
                        Spacer()
                        
                        TabBarButton(
                            iconType: .chart,
                            index: 1,
                            selectedTab: $selectedTab
                        )
                        
                        Spacer()
                        
                        TabBarButton(
                            iconType: .bell,
                            index: 2,
                            selectedTab: $selectedTab
                        )
                        
                        Spacer()
                        
                        TabBarButton(
                            iconType: .settings,
                            index: 3,
                            selectedTab: $selectedTab
                        )
                    }
                    .padding(.horizontal, 30)
                    .padding(.vertical, 12)
                    .background(Color(hex: "#2F1155"))
                    .cornerRadius(30)
                    .padding(.bottom, 20)
                    .padding(.horizontal, 20)
                    .shadow(radius: 10)
                }
                .transition(.move(edge: .bottom))
            }
        }
    }
}

#Preview {
    FloatingTabBarView()
}
