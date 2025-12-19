import SwiftUI

struct CreditCardView: View {
    var cardNumber: String = ""
    var cardHolderName: String = ""
    var expiryDate: String = ""
    var cvv: String = ""
    var showDetails: Bool = true
    var showBack: Bool = false
    
    var body: some View {
        ZStack {
            if showBack {
                cardBackView
                    .rotation3DEffect(.degrees(180), axis: (x: 0, y: 1, z: 0))
            } else {
                cardFrontView
            }
        }
        .rotation3DEffect(
            .degrees(showBack ? 180 : 0),
            axis: (x: 0, y: 1, z: 0)
        )
        .animation(.spring(response: 0.6, dampingFraction: 0.8), value: showBack)
    }
    
    private var cardFrontView: some View {
        ZStack {
            RoundedRectangle(cornerRadius: 20)
                .fill(
                    LinearGradient(
                        colors: [
                            Color(hex: "#45197D"),
                            Color(hex: "#5B259F"),
                            Color(hex: "#6B2FB0")
                        ],
                        startPoint: .topLeading,
                        endPoint: .bottomTrailing
                    )
                )
                .frame(height: 200)
            
            Circle()
                .fill(Color.white.opacity(0.1))
                .frame(width: 150, height: 150)
                .offset(x: -80, y: -60)
            
            Circle()
                .fill(Color(hex: "#8B4FD9").opacity(0.3))
                .frame(width: 120, height: 120)
                .offset(x: 100, y: 70)
            
            Circle()
                .stroke(Color(hex: "#FF4D9E"), lineWidth: 3)
                .frame(width: 60, height: 100)
                .offset(x: -130, y: 70)
            
            Circle()
                .stroke(Color(hex: "#8B4FD9"), lineWidth: 3)
                .frame(width: 100, height: 100)
                .offset(x: 110, y: -50)
            
            if showDetails {
                VStack(alignment: .leading, spacing: 20) {
                    HStack {
                        Image(systemName: "checkmark.circle.fill")
                            .font(.system(size: 30))
                            .foregroundColor(Color(hex: "#FFB84D"))
                        
                        Spacer()
                    }
                    
                    Spacer()
                    
                    Text(cardNumber.isEmpty ? "•••• •••• •••• ••••" : formatCardNumber(cardNumber))
                        .font(.system(size: 20, weight: .semibold))
                        .foregroundColor(.white)
                        .tracking(2)
                    
                    HStack {
                        VStack(alignment: .leading, spacing: 4) {
                            Text("Titular")
                                .font(.system(size: 10))
                                .foregroundColor(.white.opacity(0.7))
                            
                            Text(cardHolderName.isEmpty ? "Nombre Apellido" : cardHolderName)
                                .font(.system(size: 14, weight: .medium))
                                .foregroundColor(.white)
                        }
                        
                        Spacer()
                        
                        VStack(alignment: .trailing, spacing: 4) {
                            HStack(spacing: 20) {
                                VStack(alignment: .leading, spacing: 4) {
                                    Text("Válido hasta")
                                        .font(.system(size: 10))
                                        .foregroundColor(.white.opacity(0.7))
                                    
                                    Text(expiryDate.isEmpty ? "MM/YY" : expiryDate)
                                        .font(.system(size: 14, weight: .medium))
                                        .foregroundColor(.white)
                                }
                                
                                Text("VISA")
                                    .font(.system(size: 24, weight: .bold))
                                    .italic()
                                    .foregroundColor(.white)
                            }
                        }
                    }
                }
                .padding(24)
            } else {
                 
                 VStack {
                     Spacer()
                     HStack {
                         Text("VISA")
                             .font(.system(size: 40, weight: .bold))
                             .italic()
                             .foregroundColor(.white)
                             .padding(.leading, 30)
                         Spacer()
                     }
                     .padding(.bottom, 30)
                 }
            }
        }
        .frame(height: 200)
    }
    
    private var cardBackView: some View {
        ZStack {
            RoundedRectangle(cornerRadius: 20)
                .fill(
                    LinearGradient(
                        colors: [
                            Color(hex: "#6B2FB0"),
                            Color(hex: "#5B259F"),
                            Color(hex: "#45197D")
                        ],
                        startPoint: .topLeading,
                        endPoint: .bottomTrailing
                    )
                )
                .frame(height: 200)
            
            VStack(spacing: 0) {
                Rectangle()
                    .fill(Color.black)
                    .frame(height: 40)
                    .padding(.top, 20)
                
                Spacer()
                
                HStack {
                    Spacer()
                    
                    VStack(alignment: .trailing, spacing: 4) {
                        Rectangle()
                            .fill(Color.white)
                            .frame(width: 120, height: 35)
                            .overlay(
                                Text(cvv.isEmpty ? "•••" : cvv)
                                    .font(.system(size: 16, weight: .semibold))
                                    .foregroundColor(.black)
                            )
                        
                        Text("CVV")
                            .font(.system(size: 10))
                            .foregroundColor(.white.opacity(0.7))
                    }
                    .padding(.trailing, 24)
                }
                
                Spacer()
                
                Text("VISA")
                    .font(.system(size: 20, weight: .bold))
                    .italic()
                    .foregroundColor(.white)
                    .frame(maxWidth: .infinity, alignment: .trailing)
                    .padding(.trailing, 24)
                    .padding(.bottom, 20)
            }
        }
        .frame(height: 200)
    }
    
    private func formatCardNumber(_ number: String) -> String {
        let cleaned = number.replacingOccurrences(of: " ", with: "")
        var formatted = ""
        for (index, character) in cleaned.enumerated() {
            if index > 0 && index % 4 == 0 {
                formatted += " "
            }
            formatted.append(character)
        }
        return formatted
    }
}

#Preview {
    VStack(spacing: 30) {
        CreditCardView(
            cardNumber: "4208123456780210",
            cardHolderName: "Juan Pérez",
            expiryDate: "08/30",
            cvv: "123",
            showBack: false
        )
        
        CreditCardView(
            cardNumber: "4208123456780210",
            cardHolderName: "Juan Pérez",
            expiryDate: "08/30",
            cvv: "123",
            showBack: true
        )
    }
    .padding()
}
