import SwiftUI

struct WalletView: View {
    @Environment(\.dismiss) private var dismiss
    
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
                    
                    Text("Tu cartera")
                        .font(.system(size: 24, weight: .bold))
                        .foregroundColor(.black)
                    
                    Spacer()
                    
                    Color.clear.frame(width: 36, height: 36)
                }
                .padding(.horizontal, 20)
                .padding(.top, 20)
                .padding(.bottom, 30)
                
                ScrollView {
                    VStack(spacing: 20) {
                        Text("Información de tu cartera")
                            .font(.system(size: 16))
                            .foregroundColor(.gray)
                        
                        
                        VStack(spacing: 16) {
                            HStack {
                                Image(systemName: "creditcard.fill")
                                    .font(.system(size: 24))
                                    .foregroundColor(.blue)
                                
                                Text("Información de cartera próximamente")
                                    .font(.system(size: 16))
                                
                                Spacer()
                            }
                            .padding()
                            .background(Color.white)
                            .cornerRadius(12)
                            .shadow(radius: 5)
                        }
                        .padding(.horizontal)
                        
                        Spacer()
                    }
                }
            }
        }
        .navigationBarHidden(true)
    }
}

#Preview {
    NavigationStack {
        WalletView()
    }
}
