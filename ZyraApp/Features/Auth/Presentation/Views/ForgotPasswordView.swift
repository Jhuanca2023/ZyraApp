import SwiftUI

struct ForgotPasswordView: View {
    @StateObject private var viewModel = ForgotPasswordViewModel()
    let onBack: () -> Void
    
    var body: some View {
        ZStack {
            Color.white
                .ignoresSafeArea()
            
            VStack(spacing: 0) {
                // Header
                HStack {
                    Button(action: onBack) {
                        Image(systemName: "arrow.left")
                            .font(.system(size: 20, weight: .medium))
                            .foregroundColor(.black)
                            .frame(width: 44, height: 44)
                    }
                    Spacer()
                }
                .padding(.horizontal, 16)
                .padding(.top, 16)
                
                // Content
                ScrollView {
                    VStack(spacing: 24) {
                        VStack(spacing: 16) {
                            Text("Recuperar Contraseña")
                                .font(.system(size: 24, weight: .bold))
                                .foregroundColor(AppColors.titlePurple)
                                .frame(maxWidth: .infinity, alignment: .leading)
                            
                            Text("Ingresa tu correo electrónico y te enviaremos las instrucciones para restablecer tu contraseña.")
                                .font(.system(size: 16))
                                .foregroundColor(AppColors.textGray)
                                .frame(maxWidth: .infinity, alignment: .leading)
                                .fixedSize(horizontal: false, vertical: true)
                        }
                        
                        TextFieldView(
                            placeholder: "Correo electrónico",
                            icon: "envelope.fill",
                            text: $viewModel.email
                        )
                        .textInputAutocapitalization(.never)
                        .keyboardType(.emailAddress)
                        .textContentType(.emailAddress)
                        
                        PrimaryButton(
                            title: "Enviar Instrucciones",
                            isEnabled: !viewModel.isLoading && !viewModel.email.isEmpty,
                            isLoading: viewModel.isLoading,
                            useGradient: true,
                            action: {
                                Task {
                                    await viewModel.sendPasswordReset()
                                }
                            }
                        )
                        .padding(.top, 8)
                    }
                    .padding(.horizontal, 24)
                    .padding(.top, 32)
                }
            }
        }
        .navigationBarHidden(true)
        .alert("Información", isPresented: $viewModel.showAlert) {
            Button("OK", role: .cancel) {
                if viewModel.isSuccess {
                    onBack()
                }
            }
        } message: {
            Text(viewModel.alertMessage)
        }
    }
}

#Preview {
    ForgotPasswordView(onBack: {})
}
