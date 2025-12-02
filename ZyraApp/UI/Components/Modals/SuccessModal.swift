import SwiftUI

struct SuccessModal: View {
    @Binding var isPresented: Bool
    let title: String
    let message: String
    let onContinue: () -> Void
    
    var body: some View {
        ZStack {
            Color.black.opacity(0.5)
                .edgesIgnoringSafeArea(.all)
                .onTapGesture {
                    isPresented = false
                    onContinue()
                }
            
            VStack(spacing: 20) {
                Image(systemName: "checkmark.circle.fill")
                    .font(.system(size: 60))
                    .foregroundColor(.green)
                
                Text(title)
                    .font(.title2)
                    .fontWeight(.bold)
                    .multilineTextAlignment(.center)
                
                Text(message)
                    .multilineTextAlignment(.center)
                    .padding(.horizontal)
                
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
                        .cornerRadius(10)
                }
                .padding(.top)
            }
            .padding()
            .background(Color.white)
            .cornerRadius(20)
            .shadow(radius: 20)
            .padding(40)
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
