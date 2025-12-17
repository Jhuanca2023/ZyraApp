import SwiftUI

struct SuccessModal: View {
    @Binding var isPresented: Bool
    let title: String
    let message: String
    let onContinue: () -> Void
    
    var body: some View {
        ZStack {
            Color.black.opacity(0.5)
                .ignoresSafeArea()
                .onTapGesture {
                    isPresented = false
                    onContinue()
                }
            
            ZStack {
                RoundedRectangle(cornerRadius: 32, style: .continuous)
                    .fill(Color.black)
                    .shadow(radius: 24)
                
                ZStack {
                    Circle()
                        .fill(Color.white.opacity(0.9))
                        .frame(width: 10, height: 10)
                        .offset(x: -110, y: -70)
                    
                    Circle()
                        .fill(Color.white.opacity(0.9))
                        .frame(width: 8, height: 8)
                        .offset(x: 90, y: -60)
                    
                    Circle()
                        .fill(AppColors.purpleButton.opacity(0.9))
                        .frame(width: 12, height: 12)
                        .offset(x: 120, y: -20)
                    
                    Circle()
                        .fill(Color.white.opacity(0.9))
                        .frame(width: 6, height: 6)
                        .offset(x: -80, y: 20)
                    
                    Circle()
                        .fill(Color.white.opacity(0.9))
                        .frame(width: 6, height: 6)
                        .offset(x: 70, y: 40)
                    
                    Circle()
                        .fill(Color.white.opacity(0.9))
                        .frame(width: 7, height: 7)
                        .offset(x: -90, y: -40)
                    
                    Circle()
                        .fill(Color.white.opacity(0.9))
                        .frame(width: 8, height: 8)
                        .offset(x: 100, y: 50)
                }
                
                VStack(spacing: 24) {
                    ZStack {
                        Circle()
                            .fill(AppColors.purpleButton)
                            .frame(width: 110, height: 110)
                        
                        Image(systemName: "checkmark")
                            .font(.system(size: 40, weight: .bold))
                            .foregroundColor(.white)
                    }
                    
                    VStack(spacing: 8) {
                        Text(title)
                            .font(.title2)
                            .fontWeight(.bold)
                            .multilineTextAlignment(.center)
                            .foregroundColor(.white)
                        
                        Text(message)
                            .font(.body)
                            .multilineTextAlignment(.center)
                            .foregroundColor(.white.opacity(0.9))
                            .padding(.horizontal)
                    }
                    
                    Button(action: {
                        isPresented = false
                        onContinue()
                    }) {
                        Text("Continuar")
                            .font(.headline)
                            .foregroundColor(.white)
                            .frame(maxWidth: .infinity)
                            .padding()
                            .background(AppColors.purpleButton)
                            .cornerRadius(16)
                    }
                    .padding(.top, 8)
                }
                .padding(.vertical, 32)
                .padding(.horizontal, 24)
            }
            .frame(width: 327, height: 364)
        }
        .transition(.opacity)
    }
}

struct SuccessModal_Previews: PreviewProvider {
    static var previews: some View {
        SuccessModal(
            isPresented: .constant(true),
            title: "¡Éxito!",
            message: "Tu operación se ha completado correctamente.",
            onContinue: {}
        )
    }
}
