import SwiftUI



struct ProfileView: View {
    
    @StateObject private var viewModel: ProfileViewModel
    
    init(viewModel: ProfileViewModel = ProfileViewModel()) {
        _viewModel = StateObject(wrappedValue: viewModel)
    }
    
    var body: some View {
        ScrollView {
            VStack(spacing: 16) {
                
                if let user = viewModel.user {
                    
                    AvatarView(
                        name: user.name,
                        email: user.email,
                        photoURL: user.photoURL,
                        size: 120
                    )
                    .padding(.top, 20)
                    
                    Text(user.name ?? "Sin nombre")
                        .font(.system(size: 26, weight: .bold))
                    
                    Text(user.email)
                        .font(.system(size: 14))
                        .foregroundColor(.gray)
                }
                
                Divider().padding(.vertical, 8)
                
                SettingsRow(
                    icon: "person.fill",
                    title: "Cuenta conectada",
                    destination: AnyView(Text("Cuenta conectada"))
                )
                
                SettingsRow(
                    icon: "shield.lefthalf.filled",
                    title: "Privacidad y seguridad",
                    destination: AnyView(Text("Privacidad"))
                )
                
                SettingsRow(
                    icon: "gear",
                    title: "Configuración de sesión",
                    destination: AnyView(Text("Sesión"))
                )
                
                SettingsRow(
                    icon: "headphones",
                    title: "Centro de servicio",
                    destination: AnyView(Text("Servicio"))
                )
            }
            .padding(.horizontal)
        }
        .navigationTitle("Perfil")
    }
}

#Preview {
    NavigationStack {
        ProfileView(viewModel: ProfileViewModel.mock())
    }
}


