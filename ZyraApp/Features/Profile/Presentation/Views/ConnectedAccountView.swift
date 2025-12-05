import SwiftUI
import FirebaseAuth

struct ConnectedAccountView: View {
    @EnvironmentObject private var authCoordinator: AuthCoordinator
    @Environment(\.dismiss) private var dismiss
    @StateObject private var viewModel: ProfileViewModel
    
    init(viewModel: ProfileViewModel = ProfileViewModel()) {
        _viewModel = StateObject(wrappedValue: viewModel)
    }
    
    var body: some View {
        ZStack {
            Color(.systemGray6)
                .ignoresSafeArea()
            
            VStack(spacing: 0) {
                HStack {
                    BackButton(action: {
                        dismiss()
                    })
                    
                    Spacer()
                    
                    Text("Cuenta conectada")
                        .font(.system(size: 24, weight: .bold))
                        .foregroundColor(.black)
                    
                    Spacer()
                    
                    Color.clear.frame(width: 36, height: 36)
                }
                .padding(.horizontal, 20)
                .padding(.top, 20)
                .padding(.bottom, 30)
                
                ScrollView(showsIndicators: false) {
                    VStack(spacing: 24) {
                        if let user = viewModel.user {
                            AvatarView(
                                name: user.name,
                                email: user.email,
                                photoURL: user.photoURL,
                                size: 100
                            )
                            .padding(.top, 10)
                            
                            VStack(spacing: 16) {
                                InfoRow(title: "Nombre", value: user.name ?? "Sin nombre")
                                Divider()
                                InfoRow(title: "Email", value: user.email)
                            }
                            .padding()
                            .background(Color.white)
                            .cornerRadius(12)
                            .shadow(color: Color.black.opacity(0.05), radius: 10, x: 0, y: 4)
                            .padding(.horizontal, 20)
                            
                            VStack(alignment: .leading, spacing: 12) {
                                HStack {
                                    VStack(alignment: .leading, spacing: 4) {
                                        Text("Mantener sesión iniciada")
                                            .font(.system(size: 17, weight: .medium))
                                            .foregroundColor(.black)
                                        
                                        Text("No cerrar sesión al salir de la app")
                                            .font(.system(size: 14))
                                            .foregroundColor(.gray)
                                    }
                                    
                                    Spacer()
                                    
                                    Toggle("", isOn: Binding(
                                        get: { authCoordinator.isSessionPersistent },
                                        set: { authCoordinator.isSessionPersistent = $0 }
                                    ))
                                    .labelsHidden()
                                    .tint(Color(hex: "#45197D"))
                                }
                            }
                            .padding()
                            .background(Color.white)
                            .cornerRadius(12)
                            .shadow(color: Color.black.opacity(0.05), radius: 10, x: 0, y: 4)
                            .padding(.horizontal, 20)
                            .padding(.top, 10)
                        }
                    }
                    .padding(.bottom, 40)
                }
            }
        }
        .navigationBarHidden(true)
    }
}

struct InfoRow: View {
    let title: String
    let value: String
    
    var body: some View {
        HStack {
            Text(title)
                .font(.system(size: 15, weight: .medium))
                .foregroundColor(.gray)
            
            Spacer()
            
            Text(value)
                .font(.system(size: 16, weight: .regular))
                .foregroundColor(.black)
                .multilineTextAlignment(.trailing)
        }
    }
}

#Preview {
    NavigationStack {
        ConnectedAccountView(viewModel: ProfileViewModel.mock())
            .environmentObject(AuthCoordinator())
    }
}
