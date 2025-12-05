import SwiftUI

struct ProfileView: View {
    @StateObject private var viewModel: ProfileViewModel
    @Environment(\.dismiss) private var dismiss
    
    init(viewModel: ProfileViewModel = ProfileViewModel()) {
        _viewModel = StateObject(wrappedValue: viewModel)
    }
    
    var body: some View {
        ZStack {
            Color(.systemGray6)
                .ignoresSafeArea()
            
            VStack(spacing: 0) {
                // Header con botón de regreso
                HStack {
                    BackButton(action: {
                        dismiss()
                    })
                    
                    Spacer()
                }
                .padding(.horizontal, 20)
                .padding(.top, 20)
                .padding(.bottom, 30)
                
                ScrollView(showsIndicators: false) {
                    VStack(spacing: 24) {
                        // Avatar con botón de cambiar
                        ZStack(alignment: .bottom) {
                            if let user = viewModel.user {
                                AvatarView(
                                    name: user.name,
                                    email: user.email,
                                    photoURL: user.photoURL,
                                    size: 140
                                )
                            }
                            
                            // Botón "change"
                            Button(action: {
                                // Acción para cambiar foto
                            }) {
                                Text("change")
                                    .font(.system(size: 14, weight: .semibold))
                                    .foregroundColor(.white)
                                    .padding(.horizontal, 20)
                                    .padding(.vertical, 6)
                                    .background(Color(hex: "#45197D"))
                                    .cornerRadius(12)
                            }
                            .offset(y: 10)
                        }
                        .padding(.top, 10)
                        
                        // Nombre con botón de editar
                        HStack(spacing: 8) {
                            if let user = viewModel.user {
                                Text(user.name ?? "DNX")
                                    .font(.system(size: 28, weight: .bold))
                                    .foregroundColor(.black)
                            }
                            
                            Button(action: {
                                // Acción para editar nombre
                            }) {
                                Image(systemName: "pencil")
                                    .font(.system(size: 18, weight: .semibold))
                                    .foregroundColor(Color(hex: "#45197D"))
                            }
                        }
                        
                        // Opciones sin iconos
                        VStack(spacing: 0) {
                            SimpleSettingsRow(
                                title: "Cuenta conectada",
                                destination: AnyView(Text("Cuenta conectada"))
                            )
                            
                            Divider()
                            
                            SimpleSettingsRow(
                                title: "Privacidad y seguridad",
                                destination: AnyView(Text("Privacidad"))
                            )
                            
                            Divider()
                            
                            SimpleSettingsRow(
                                title: "Configuración de sesión",
                                destination: AnyView(Text("Sesión"))
                            )
                            
                            Divider()
                            
                            SimpleSettingsRow(
                                title: "Centro de servicio",
                                destination: AnyView(Text("Servicio"))
                            )
                        }
                        .padding(.horizontal, 20)
                        .padding(.top, 20)
                        
                        // Botón de eliminar cuenta
                        Button(action: {
                            // Acción para eliminar cuenta
                        }) {
                            VStack(spacing: 12) {
                                ZStack {
                                    Circle()
                                        .fill(Color.white)
                                        .frame(width: 64, height: 64)
                                        .shadow(color: Color.black.opacity(0.1), radius: 10, x: 0, y: 4)
                                    
                                    Image(systemName: "trash")
                                        .font(.system(size: 24, weight: .semibold))
                                        .foregroundColor(Color(hex: "#45197D"))
                                }
                                
                                Text("Eliminar cuenta")
                                    .font(.system(size: 16, weight: .semibold))
                                    .foregroundColor(Color(hex: "#45197D"))
                            }
                            .padding(.top, 40)
                        }
                    }
                    .padding(.bottom, 40)
                }
            }
        }
        .navigationBarHidden(true)
    }
}

#Preview {
    NavigationStack {
        ProfileView(viewModel: ProfileViewModel.mock())
    }
}
