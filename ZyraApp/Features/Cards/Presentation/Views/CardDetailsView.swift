import SwiftUI

struct CardDetailsView: View {
    @Environment(\.dismiss) private var dismiss
    let card: Card
    
    var body: some View {
        ZStack {
            Color(.systemGray6).ignoresSafeArea()
            
            VStack(spacing: 0) {
                
                HStack {
                    BackButton(action: {
                        dismiss()
                    })
                    
                    Spacer()
                }
                .padding(.horizontal, 20)
                .padding(.top, 20)
                
                
                Text("Detalle de tarjeta")
                    .font(.system(size: 28, weight: .bold))
                    .foregroundColor(.black)
                    .padding(.top, 20)
                
                
                ZStack {
                    RoundedRectangle(cornerRadius: 25)
                        .fill(
                            LinearGradient(
                                colors: [
                                    Color(hex: "#45197D"),
                                    Color(hex: "#5B259F")
                                ],
                                startPoint: .topLeading,
                                endPoint: .bottomTrailing
                            )
                        )
                        .frame(height: 200)
                    
                    
                    GeometryReader { geometry in
                       
                        Circle()
                            .stroke(Color.pink.opacity(0.5), lineWidth: 3)
                            .frame(width: 120, height: 50)
                            .offset(x: -30, y: geometry.size.height - 60)
                        
                        
                        Circle()
                            .fill(Color.purple.opacity(0.3))
                            .frame(width: 100, height: 50)
                            .offset(x: geometry.size.width - 90, y: -01)
                        
                        
                        ZStack {
                            Circle()
                                .fill(Color.purple.opacity(0.4))
                                .frame(width: 60, height: 60)
                            
                            Image(systemName: "creditcard.fill")
                                .font(.system(size: 24))
                                .foregroundColor(Color.orange.opacity(0.8))
                        }
                        .offset(x: geometry.size.width - 80, y: geometry.size.height / 2 - 10)
                        
                                                Circle()
                            .stroke(Color.purple.opacity(0.5), lineWidth: 3)
                            .frame(width: 80, height: 50)
                            .offset(x: geometry.size.width - 80, y: geometry.size.height - 46)
                    }
                    
                  
                    VStack {
                        Spacer()
                        HStack {
                            Text(card.type)
                                .font(.system(size: 32, weight: .bold))
                                .foregroundColor(.white)
                                .italic()
                                .padding(.leading, 30)
                                .padding(.bottom, 30)
                            
                            Spacer()
                        }
                    }
                }
                .frame(height: 200)
                .padding(.horizontal, 40)
                .padding(.top, 40)
                
                
                VStack(spacing: 20) {
                    CardInfoRow(label: "Name", value: card.name)
                    CardInfoRow(label: "Bank", value: card.bank)
                    CardInfoRow(label: "Account", value: card.maskedAccountNumber)
                    CardInfoRow(label: "Status", value: card.status)
                    CardInfoRow(label: "Valid", value: "\(card.validFrom) - \(card.validUntil)")
                }
                .padding(.horizontal, 40)
                .padding(.top, 40)
                
                Spacer()
                
               
                Button(action: {
                    // flta Eliminar tarjeta
                }) {
                    Text("Eliminar tarjeta")
                        .font(.system(size: 18, weight: .semibold))
                        .foregroundColor(Color(hex: "#5B259F"))
                }
                .padding(.bottom, 40)
            }
        }
        .navigationBarHidden(true)
    }
}

struct CardInfoRow: View {
    let label: String
    let value: String
    
    var body: some View {
        HStack {
            Text(label)
                .font(.system(size: 16))
                .foregroundColor(.gray)
                .frame(width: 80, alignment: .leading)
            
            Text(value)
                .font(.system(size: 16, weight: .medium))
                .foregroundColor(.black)
            
            Spacer()
        }
    }
}

#Preview {
    NavigationStack {
        CardDetailsView(
            card: Card(
                userId: "123",
                name: "Jaka mambang",
                bank: "Mabank",
                accountNumber: "2138",
                status: "Active",
                validFrom: "2020",
                validUntil: "2025",
                type: "VISA"
            )
        )
    }
}
