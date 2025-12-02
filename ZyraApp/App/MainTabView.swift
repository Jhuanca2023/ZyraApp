import SwiftUI

struct MainTabView: View {
    @EnvironmentObject private var authCoordinator: AuthCoordinator
    
    var body: some View {
        TabView {
            // Pantalla de Inicio
            NavigationView {
                VStack {
                    Text("Bienvenido a ZyraApp")
                        .font(.title)
                        .padding()
                    
                    Button(action: {
                        authCoordinator.logout()
                    }) {
                        Text("Cerrar Sesión")
                            .foregroundStyle(.white)
                            .padding()
                            .background(Color.zyraPrimary)
                            .cornerRadius(10)
                    }
                }
                .navigationTitle("Inicio")
            }
            .tabItem {
                Label("Inicio", systemImage: "house.fill")
            }
            
            // Pantalla de Perfil
            NavigationView {
                VStack(spacing: 20) {
                    Image(systemName: "person.circle.fill")
                        .resizable()
                        .scaledToFit()
                        .frame(width: 100, height: 100)
                        .foregroundColor(.zyraSecondary)
                    
                    Text("Perfil de Usuario")
                        .font(.title2)
                        .bold()
                    
                    // Aquí puedes agregar más información del perfil
                    
                    Spacer()
                }
                .padding()
                .navigationTitle("Mi Perfil")
            }
            .tabItem {
                Label("Perfil", systemImage: "person.fill")
            }
        }
        .accentColor(.zyraPrimary) // Color de acento para las pestañas
    }
}

#Preview {
    MainTabView()
        .environmentObject(AuthCoordinator())
}
