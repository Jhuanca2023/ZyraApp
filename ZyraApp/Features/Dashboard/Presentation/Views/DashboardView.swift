import SwiftUI

struct DashboardView: View {
    @StateObject private var profileViewModel = ProfileViewModel()
    @StateObject private var cardsViewModel = CardsViewModel()
    @StateObject private var movementsViewModel = MovementsViewModel()
    @StateObject private var bankingViewModel = BankingViewModel()
    @EnvironmentObject var tabBarManager: TabBarManager
    @State private var navigateToAddCard = false
    @State private var showPremiumView = false
    
    var body: some View {
        NavigationStack {
            ScrollView(showsIndicators: false) {
                VStack(spacing: 20) {
                   
                    HStack {
                        VStack(alignment: .leading, spacing: 4) {
                            Text("Billetera")
                                .font(.system(size: 28, weight: .bold))
                                .foregroundColor(.black)
                            
                            if bankingViewModel.hasConnectedBanks {
                                NavigationLink(destination: AccountsListView()) {
                                    HStack(spacing: 4) {
                                        Text("Saldo Total: \(bankingViewModel.totalBalance, format: .currency(code: "PEN"))")
                                            .font(.system(size: 14, weight: .semibold))
                                        Image(systemName: "chevron.right")
                                            .font(.system(size: 12, weight: .bold))
                                    }
                                    .foregroundColor(Color(hex: "#5B259F"))
                                }
                            } else {
                                Text("Activa")
                                    .font(.system(size: 14))
                                    .foregroundColor(.gray.opacity(0.6))
                            }
                        }
                        
                        Spacer()
                        
                        NavigationLink(destination: ProfileView()) {
                            if let user = profileViewModel.user {
                                AvatarView(
                                    name: user.name,
                                    email: user.email,
                                    photoURL: user.photoURL,
                                    size: 60
                                )
                            }
                        }
                    }
                    .padding(.horizontal)
                    .padding(.top, 10)
                    
                   
                    if cardsViewModel.isLoading {
                        ZStack {
                            RoundedRectangle(cornerRadius: 30)
                                .fill(Color.gray.opacity(0.2))
                                .frame(height: 180)
                            
                            ProgressView()
                        }
                        .padding(.horizontal)
                    } else if let firstCard = cardsViewModel.connectedCards.first {
                        NavigationLink(destination: CardDetailsView(card: firstCard)) {
                            cardBalanceView(card: firstCard)
                        }
                        .buttonStyle(PlainButtonStyle())
                        .padding(.horizontal)
                    } else {
                        emptyCardView
                            .padding(.horizontal)
                    }
                    
                  
                    HStack(spacing: 20) {
                        NavigationLink(destination: MetasView()) {
                            VStack(spacing: 10) {
                                ZStack {
                                    Circle()
                                        .fill(Color.white)
                                        .frame(width: 48, height: 48)
                                        .shadow(
                                            color: Color(hex: "#27224680").opacity(0.1),
                                            radius: 12,
                                            x: 0,
                                            y: 4
                                        )
                                    
                                    Image(systemName: "arrow.left.arrow.right")
                                        .font(.system(size: 20, weight: .semibold))
                                        .foregroundColor(Color(hex: "#5B259F"))
                                }
                                
                                Text("Metas")
                                    .font(.system(size: 12))
                                    .foregroundColor(Color(hex: "#5B259F"))
                            }
                        }
                        
                        NavigationLink(destination: CategoriasView()) {
                            VStack(spacing: 10) {
                                ZStack {
                                    Circle()
                                        .fill(Color.white)
                                        .frame(width: 48, height: 48)
                                        .shadow(
                                            color: Color(hex: "#27224680").opacity(0.1),
                                            radius: 12,
                                            x: 0,
                                            y: 4
                                        )
                                    
                                    Image(systemName: "tag.fill")
                                        .font(.system(size: 20, weight: .semibold))
                                        .foregroundColor(Color(hex: "#5B259F"))
                                }
                                
                                Text("Categorías")
                                    .font(.system(size: 12))
                                    .foregroundColor(Color(hex: "#5B259F"))
                            }
                        }
                        
                        NavigationLink(destination: MovementsView()) {
                            VStack(spacing: 10) {
                                ZStack {
                                    Circle()
                                        .fill(Color.white)
                                        .frame(width: 48, height: 48)
                                        .shadow(
                                            color: Color(hex: "#27224680").opacity(0.1),
                                            radius: 12,
                                            x: 0,
                                            y: 4
                                        )
                                    
                                    Image(systemName: "dollarsign.circle")
                                        .font(.system(size: 20, weight: .semibold))
                                        .foregroundColor(Color(hex: "#5B259F"))
                                }
                                
                                Text("Movimientos")
                                    .font(.system(size: 12))
                                    .foregroundColor(Color(hex: "#5B259F"))
                            }
                        }
                        
                        if cardsViewModel.canAddMoreCards {
                            NavigationLink(destination: AddCardIntroView()) {
                                VStack(spacing: 10) {
                                    ZStack {
                                        Circle()
                                            .fill(Color.white)
                                            .frame(width: 48, height: 48)
                                            .shadow(
                                                color: Color(hex: "#27224680").opacity(0.1),
                                                radius: 12,
                                                x: 0,
                                                y: 4
                                            )
                                        
                                        Image(systemName: "plus")
                                            .font(.system(size: 20, weight: .semibold))
                                            .foregroundColor(Color(hex: "#5B259F"))
                                    }
                                    
                                    Text("Targeta")
                                        .font(.system(size: 12))
                                        .foregroundColor(Color(hex: "#5B259F"))
                                }
                            }
                        } else {
                            Button(action: { showPremiumView = true }) {
                                VStack(spacing: 10) {
                                    ZStack {
                                        Circle()
                                            .fill(Color.white)
                                            .frame(width: 48, height: 48)
                                            .shadow(
                                                color: Color(hex: "#27224680").opacity(0.1),
                                                radius: 12,
                                                x: 0,
                                                y: 4
                                            )
                                        
                                        Image(systemName: "lock.fill")
                                            .font(.system(size: 18, weight: .semibold))
                                            .foregroundColor(Color(hex: "#5B259F"))
                                    }
                                    
                                    Text("Targeta")
                                        .font(.system(size: 12))
                                        .foregroundColor(Color(hex: "#5B259F"))
                                }
                            }
                        }
                    }
                    .padding(.horizontal)
                    
                    
               
                    AnalyticsGraphView(movements: movementsViewModel.movements)
                        .padding(.vertical, 10)
                    
                    
                    HStack {
                        Text("última transacción")
                            .font(.system(size: 20, weight: .bold))
                            .foregroundColor(.black)
                        
                        Spacer()
                        
                        NavigationLink(destination: MovementsView()) {
                            Text("ver todas")
                                .font(.system(size: 14, weight: .medium))
                                .foregroundColor(Color(hex: "#5B259F"))
                        }
                    }
                    .padding(.horizontal)
                    
                    
                    if movementsViewModel.isLoading {
                        ProgressView()
                            .padding()
                    } else if movementsViewModel.movements.isEmpty {
                        VStack(spacing: 20) {
                            Text("Conecta tus cuentas para ver transacciones")
                                .font(.system(size: 14))
                                .foregroundColor(.gray)
                                .multilineTextAlignment(.center)
                            
                            NavigationLink(destination: BankSelectionView()) {
                                Text("Sincronizar Bancos")
                                    .font(.system(size: 16, weight: .semibold))
                                    .foregroundColor(Color(hex: "#5B259F"))
                                    .padding(.horizontal, 32)
                                    .padding(.vertical, 14)
                                    .overlay(
                                        RoundedRectangle(cornerRadius: 25)
                                            .stroke(Color(hex: "#5B259F"), lineWidth: 2)
                                    )
                            }
                        }
                        .padding(.vertical, 30)
                    } else {
                        VStack(spacing: 0) {
                            ForEach(movementsViewModel.movements.prefix(3)) { movement in
                                MovementItem(movement: movement)
                                    .padding(.horizontal)
                                    .padding(.vertical, 8)
                            }
                        }
                    }
                    
                    Spacer(minLength: 40)
                }
                .padding(.bottom, 100)
            }
            .background(Color(.systemGray6))
            .onAppear {
                tabBarManager.show()
                Task {
                    await cardsViewModel.fetchCards()
                    await bankingViewModel.loadInitialData()
                    movementsViewModel.loadMovements()
                }
            }
            .refreshable {
                await cardsViewModel.fetchCards()
                await bankingViewModel.loadInitialData()
                movementsViewModel.loadMovements()
            }
        }
        .sheet(isPresented: $showPremiumView) {
            PremiumView()
        }
    }
    
