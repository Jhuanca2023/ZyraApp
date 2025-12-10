import SwiftUI

struct AddCardIntroView: View {
    @Environment(\.dismiss) var dismiss
    @EnvironmentObject var tabBarManager: TabBarManager
    @State private var isRotating = false
    @State private var showForm = false
    
    var body: some View {
        VStack {
           
            HStack {
                BackButton(action: {
                    dismiss()
                })
                Spacer()
                Text("Agregar tarjeta")
                    .font(.system(size: 20, weight: .bold))
                    .foregroundColor(Color(hex: "#1F1F39"))
                Spacer()
                Color.clear.frame(width: 40, height: 40)
            }
            .padding(.horizontal)
            .padding(.top, 10)
            
            Spacer()
            
            
            ZStack {
               
                RoundedRectangle(cornerRadius: 30)
                    .fill(
                        LinearGradient(
                            gradient: Gradient(colors: [Color(hex: "#5B259F"), Color(hex: "#431E75")]),
                            startPoint: .topLeading,
                            endPoint: .bottomTrailing
                        )
                    )
                    .frame(width: 280, height: 400)
                    .overlay(
                        VStack {
                            Spacer()
                            HStack {
                                Spacer()
                                Circle()
                                    .stroke(Color.white.opacity(0.2), lineWidth: 2)
                                    .frame(width: 100, height: 100)
                                    .offset(x: 30, y: 30)
                            }
                        }
                        .clipShape(RoundedRectangle(cornerRadius: 30))
                    )
                    .rotation3DEffect(
                        .degrees(isRotating ? 360 : 0),
                        axis: (x: 0, y: 1, z: 0)
                    )
                    .scaleEffect(0.9)
                    
                
                RoundedRectangle(cornerRadius: 5)
                    .fill(Color(hex: "#FFD700"))
                    .frame(width: 40, height: 30)
                    .overlay(
                        RoundedRectangle(cornerRadius: 2)
                            .stroke(Color.black.opacity(0.1), lineWidth: 1)
                    )
                    .offset(x: -80, y: -60)
                    .rotation3DEffect(
                        .degrees(isRotating ? 360 : 0),
                        axis: (x: 0, y: 1, z: 0)
                    )
                    
               
                Text("VISA")
                    .font(.system(size: 24, weight: .bold, design: .monospaced))
                    .foregroundColor(.white)
                    .offset(x: 80, y: 140)
                    .rotation3DEffect(
                        .degrees(isRotating ? 360 : 0),
                        axis: (x: 0, y: 1, z: 0)
                    )
            }
            .padding(.vertical, 40)
            
            Text("Añade una nueva tarjeta\na tu cartera para una vida más fácil.")
                .multilineTextAlignment(.center)
                .font(.system(size: 16))
                .foregroundColor(.gray)
                .padding(.top, 30)
            
            Spacer()
            
            Button(action: {
                showForm = true
            }) {
                Text("Agregar Tarjeta")
                    .font(.system(size: 16, weight: .bold))
                    .foregroundColor(.white)
                    .frame(maxWidth: .infinity)
                    .padding()
                    .background(Color(hex: "#5B259F"))
                    .cornerRadius(16)
            }
            .padding(.horizontal, 24)
            .padding(.bottom, 30)
        }
        .toolbar(.hidden, for: .navigationBar)
        .onAppear {
            tabBarManager.hide()
            withAnimation(.linear(duration: 8).repeatForever(autoreverses: false)) {
                isRotating = true
            }
        }
        .onDisappear {
            tabBarManager.show()
        }
        .navigationDestination(isPresented: $showForm) {
            AddCardFormView()
        }
    }
}

#Preview {
    AddCardIntroView()
        .environmentObject(TabBarManager())
}
