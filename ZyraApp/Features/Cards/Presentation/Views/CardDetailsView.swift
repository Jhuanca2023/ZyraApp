import SwiftUI

struct CardDetailsView: View {
    @Environment(\.dismiss) var dismiss
    @StateObject private var viewModel = CardsViewModel()
    let card: Card
    @State private var showDeleteAlert = false
    
    var body: some View {
        ZStack {
            Color(.systemGray6).ignoresSafeArea()
            
            VStack(spacing: 0) {
                
                HStack {
                    BackButton(action: {
                        dismiss()
                    })
                    
                    Spacer()
                    
                    Text("Detalle de tarjeta")
                        .font(.system(size: 20, weight: .bold))
                        .foregroundColor(.black)
                    
                    Spacer()
                    
                    Color.clear.frame(width: 40, height: 40)
                }
                .padding(.horizontal)
                .padding(.top, 10)
                .padding(.bottom, 20)
                
                ScrollView {
                    VStack(spacing: 30) {
                       
                        CreditCardView(
                            cardNumber: card.cardNumber,
                            cardHolderName: card.cardHolderName,
                            expiryDate: card.expiryDate,
                            cvv: card.cvv,
                            showDetails: false,
                            showBack: false
                        )
                        .shadow(color: Color(hex: "#5B259F").opacity(0.3), radius: 20, x: 0, y: 10)
                        
                        
                        VStack(spacing: 0) {
                            DetailRow(label: "Name", value: card.cardHolderName)
                            DetailRow(label: "Bank", value: card.cardName)
                            DetailRow(label: "Account", value: ".... .... .... " + String(card.cardNumber.suffix(4)))
                            DetailRow(label: "Status", value: "Active")
                            DetailRow(label: "Valid", value: card.expiryDate.isEmpty ? "2020 - 2025" : card.expiryDate)
                        }
                        .padding(.horizontal, 10)
                        
                        Spacer(minLength: 40)
                        
                        
                        Button(action: {
                            showDeleteAlert = true
                        }) {
                            Text("Eliminar tarjeta")
                                .font(.system(size: 16, weight: .bold))
                                .foregroundColor(Color(hex: "#5B259F"))
                        }
                        .padding(.bottom, 30)
                    }
                    .padding(.horizontal, 24)
                }
            }
        }
        .navigationBarHidden(true)
        .toolbar(.hidden, for: .tabBar)
        .alert("Eliminar tarjeta", isPresented: $showDeleteAlert) {
            Button("Cancelar", role: .cancel) { }
            Button("Eliminar", role: .destructive) {
                Task {
                    await viewModel.deleteCard(card)
                    dismiss()
                }
            }
        } message: {
            Text("¿Estás seguro de que deseas eliminar esta tarjeta?")
        }
    }
}

struct DetailRow: View {
    let label: String
    let value: String
    
    var body: some View {
        HStack {
            Text(label)
                .font(.system(size: 16))
                .foregroundColor(.gray)
            
            Spacer()
            
            Text(value)
                .font(.system(size: 16, weight: .semibold))
                .foregroundColor(.black)
        }
        .padding(.vertical, 8)
    }
}

#Preview {
    CardDetailsView(card: Card(
        cardName: "Mi Tarjeta",
        cardNumber: "4208123456780210",
        cardHolderName: "Jaka mambang",
        expiryDate: "08/30",
        cvv: "123",
        balance: 1234.56,
        userId: "test"
    ))
}
