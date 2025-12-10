import SwiftUI

struct DashboardView: View {
    @StateObject private var profileViewModel = ProfileViewModel()
    @EnvironmentObject var tabBarManager: TabBarManager
    @State private var showAddCard = false
    
    var body: some View {
        NavigationStack {
            ScrollView(showsIndicators: false) {
                VStack(spacing: 20) {
                   
                    HStack {
                        VStack(alignment: .leading, spacing: 4) {
                            Text("Billetera")
                                .font(.system(size: 28, weight: .bold))
                                .foregroundColor(.black)
                            
                            Text("Activa")
                                .font(.system(size: 14))
                                .foregroundColor(.gray.opacity(0.6))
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
                    
                   
                    NavigationLink(destination: CardDetailsView(
                        card: Card(
                            userId: profileViewModel.user?.id ?? "",
                            name: profileViewModel.user?.name ?? "Usuario",
                            bank: "Mabank",
                            accountNumber: "2138",
                            validFrom: "2020",
                            validUntil: "2025"
                        )
                    )) {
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
                                    
                                    Text("$ 1.234")
                                        .font(.system(size: 36, weight: .bold))
                                        .foregroundColor(.white)
                                }
                                
                                Spacer()
                                
                                VStack(alignment: .trailing, spacing: 8) {
                                    Text("Card")
                                        .font(.system(size: 14))
                                        .foregroundColor(.white.opacity(0.7))
                                    
                                    Text("Mabank")
                                        .font(.system(size: 24, weight: .semibold))
                                        .foregroundColor(.white)
                                }
                            }
                            .padding(.horizontal, 30)
                        }
                        .padding(.horizontal)
                    }
                    .buttonStyle(PlainButtonStyle())
                    
                  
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
                                
                                Text("Transfer")
                                    .font(.system(size: 12))
                                    .foregroundColor(Color(hex: "#5B259F"))
                            }
                        }
                        
                        DashboardActionButton(
                            icon: "arrow.up",
                            label: "Payment",
                            action: {}
                        )
                        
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
                                
                                Text("Payout")
                                    .font(.system(size: 12))
                                    .foregroundColor(Color(hex: "#5B259F"))
                            }
                        }
                        
                        DashboardActionButton(
                            icon: "plus",
                            label: "Top up",
                            action: { showAddCard = true }
                        )
                    }
                    .padding(.horizontal)
                    .navigationDestination(isPresented: $showAddCard) {
                        AddCardIntroView()
                    }
                    
                    
                    VStack(spacing: 12) {
                        Image(systemName: "chart.line.uptrend.xyaxis")
                            .font(.system(size: 40))
                            .foregroundColor(.gray.opacity(0.3))
                        
                        Text("No hay gastos este mes")
                            .font(.system(size: 14))
                            .foregroundColor(.gray.opacity(0.5))
                    }
                    .frame(maxWidth: .infinity)
                    .padding(.vertical, 30)
                    
                    
                    HStack {
                        Text("última transacción")
                            .font(.system(size: 20, weight: .bold))
                            .foregroundColor(.black)
                        
                        Spacer()
                        
                        Button(action: {}) {
                            Text("ver todos")
                                .font(.system(size: 14, weight: .medium))
                                .foregroundColor(Color(hex: "#5B259F"))
                        }
                    }
                    .padding(.horizontal)
                    
                
                    VStack(spacing: 20) {
                        Text("Conecta tus cuentas para ver transacciones")
                            .font(.system(size: 14))
                            .foregroundColor(.gray)
                            .multilineTextAlignment(.center)
                        
                        Button(action: {}) {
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
                    
                    Spacer(minLength: 40)
                }
                .padding(.bottom, 100)
            }
            .background(Color(.systemGray6))
            .onAppear {
                tabBarManager.show()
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
