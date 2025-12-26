import SwiftUI

struct SettingsView: View {
    @EnvironmentObject private var authCoordinator: AuthCoordinator
    @EnvironmentObject var tabBarManager: TabBarManager
    @Environment(\.dismiss) private var dismiss
    @State private var showPremiumSheet = false
    
    
    var body: some View {
        NavigationStack {
            ZStack {
                Color(.systemGray6)
                    .ignoresSafeArea()
                
                VStack(spacing: 0) {
                    
                    HStack {
                        BackButton(action: {
                            withAnimation {
                                tabBarManager.selectedTab = 0
                            }
                        })
                        
                        Spacer()
                        
                        Text("Ajustes")
                            .font(.system(size: 24, weight: .bold))
                            .foregroundColor(.black)
                        
                        Spacer()
                        
                        
                        Color.clear.frame(width: 36, height: 36)
                    }
                    .padding(.horizontal, 20)
                    .padding(.top, 20)
                    .padding(.bottom, 30)
                    
                    ScrollView(showsIndicators: false) {
                        VStack(spacing: 20) {
                            
                            SettingsRow(
                                iconView: ProfileSettingsIcon(),
                                title: "Perfil",
                                destination: AnyView(
                                    ProfileView()
                                        .environmentObject(authCoordinator)
                                )
                            )
                            
                            SettingsRow(
                                iconView: NotificationSettingsIcon(),
                                title: "Notificaciones",
                                destination: AnyView(NotificationSettingsView())
                            )
                            
                            SettingsRow(
                                iconView: WalletSettingsIcon(),
                                title: "Cartera",
                                destination: AnyView(WalletView())
                            )
                            
                            SettingsRow(
                                iconView: BankAccountsSettingsIcon(),
                                title: "Cuentas Conectadas",
                                destination: AnyView(BankAccountsSettingsView())
                            )
                            
                            SettingsRow(
                                iconView: ConfigSettingsIcon(),
                                title: "Configuración de sesión",
                                destination: AnyView(SessionConfigView())
                            )
                            
                            SettingsRow(
                                iconView: ServiceSettingsIcon(),
                                title: "Centro de servicio",
                                destination: AnyView(ServiceCenterView())
                            )
                            
                            
                            SettingsRow(
                                iconView: AIAdvisorSettingsIcon(),
                                title: "Zyra AI Advisor",
                                destination: AnyView(AIAdvisorView())
                            )
                            
                            SettingsRow(
                                iconView: PremiumSettingsIcon(),
                                title: "Zyra Premium",
                                destination: AnyView(PremiumView())
                            )
                            
                            
                            Button(action: {
                                authCoordinator.logout()
                            }) {
                                VStack(spacing: 12) {
                                    ZStack {
                                        Circle()
                                            .stroke(Color(hex: "#E0E0E0"), lineWidth: 0.5)
                                            .frame(width: 64, height: 64)
                                        
                                        LogoutIcon()
                                    }
                                    
                                    Text("Finalizar la sesión")
                                        .font(.system(size: 16, weight: .semibold))
                                        .foregroundColor(Color(hex: "#5B259F"))
                                }
                                .padding(.top, 40)
                            }
                        }
                        .padding(.horizontal, 20)
                        .padding(.bottom, 40)
                    }
                }
            }
            .navigationBarHidden(true)
            .sheet(isPresented: $showPremiumSheet) {
                PremiumView()
                    .environmentObject(tabBarManager)
            }
            .onAppear {
                tabBarManager.show()
            }
        }
    }
}

#Preview {
    SettingsView()
        .environmentObject(AuthCoordinator())
        .environmentObject(TabBarManager())
}
