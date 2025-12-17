import SwiftUI
import FirebaseAuth

struct SessionConfigView: View {
    @Environment(\.dismiss) private var dismiss
    
    
    @State private var userName: String = "Usuario"
    @State private var userEmail: String = ""
    @State private var memberSince: String = ""
    @State private var userPhotoURL: URL?
    
    
    @State private var isSessionPersistent: Bool = UserDefaults.standard.bool(forKey: "isSessionPersistent")
    
    
    @State private var isFaceIDEnabled: Bool = false
    @State private var showPasswordSheet: Bool = false
    @State private var passwordInput: String = ""
    @State private var isLoadingFaceID: Bool = false
    @State private var alertMessage: String?
    @State private var showAlert: Bool = false
    
    var body: some View {
        ZStack {
            Color(.systemGray6).ignoresSafeArea()
            
            VStack(spacing: 0) {
               
                HStack {
                    BackButton(action: {
                        dismiss()
                    })
                    
                    Spacer()
                    
                    Text("Configuración")
                        .font(.system(size: 20, weight: .bold))
                        .foregroundColor(.black)
                    
                    Spacer()
                    
                   
                    Color.clear.frame(width: 36, height: 36)
                }
                .padding(.horizontal, 20)
                .padding(.top, 20)
                .padding(.bottom, 10)
                
                List {
                    
                    Section {
                        HStack(spacing: 16) {
                           
                            if let url = userPhotoURL {
                                AsyncImage(url: url) { image in
                                    image.resizable().aspectRatio(contentMode: .fill)
                                } placeholder: {
                                    Image(systemName: "person.circle.fill")
                                        .resizable()
                                        .foregroundColor(.gray.opacity(0.3))
                                }
                                .frame(width: 60, height: 60)
                                .clipShape(Circle())
                            } else {
                                ZStack {
                                    Circle()
                                        .fill(AppColors.purpleButton.opacity(0.1))
                                        .frame(width: 60, height: 60)
                                    Text(String(userName.prefix(1)).uppercased())
                                        .font(.title2.bold())
                                        .foregroundColor(AppColors.purpleButton)
                                }
                            }
                            
                            VStack(alignment: .leading, spacing: 4) {
                                Text(userName)
                                    .font(.headline)
                                    .foregroundColor(.primary)
                                
                                Text(userEmail)
                                    .font(.subheadline)
                                    .foregroundColor(.gray)
                                
                                if !memberSince.isEmpty {
                                    Text("Miembro desde: \(memberSince)")
                                        .font(.caption)
                                        .foregroundColor(.gray.opacity(0.8))
                                        .padding(.top, 2)
                                }
                            }
                        }
                        .padding(.vertical, 8)
                    } header: {
                        Text("Cuenta Conectada")
                    }
                    
                    
                    Section {
                        Toggle(isOn: $isSessionPersistent) {
                            VStack(alignment: .leading) {
                                Text("Mantener sesión iniciada")
                                    .font(.body)
                                Text("Si desactivas esto, tendrás que ingresar tus credenciales cada vez que abras la app.")
                                    .font(.caption)
                                    .foregroundColor(.gray)
                            }
                        }
                        .tint(AppColors.purpleButton)
                        .onChange(of: isSessionPersistent) { _, newValue in
                            UserDefaults.standard.set(newValue, forKey: "isSessionPersistent")
                        }
                    } header: {
                        Text("Preferencias de Inicio")
                    }
                    
                    
                    Section {
                        Toggle(isOn: Binding(
                            get: { isFaceIDEnabled },
                            set: { newValue in handleFaceIDToggle(newValue) }
                        )) {
                            HStack {
                                Image(systemName: "faceid")
                                    .foregroundColor(AppColors.purpleButton)
                                Text("Usar Face ID")
                            }
                        }
                        .tint(AppColors.purpleButton)
                        
                        if isLoadingFaceID {
                            HStack {
                                Spacer()
                                ProgressView()
                                Spacer()
                            }
                        }
                    } header: {
                        Text("Seguridad Biométrica")
                    } footer: {
                        Text("Si activas Face ID, podrás iniciar sesión con tu rostro incluso si la sesión no es persistente.")
                    }
                }
                .scrollContentBackground(.hidden)
            }
        }
        .navigationBarHidden(true)
        .onAppear(perform: loadData)
        .sheet(isPresented: $showPasswordSheet) {
            VerifyPasswordSheet(
                isPresented: $showPasswordSheet,
                onVerify: { password in
                    self.passwordInput = password
                    enableFaceID()
                },
                onCancel: {
                    isFaceIDEnabled = false
                    passwordInput = ""
                }
            )
            .presentationDetents([.medium, .large])
            .presentationDragIndicator(.visible)
        }
        .alert("Aviso", isPresented: $showAlert) {
            Button("OK", role: .cancel) {
                
                if isFaceIDEnabled && alertMessage?.contains("Error") == true {
                    isFaceIDEnabled = false
                }
            }
        } message: {
            Text(alertMessage ?? "")
        }
    }
    
