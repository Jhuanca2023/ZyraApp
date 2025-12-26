import SwiftUI

struct WalletView: View {
    @StateObject private var viewModel = CardsViewModel()
    @EnvironmentObject var tabBarManager: TabBarManager
    @Environment(\.dismiss) private var dismiss
    @State private var showPremiumView = false
    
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
                    
                    Text("Cartera")
                        .font(.system(size: 24, weight: .bold))
                        .foregroundColor(.black)
                    
                    Spacer()
                    
                   
                    Color.clear.frame(width: 36, height: 36)
                }
                .padding(.horizontal, 20)
                .padding(.top, 20)
                .padding(.bottom, 30)
                
                
                if viewModel.isLoading {
                    Spacer()
                    ProgressView()
                        .tint(Color(hex: "#45197D"))
                    Spacer()
                } else if viewModel.cards.isEmpty {
                    emptyStateView
                } else {
                    cardsListView
                }
            }
        }
        .navigationBarHidden(true)
        .onAppear {
            tabBarManager.hide()
            Task {
                await viewModel.fetchCards()
            }
        }
        .refreshable {
            await viewModel.fetchCards()
        }
        .sheet(isPresented: $showPremiumView) {
            PremiumView()
        }
    }
    
    private var emptyStateView: some View {
        VStack(spacing: 20) {
            Spacer()
            
            ZStack {
                Circle()
                    .fill(Color.white)
                    .frame(width: 120, height: 120)
                    .shadow(color: Color.black.opacity(0.1), radius: 20, x: 0, y: 10)
                
                Image(systemName: "creditcard")
                    .font(.system(size: 50))
                    .foregroundColor(Color(hex: "#45197D").opacity(0.3))
            }
            
            Text("No tienes tarjetas")
                .font(.system(size: 24, weight: .bold))
                .foregroundColor(.black)
            
            Text("Agrega una tarjeta para empezar\na gestionar tu cartera")
                .font(.system(size: 16))
                .foregroundColor(.gray)
                .multilineTextAlignment(.center)
                .padding(.horizontal, 40)
            
            if viewModel.canAddMoreCards {
                NavigationLink(destination: AddCardIntroView()) {
                    Text("Agregar Tarjeta")
                        .font(.system(size: 18, weight: .semibold))
                        .foregroundColor(.white)
                        .frame(maxWidth: 280)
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
                .padding(.top, 20)
            } else {
                Button(action: { showPremiumView = true }) {
                    Text("Ver Premium")
                        .font(.system(size: 18, weight: .semibold))
                        .foregroundColor(.white)
                        .frame(maxWidth: 280)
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
                .padding(.top, 20)
            }
            
            Spacer()
        }
    }
    
    private var cardsListView: some View {
        ScrollView(showsIndicators: false) {
            VStack(spacing: 20) {
                
                totalBalanceCard
                
                
                HStack {
                    Text("Mis Tarjetas")
                        .font(.system(size: 20, weight: .bold))
                        .foregroundColor(.black)
                    
                    Spacer()
                    
                    Text("\(viewModel.cards.count) tarjeta\(viewModel.cards.count == 1 ? "" : "s")")
                        .font(.system(size: 14))
                        .foregroundColor(.gray)
                }
                .padding(.horizontal, 20)
                .padding(.top, 10)
                
                
                ForEach(viewModel.cards) { card in
                    NavigationLink(destination: CardDetailsView(card: card)) {
                        CardRowView(card: card)
                    }
                    .buttonStyle(PlainButtonStyle())
                }
                
               
                if viewModel.canAddMoreCards {
                    NavigationLink(destination: AddCardIntroView()) {
                        HStack {
                            Image(systemName: "plus.circle.fill")
                                .font(.system(size: 24))
                                .foregroundColor(Color(hex: "#5B259F"))
                            
                            Text("Agregar nueva tarjeta")
                                .font(.system(size: 16, weight: .semibold))
                                .foregroundColor(Color(hex: "#5B259F"))
                            
                            Spacer()
                        }
                        .padding(20)
                        .background(Color.white)
                        .cornerRadius(20)
                        .overlay(
                            RoundedRectangle(cornerRadius: 20)
                                .stroke(Color(hex: "#5B259F").opacity(0.3), lineWidth: 2)
                                .strokeBorder(style: StrokeStyle(lineWidth: 2, dash: [8, 4]))
                        )
                        .padding(.horizontal, 20)
                    }
                    .padding(.top, 10)
                } else {
                    Button(action: { showPremiumView = true }) {
                        HStack {
                            Image(systemName: "lock.circle.fill")
                                .font(.system(size: 24))
                                .foregroundColor(Color(hex: "#5B259F"))
                            
                            Text("Límite alcanzado (\(viewModel.cardLimit)). Ver Premium")
                                .font(.system(size: 16, weight: .semibold))
                                .foregroundColor(Color(hex: "#5B259F"))
                            
                            Spacer()
                        }
                        .padding(20)
                        .background(Color.white)
                        .cornerRadius(20)
                        .overlay(
                            RoundedRectangle(cornerRadius: 20)
                                .stroke(Color(hex: "#5B259F").opacity(0.3), lineWidth: 2)
                                .strokeBorder(style: StrokeStyle(lineWidth: 2, dash: [8, 4]))
                        )
                        .padding(.horizontal, 20)
                    }
                    .padding(.top, 10)
                }
            }
            .padding(.bottom, 40)
        }
    }
    
    private var totalBalanceCard: some View {
        ZStack {
            RoundedRectangle(cornerRadius: 30)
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
                .frame(height: 160)
            
            VStack(spacing: 12) {
                Text("Balance Total")
                    .font(.system(size: 16, weight: .medium))
                    .foregroundColor(.white.opacity(0.8))
                
                Text(formatTotalBalance())
                    .font(.system(size: 42, weight: .bold))
                    .foregroundColor(.white)
                
                HStack(spacing: 20) {
                    HStack(spacing: 6) {
                        Image(systemName: "creditcard.fill")
                            .font(.system(size: 14))
                        Text("\(viewModel.cards.count)")
                            .font(.system(size: 14, weight: .semibold))
                    }
                    .foregroundColor(.white.opacity(0.9))
                    
                    Circle()
                        .fill(Color.white.opacity(0.5))
                        .frame(width: 4, height: 4)
                    
                    Text("Cartera Activa")
                        .font(.system(size: 14, weight: .medium))
                        .foregroundColor(.white.opacity(0.9))
                }
            }
        }
        .padding(.horizontal, 20)
        .padding(.top, 10)
    }
    
    private func formatTotalBalance() -> String {
        let total = viewModel.cards.reduce(0.0) { $0 + $1.balance }
        return String(format: "$%.2f", total)
    }
}


struct CardRowView: View {
    let card: Card
    
    var body: some View {
        HStack(spacing: 16) {
            
            ZStack {
                Circle()
                    .fill(
                        LinearGradient(
                            colors: [
                                Color(hex: "#5B259F"),
                                Color(hex: "#7B3FBF")
                            ],
                            startPoint: .topLeading,
                            endPoint: .bottomTrailing
                        )
                    )
                    .frame(width: 60, height: 60)
                
                Image(systemName: "creditcard.fill")
                    .font(.system(size: 24))
                    .foregroundColor(.white)
            }
            
           
            VStack(alignment: .leading, spacing: 6) {
                Text(card.cardName)
                    .font(.system(size: 17, weight: .semibold))
                    .foregroundColor(.black)
                
                Text(card.maskedCardNumber)
                    .font(.system(size: 14))
                    .foregroundColor(.gray)
            }
            
            Spacer()
            
            
            VStack(alignment: .trailing, spacing: 4) {
                Text(card.formattedBalance)
                    .font(.system(size: 18, weight: .bold))
                    .foregroundColor(Color(hex: "#45197D"))
                
                Image(systemName: "chevron.right")
                    .font(.system(size: 14))
                    .foregroundColor(.gray.opacity(0.5))
            }
        }
        .padding(20)
        .background(Color.white)
        .cornerRadius(20)
        .shadow(color: Color.black.opacity(0.05), radius: 10, x: 0, y: 4)
        .padding(.horizontal, 20)
    }
}

#Preview {
    NavigationStack {
        WalletView()
    }
}
