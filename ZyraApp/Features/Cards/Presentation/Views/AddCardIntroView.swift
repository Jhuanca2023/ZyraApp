import SwiftUI

struct AddCardIntroView: View {
    @Environment(\.dismiss) var dismiss
    @State private var navigateToForm = false
    
    var body: some View {
        NavigationStack {
            VStack(spacing: 30) {
                HStack {
                    Button(action: {
                        dismiss()
                    }) {
                        Image(systemName: "chevron.left")
                            .font(.system(size: 20, weight: .semibold))
                            .foregroundColor(Color(hex: "#5B259F"))
                            .frame(width: 40, height: 40)
                            .background(Color.white)
                            .clipShape(Circle())
                            .shadow(color: Color.black.opacity(0.1), radius: 8, x: 0, y: 2)
                    }
                    
                    Spacer()
                }
                .padding(.horizontal)
                .padding(.top, 10)
                
                Spacer()
                
                Text("Agregar tarjeta")
                    .font(.system(size: 32, weight: .bold))
                    .foregroundColor(.black)
                    .padding(.top, 20)
                
                CreditCardView()
                    .padding(.horizontal, 40)
                    .padding(.vertical, 30)
                
                Text("Añade una nueva tarjeta\na tu cartera para una vida más fácil.")
                    .font(.system(size: 16))
                    .foregroundColor(.gray)
                    .multilineTextAlignment(.center)
                    .padding(.horizontal, 40)
                
                Spacer()
                
                NavigationLink(destination: AddCardFormView()) {
                    Text("Continuar")
                        .font(.system(size: 18, weight: .semibold))
                        .foregroundColor(.white)
                        .frame(maxWidth: .infinity)
                        .frame(height: 56)
                        .background(
                            LinearGradient(
                                colors: [
                                    Color(hex: "#5B259F"),
                                    Color(hex: "#7B3FBF")
                                ],
                                startPoint: .leading,
                                endPoint: .trailing
                            )
                        )
                        .cornerRadius(28)
                }
                .padding(.horizontal, 40)
                .padding(.bottom, 40)
            }
            .background(Color(.systemGray6))
            .navigationBarHidden(true)
        }
    }
}

#Preview {
    AddCardIntroView()
}
