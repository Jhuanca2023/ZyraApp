import SwiftUI
import PhotosUI

struct ProfileView: View {
    @StateObject private var viewModel: ProfileViewModel
    @Environment(\.dismiss) private var dismiss
    @EnvironmentObject private var authCoordinator: AuthCoordinator
    @State private var showDeleteAlert = false
    @State private var isDeleting = false
    // @State private var selectedImage: PhotosPickerItem?  //
    
    init(viewModel: ProfileViewModel = ProfileViewModel()) {
        _viewModel = StateObject(wrappedValue: viewModel)
    }
    
    var body: some View {
        NavigationStack {
            ZStack {
                Color(.systemGray6)
                    .ignoresSafeArea()
                
                VStack(spacing: 0) {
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
                            ZStack(alignment: .bottom) {
                                if let user = viewModel.user {
                                    AvatarView(
                                        name: user.name,
                                        email: user.email,
                                        photoURL: user.photoURL,
                                        size: 140
                                    )
                                }
                                
                                Button(action: {
                               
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
                            
                            HStack(spacing: 8) {
                                if let user = viewModel.user {
                                    Text(user.name ?? "Usuario")
                                        .font(.system(size: 28, weight: .bold))
                                        .foregroundColor(.black)
                                }
                                
                                Button(action: {
                                    
                                }) {
                                    Image(systemName: "pencil")
                                        .font(.system(size: 18, weight: .semibold))
                                        .foregroundColor(Color(hex: "#45197D"))
                                }
                            }
                            
                            VStack(spacing: 0) {
                                SimpleSettingsRow(
                                    title: "Cuenta conectada",
                                    destination: AnyView(
                                        ConnectedAccountView(viewModel: viewModel)
                                            .environmentObject(authCoordinator)
                                    )
                                )
                                
                                Divider()
                                
                                
                                // Wallet feature deleted
                                /*
                                SimpleSettingsRow(
                                    title: "Tu Cartera",
                                    destination: AnyView(WalletView())
                                )
                                */
                                
                                Divider()
                                
                                SimpleSettingsRow(
                                title: "Privacidad y seguridad",
                                destination: AnyView(PrivacySecurityView())
                            )
                            
                            Divider()
                            
                            SimpleSettingsRow(
                                title: "Configuración de sesión",
                                destination: AnyView(SessionConfigView())
                            )
                            
                            Divider()
                            
                            SimpleSettingsRow(
                                title: "Centro de servicio",
                                destination: AnyView(ServiceCenterView())
                            )
                            }
                            .padding(.horizontal, 20)
                            .padding(.top, 20)
                            
                            Button(action: {
                                showDeleteAlert = true
                            }) {
                                VStack(spacing: 12) {
                                    ZStack {
                                        Circle()
                                            .fill(Color.white)
                                            .frame(width: 64, height: 64)
                                            .shadow(color: Color.black.opacity(0.1), radius: 10, x: 0, y: 4)
                                        
                                        if isDeleting {
                                            ProgressView()
                                                .tint(Color(hex: "#45197D"))
                                        } else {
                                            Image(systemName: "trash")
                                                .font(.system(size: 24, weight: .semibold))
                                                .foregroundColor(Color(hex: "#45197D"))
                                        }
                                    }
                                    
                                    Text("Eliminar cuenta")
                                        .font(.system(size: 16, weight: .semibold))
                                        .foregroundColor(Color(hex: "#45197D"))
                                }
                                .padding(.top, 40)
                            }
                            .disabled(isDeleting)
                        }
                        .padding(.bottom, 40)
                    }
                }
            }
            .navigationBarHidden(true)
            .alert("¿Eliminar cuenta?", isPresented: $showDeleteAlert) {
                Button("Cancelar", role: .cancel) { }
                Button("Eliminar", role: .destructive) {
                    Task {
                        isDeleting = true
                        do {
                            try await authCoordinator.deleteAccount()
                        } catch {
                            print("Error al eliminar cuenta: \(error.localizedDescription)")
                        }
                        isDeleting = false
                    }
                }
            } message: {
                Text("Esta acción no se puede deshacer. Se eliminarán todos tus datos de forma permanente.")
            }
            /*
            // imagen storage
            .onChange(of: selectedImage) { newValue in
                Task {
                    if let newValue = newValue,
                       let data = try? await newValue.loadTransferable(type: Data.self),
                       let uiImage = UIImage(data: data) {
                        await viewModel.updateProfileImage(uiImage)
                    }
                    selectedImage = nil
                }
            }
            */
        }
    }
}

#Preview {
    NavigationStack {
        ProfileView(viewModel: ProfileViewModel.mock())
            .environmentObject(AuthCoordinator())
    }
}
