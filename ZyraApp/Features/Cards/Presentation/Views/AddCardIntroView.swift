import SwiftUI

struct AddCardIntroView: View {
    @Environment(\.dismiss) var dismiss
    @EnvironmentObject var tabBarManager: TabBarManager
    @State private var navigateToForm = false
    
    var body: some View {
        VStack(spacing: 30) {
            HStack {
                BackButton(action: {
                    dismiss()
                })
                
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
        .toolbar(.hidden, for: .tabBar)
        .onAppear {
            tabBarManager.hide()
        }
    }
}

#Preview {
    AddCardIntroView()
}
