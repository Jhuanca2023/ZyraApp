import SwiftUI

struct WalletView: View {
    @StateObject private var viewModel = WalletViewModel()
    @Environment(\.dismiss) var dismiss
    
    var body: some View {
        NavigationStack {
            ZStack {
                Color(.systemGray6)
                    .ignoresSafeArea()
                
                VStack(spacing: 20) {
                    
                    HStack {
                        BackButton(action: {
                            dismiss()
                        })
                        Spacer()
                        Text("Tu Cartera")
                            .font(.system(size: 20, weight: .bold))
                            .foregroundColor(Color(hex: "#1F1F39"))
                        Spacer()
                        
                        NavigationLink(destination: AddCardIntroView()) {
                            Image(systemName: "plus")
                                .font(.system(size: 20, weight: .bold))
                                .foregroundColor(Color(hex: "#5B259F"))
                        }
                    }
                    .padding(.horizontal)
                    .padding(.top, 10)
                    
                    if viewModel.isLoading {
                        Spacer()
                        ProgressView()
                        Spacer()
                    } else if viewModel.cards.isEmpty {
                        Spacer()
                        VStack(spacing: 15) {
                            Image(systemName: "creditcard.trianglebadge.exclamationmark")
                                .font(.system(size: 50))
                                .foregroundColor(.gray)
                            Text("No tienes tarjetas guardadas")
                                .font(.headline)
                                .foregroundColor(.gray)
                        }
                        Spacer()
                    } else {
                        ScrollView {
                            VStack(spacing: 15) {
                                ForEach(viewModel.cards) { card in
                                    Button(action: {
                                        viewModel.setActiveCard(card.id)
                                    }) {
                                        HStack {
                                           
                                            RoundedRectangle(cornerRadius: 8)
                                                .fill(card.colorValue)
                                                .frame(width: 50, height: 35)
                                                .overlay(
                                                    Text("VISA")
                                                        .font(.system(size: 8, weight: .bold))
                                                        .foregroundColor(.white)
                                                )
                                            
                                            VStack(alignment: .leading, spacing: 4) {
                                                Text(card.holderName)
                                                    .font(.system(size: 16, weight: .semibold))
                                                    .foregroundColor(.black)
                                                Text("**** **** **** \(card.lastFourDigits)")
                                                    .font(.system(size: 14))
                                                    .foregroundColor(.gray)
                                            }
                                            
                                            Spacer()
                                            
                                            if viewModel.activeCardId == card.id {
                                                Image(systemName: "checkmark.circle.fill")
                                                    .foregroundColor(Color(hex: "#5B259F"))
                                                    .font(.system(size: 20))
                                            } else {
                                                Image(systemName: "circle")
                                                    .foregroundColor(.gray)
                                                    .font(.system(size: 20))
                                            }
                                        }
                                        .padding()
                                        .background(Color.white)
                                        .cornerRadius(16)
                                        .shadow(color: .black.opacity(0.05), radius: 5, x: 0, y: 2)
                                        .overlay(
                                            RoundedRectangle(cornerRadius: 16)
                                                .stroke(viewModel.activeCardId == card.id ? Color(hex: "#5B259F") : Color.clear, lineWidth: 2)
                                        )
                                    }
                                }
                            }
                            .padding(.horizontal)
                            .padding(.top, 10)
                        }
                    }
                }
            }
            .navigationBarHidden(true)
            .onAppear {
                viewModel.fetchCards()
            }
        }
    }
}

#Preview {
    WalletView()
}
