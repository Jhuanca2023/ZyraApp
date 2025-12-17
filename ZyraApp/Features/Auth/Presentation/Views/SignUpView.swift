import SwiftUI

struct SignUpView: View {
    @StateObject private var viewModel = SignUpViewModel()
    @Binding var showSuccessModal: Bool
    let onNavigateToLogin: () -> Void
    
    var body: some View {
        ZStack {
            Color.white
                .ignoresSafeArea()
            
            ScrollView {
                    VStack(spacing: 0) {
                        VStack(spacing: 16) {
                            Text("Empieza a gestionar tu dinero con facilidad desde el primer registro.")
                                .font(.system(size: 24, weight: .bold))
                                .foregroundColor(AppColors.titlePurple)
                                .multilineTextAlignment(.center)
                                .padding(.horizontal, 24)
                                .padding(.top, 60)
                            
                            Text("Regístrate con")
                                .font(.system(size: 16, weight: .medium))
                                .foregroundColor(AppColors.textGray)
                                .padding(.top, 16)
                        }
                        .frame(maxWidth: .infinity)
                        
                        HStack(spacing: 16) {
                            SocialButton(provider: .google) {
                                // Google sign in action
                            }
                            
                            SocialButton(provider: .facebook) {
                                // Facebook sign in action
                            }
                        }
                        .padding(.horizontal, 24)
                        .padding(.top, 24)
                        
                        VStack(spacing: 16) {
                            TextFieldView(
                                placeholder: "Nombre de usuario",
                                icon: "person.fill",
                                text: $viewModel.username
                            )
                            .textInputAutocapitalization(.words)
                            .textContentType(.username)
                            
                            TextFieldView(
                                placeholder: "Correo electrónico",
                                icon: "envelope.fill",
                                text: $viewModel.email
                            )
                            .textInputAutocapitalization(.never)
                            .keyboardType(.emailAddress)
                            .textContentType(.emailAddress)
                            
                            TextFieldView(
                                placeholder: "Contraseña",
                                icon: "lock.fill",
                                text: $viewModel.password,
                                isSecure: true
                            )
                            .textContentType(.newPassword)
                        }
                        .padding(.horizontal, 24)
                        .padding(.top, 32)
                        
                        PrimaryButton(
                            title: "Registrarse",
                            isEnabled: !viewModel.isLoading && 
                                     !viewModel.username.isEmpty && 
                                     !viewModel.email.isEmpty && 
                                     !viewModel.password.isEmpty,
                            isLoading: viewModel.isLoading,
                            useGradient: true,
                            action: {
                                Task {
                                    await viewModel.signUp()
                                    if viewModel.signUpSuccess {
                                        showSuccessModal = true
                                    }
                                }
                            }
                        )
                        .padding(.horizontal, 24)
                        .padding(.top, 32)
                        
                        HStack(spacing: 4) {
                            Text("¿Ya tienes una cuenta?")
                                .font(.system(size: 14))
                                .foregroundColor(.black)
                            
                            Button(action: onNavigateToLogin) {
                                Text("Inicia sesión")
                                    .font(.system(size: 14, weight: .medium))
                                    .foregroundColor(AppColors.linkBlue)
                            }
                        }
                        .padding(.top, 24)
                        .padding(.bottom, 40)
                    }
                }
            }
            .alert("Error", isPresented: $viewModel.showAlert) {
                Button("OK", role: .cancel) {}
            } message: {
                Text(viewModel.alertMessage)
            }
        }
    }

#Preview {
    SignUpView(showSuccessModal: .constant(false), onNavigateToLogin: {})
}
