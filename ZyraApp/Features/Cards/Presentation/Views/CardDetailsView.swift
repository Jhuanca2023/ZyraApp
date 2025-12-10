import SwiftUI

struct CardDetailsView: View {
    @Environment(\.dismiss) var dismiss
    @StateObject private var viewModel = CardsViewModel()
    let card: Card
    @State private var showDeleteAlert = false
    
    var body: some View {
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
                
                Text("Detalle de tarjeta")
                    .font(.system(size: 20, weight: .bold))
                    .foregroundColor(.black)
                
                Spacer()
                
                Color.clear
                    .frame(width: 40, height: 40)
            }
            .padding(.horizontal)
            .padding(.top, 10)
            
            CreditCardView(
                cardNumber: card.cardNumber,
                cardHolderName: card.cardHolderName,
                expiryDate: card.expiryDate,
                cvv: card.cvv,
                showBack: false
            )
            .padding(.horizontal, 40)
            .padding(.vertical, 20)
            
            VStack(spacing: 20) {
                DetailRow(label: "Name", value: card.cardHolderName)
                DetailRow(label: "Bank", value: "Mabank")
                DetailRow(label: "Account", value: card.maskedCardNumber)
                DetailRow(label: "Status", value: "Active")
                DetailRow(label: "Valid", value: "20\(card.expiryDate.replacingOccurrences(of: "/", with: " - 20"))")
            }
            .padding(.horizontal, 40)
            
            Spacer()
            
            Button(action: {
                showDeleteAlert = true
            }) {
                Text("Eliminar tarjeta")
                    .font(.system(size: 18, weight: .semibold))
                    .foregroundColor(Color(hex: "#5B259F"))
                    .frame(maxWidth: .infinity)
                    .frame(height: 56)
                    .background(Color.white)
                    .cornerRadius(28)
                    .overlay(
                        RoundedRectangle(cornerRadius: 28)
                            .stroke(Color(hex: "#5B259F"), lineWidth: 2)
                    )
            }
            .padding(.horizontal, 40)
            .padding(.bottom, 40)
        }
        .background(Color(.systemGray6))
        .navigationBarHidden(true)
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
