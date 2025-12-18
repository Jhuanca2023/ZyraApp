import SwiftUI
import PhotosUI

struct ProfileView: View {
    @StateObject private var viewModel: ProfileViewModel
    @Environment(\.dismiss) private var dismiss
    @EnvironmentObject private var authCoordinator: AuthCoordinator
    @EnvironmentObject private var themeManager: ThemeManager
    @State private var showDeleteAlert = false
    @State private var isDeleting = false
    
    init(viewModel: ProfileViewModel = ProfileViewModel()) {
        _viewModel = StateObject(wrappedValue: viewModel)
    }
    
    var body: some View {
        NavigationStack {
            ZStack {
                Color(.systemGray6)
                    .ignoresSafeArea()
                
                VStack(spacing: 0) {
                    // Header
                    HStack {
                        BackButton(action: {
                            dismiss()
                        })
                        Spacer()
                        Text("Perfil")
                            .font(.headline)
                            .foregroundColor(.black)
                        Spacer()
                        // Placeholder for balance
                         Image(systemName: "arrow.left")
                            .font(.system(size: 20, weight: .semibold))
                            .foregroundColor(.clear)
                    }
                    .padding(.horizontal, 20)
                    .padding(.top, 20)
                    .padding(.bottom, 30)
                    
                    ScrollView(showsIndicators: false) {
                        VStack(spacing: 24) {
                            // User Info (Read Only)
                            VStack(spacing: 16) {
                                if let user = viewModel.user {
                                    AvatarView(
                                        name: user.name,
                                        email: user.email,
                                        photoURL: user.photoURL,
                                        size: 100
                                    )
                                    
                                    VStack(spacing: 4) {
                                        Text(user.name ?? "Usuario")
                                            .font(.system(size: 22, weight: .bold))
                                            .foregroundColor(.black)
                                        
                                        Text(user.email)
                                            .font(.system(size: 14))
                                            .foregroundColor(.gray)
                                    }
                                }
                            }
                            .padding(.top, 10)
                            
                            // Settings List
                            VStack(spacing: 0) {
                                // Theme Toggle
                                Toggle(isOn: $themeManager.isDarkMode) {
                                    HStack(spacing: 12) {
                                        Image(systemName: "moon.fill")
                                            .font(.system(size: 18))
                                            .foregroundColor(Color(hex: "#45197D"))
                                            .frame(width: 24)
                                        Text("Modo Oscuro")
                                            .font(.system(size: 16))
                                            .foregroundColor(.black)
                                    }
                                }
                                .padding()
                                .background(Color.white)
                                
                                Divider()
                                    .padding(.leading, 56)
                                
                                // Connected Banks
                                NavigationLink(destination: ConnectedAccountView(viewModel: viewModel)) {
                                    HStack(spacing: 12) {
                                        Image(systemName: "building.columns.fill")
                                            .font(.system(size: 18))
                                            .foregroundColor(Color(hex: "#45197D"))
                                            .frame(width: 24)
                                        Text("Ver bancos conectados")
                                            .font(.system(size: 16))
                                            .foregroundColor(.black)
                                        Spacer()
                                        Image(systemName: "chevron.right")
                                            .font(.system(size: 14, weight: .semibold))
                                            .foregroundColor(.gray.opacity(0.5))
                                    }
                                    .padding()
                                    .background(Color.white)
                                }
                                
                                Divider()
                                    .padding(.leading, 56)
                                
                                // Notifications
                                NavigationLink(destination: NotificationSettingsView()) {
                                    HStack(spacing: 12) {
                                        Image(systemName: "bell.fill")
                                            .font(.system(size: 18))
                                            .foregroundColor(Color(hex: "#45197D"))
                                            .frame(width: 24)
                                        Text("Configurar notificaciones")
                                            .font(.system(size: 16))
                                            .foregroundColor(.black)
                                        Spacer()
                                        Image(systemName: "chevron.right")
                                            .font(.system(size: 14, weight: .semibold))
                                            .foregroundColor(.gray.opacity(0.5))
                                    }
                                    .padding()
                                    .background(Color.white)
                                }
                            }
                            .cornerRadius(12)
                            .padding(.horizontal, 20)
                            
                            // Delete Account Section
                            Button(action: {
                                showDeleteAlert = true
                            }) {
                                HStack(spacing: 12) {
                                    ZStack {
                                        if isDeleting {
                                            ProgressView()
                                                .tint(.red)
                                        } else {
                                            Image(systemName: "trash.fill")
                                                .font(.system(size: 18))
                                                .foregroundColor(.red)
                                        }
                                    }
                                    .frame(width: 24)
                                    
                                    Text("Eliminar cuenta")
                                        .font(.system(size: 16, weight: .medium))
                                        .foregroundColor(.red)
                                    
                                    Spacer()
                                }
                                .padding()
                                .background(Color.white)
                                .cornerRadius(12)
                            }
                            .disabled(isDeleting)
                            .padding(.horizontal, 20)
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
        }
    }
}

#Preview {
    NavigationStack {
        ProfileView(viewModel: ProfileViewModel.mock())
            .environmentObject(AuthCoordinator())
            .environmentObject(ThemeManager())
    }
}
