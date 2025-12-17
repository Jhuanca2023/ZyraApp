import SwiftUI

struct LoginView: View {
    @StateObject private var viewModel = LoginViewModel()
    @Binding var showSuccessModal: Bool
    let onNavigateToSignUp: () -> Void
    
    var body: some View {
        ZStack {
            Color.white
                .ignoresSafeArea()
            
            ScrollView {
                VStack(spacing: 0) {
                    VStack(spacing: 16) {
                        Text("Bienvenido de nuevo a la billetera de Zyra")
                            .font(.system(size: 24, weight: .bold))
                            .foregroundColor(AppColors.titlePurple)
                            .multilineTextAlignment(.center)
                            .padding(.horizontal, 24)
                            .padding(.top, 60)
                        
                        Text("Regístrate con")
                            .font(.system(size: 16, weight: .medium))
                            .foregroundColor(AppColors.textGray)
                            .padding(.top, 70)
                    }
                    .frame(maxWidth: .infinity)
                    
                    HStack(spacing: 16) {
                        SocialButton(provider: .google) {
                            Task {
                                await viewModel.signInWithGoogle()
                                if viewModel.loginSuccess {
                                    showSuccessModal = true
                                }
                            }
                        }
                        
                        SocialButton(provider: .facebook) {
                            // Acción Facebook
                        }
                    }
                    .padding(.horizontal, 24)
                    .padding(.top, 24)
                    
                    VStack(spacing: 16) {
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
                        .textContentType(.password)
                        
                        Button(action: {
                            Task {
                                if await viewModel.sendPasswordReset() {
                                    showAlert("Correo enviado", "Revisa tu bandeja de entrada para restablecer tu contraseña")
                                }
                            }
                        }) {
                            Text("¿Olvidaste tu contraseña?")
                                .font(.system(size: 14, weight: .medium))
                                .foregroundColor(AppColors.linkBlue)
                                .frame(maxWidth: .infinity, alignment: .trailing)
                        }
                    }
                    .padding(.horizontal, 24)
                    .padding(.top, 32)
                    
                    HStack(spacing: 12) {
                        Spacer()
                        PrimaryButton(
                            title: "Iniciar Sesión",
                            isEnabled: !viewModel.isLoading && !viewModel.email.isEmpty && !viewModel.password.isEmpty,
                            isLoading: viewModel.isLoading,
                            useGradient: true,
                            action: {
                                Task {
                                    await viewModel.login()
                                    if viewModel.loginSuccess {
                                        showSuccessModal = true
                                    }
                                }
                            }
                        )
                        
                        // Face ID si el usuario lo configuró
                        if viewModel.isFaceIDEnabled {
                            Button(action: {
                                Task {
                                    await viewModel.authenticateWithFaceID()
                                    if viewModel.loginSuccess {
                                        showSuccessModal = true
                                    }
                                }
                            }) {
                                ZStack {
                                    Circle()
                                        .fill(AppColors.purpleButton.opacity(0.15))
                                        .frame(width: 56, height: 56)
                                    
                                    Image(systemName: "faceid")
                                        .font(.system(size: 28))
                                        .foregroundColor(AppColors.purpleButton)
                                }
                                .cornerRadius(12)
                            }
                        }
                        
                        Spacer()
                    }
                    .padding(.horizontal, 40)
                    .padding(.top, 32)
                    
                    HStack(spacing: 4) {
                        Text("¿Aún no tienes una cuenta?")
                        .font(.system(size: 14))
                        .foregroundColor(.black)
                        
                        Button(action: onNavigateToSignUp) {
                            Text("Regístrate")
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
    
    private func showAlert(_ title: String, _ message: String) {
        viewModel.alertMessage = message
        viewModel.showAlert = true
    }
}

#Preview {
    LoginView(showSuccessModal: .constant(false), onNavigateToSignUp: {})
}