    private func loadData() {
        
        if let user = Auth.auth().currentUser {
            self.userName = user.displayName ?? "Usuario"
            self.userEmail = user.email ?? "Sin correo"
            self.userPhotoURL = user.photoURL
            
            if let creationDate = user.metadata.creationDate {
                let formatter = DateFormatter()
                formatter.dateStyle = .medium
                formatter.locale = Locale(identifier: "es_ES")
                self.memberSince = formatter.string(from: creationDate)
            }
        }
        
        
        self.isFaceIDEnabled = FaceIDManager.shared.isFaceIDEnabled
    }
    
    private func handleFaceIDToggle(_ newValue: Bool) {
        if newValue {
            
            guard let _ = Auth.auth().currentUser?.email else {
                alertMessage = "Error obteniendo datos del usuario."
                showAlert = true
                return
            }
            passwordInput = ""
            showPasswordSheet = true
            isFaceIDEnabled = true
        } else {
            
            FaceIDManager.shared.disableFaceID()
            isFaceIDEnabled = false
        }
    }
    
    private func enableFaceID() {
        guard let email = Auth.auth().currentUser?.email else { return }
        
        isLoadingFaceID = true
        
        Task {
            do {
                try await FaceIDManager.shared.enableFaceID(email: email, pword: passwordInput)
                await MainActor.run {
                    isLoadingFaceID = false
                    isFaceIDEnabled = true
                    passwordInput = ""
                }
            } catch {
                await MainActor.run {
                    isLoadingFaceID = false
                    isFaceIDEnabled = false
                    alertMessage = "Error activando Face ID: \(error.localizedDescription)"
                    showAlert = true
                }
            }
        }
    }
}


struct VerifyPasswordSheet: View {
    @Binding var isPresented: Bool
    let onVerify: (String) -> Void
    let onCancel: () -> Void
    
    @State private var password = ""
    @FocusState private var isFocused: Bool
    
    var body: some View {
        VStack(spacing: 24) {
            Text("Confirmar contraseña")
                .font(.system(size: 20, weight: .bold))
                .foregroundColor(.black)
                .padding(.top, 20)
            
            Text("Para activar Face ID necesitamos verificar que eres tú. Ingresa tu contraseña actual.")
                .font(.system(size: 14))
                .foregroundColor(.gray)
                .multilineTextAlignment(.center)
                .padding(.horizontal)
            
            SecureField("Contraseña", text: $password)
                .padding()
                .background(Color(.systemGray6))
                .cornerRadius(12)
                .padding(.horizontal)
                .focused($isFocused)
                .submitLabel(.done)
            
            HStack(spacing: 16) {
                Button(action: {
                    onCancel()
                    isPresented = false
                }) {
                    Text("Cancelar")
                        .font(.system(size: 16, weight: .medium))
                        .foregroundColor(.gray)
                        .frame(maxWidth: .infinity)
                        .padding()
                        .background(Color(.systemGray6))
                        .cornerRadius(12)
                }
                
                Button(action: {
                    if !password.isEmpty {
                        onVerify(password)
                        isPresented = false
                    }
                }) {
                    Text("Confirmar")
                        .font(.system(size: 16, weight: .bold))
                        .foregroundColor(.white)
                        .frame(maxWidth: .infinity)
                        .padding()
                        .background(AppColors.purpleButton)
                        .cornerRadius(12)
                }
                .disabled(password.isEmpty)
                .opacity(password.isEmpty ? 0.6 : 1)
            }
            .padding(.horizontal)
            .padding(.bottom, 20)
        }
        .onAppear {
            isFocused = true
        }
    }
}