    private func cardBalanceView(card: Card) -> some View {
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
                .frame(height: 180)
            
            HStack {
                VStack(alignment: .leading, spacing: 8) {
                    Text("Balance")
                        .font(.system(size: 16, weight: .medium))
                        .foregroundColor(.white.opacity(0.8))
                    
                    Text(card.formattedBalance)
                        .font(.system(size: 36, weight: .bold))
                        .foregroundColor(.white)
                }
                
                Spacer()
                
                VStack(alignment: .trailing, spacing: 8) {
                    Text("Card")
                        .font(.system(size: 14))
                        .foregroundColor(.white.opacity(0.7))
                    
                    Text(card.cardName)
                        .font(.system(size: 24, weight: .semibold))
                        .foregroundColor(.white)
                    
                    Text(card.maskedCardNumber)
                        .font(.system(size: 12))
                        .foregroundColor(.white.opacity(0.7))
                }
            }
            .padding(.horizontal, 30)
        }
    }
    
    private var emptyCardView: some View {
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
                .frame(height: 180)
            
            VStack(spacing: 12) {
                Image(systemName: "creditcard")
                    .font(.system(size: 40))
                    .foregroundColor(.white.opacity(0.5))
                
                Text("Sin tarjetas")
                    .font(.system(size: 18, weight: .semibold))
                    .foregroundColor(.white)
                
                Text("$ 0.00")
                    .font(.system(size: 32, weight: .bold))
                    .foregroundColor(.white)
                
                Text("Agrega una tarjeta para empezar")
                    .font(.system(size: 14))
                    .foregroundColor(.white.opacity(0.7))
            }
        }
    }
}


struct DashboardActionButton: View {
    let icon: String
    let label: String
    let action: () -> Void
    
    var body: some View {
        VStack(spacing: 10) {
            Button(action: action) {
                ZStack {
                    Circle()
                        .fill(Color.white)
                        .frame(width: 48, height: 48)
                        .shadow(
                            color: Color(hex: "#27224680").opacity(0.1),
                            radius: 12,
                            x: 0,
                            y: 4
                        )
                    
                    Image(systemName: icon)
                        .font(.system(size: 20, weight: .semibold))
                        .foregroundColor(Color(hex: "#5B259F"))
                }
            }
            
            Text(label)
                .font(.system(size: 12))
                .foregroundColor(Color(hex: "#5B259F"))
        }
    }
}

#Preview {
    DashboardView()
}
