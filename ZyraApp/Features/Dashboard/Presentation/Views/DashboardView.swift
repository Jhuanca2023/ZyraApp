import SwiftUI

struct DashboardView: View {
    @StateObject private var profileViewModel = ProfileViewModel()
    
    var body: some View {
        NavigationStack {
            ScrollView {
                VStack {
                    
                    // Header
                    HStack {
                        Image(systemName: "person.circle.fill")
                            .resizable()
                            .frame(width: 50, height: 50)
                            .foregroundColor(Color(hex: "#45197D").opacity(0.7))
                        
                        VStack(alignment: .leading) {
                            Text("Hola, \(profileViewModel.user?.name ?? "Usuario")")
                                .font(.subheadline)
                                .foregroundColor(.gray)
                            Text("Billetera")
                                .font(.system(size: 20, weight: .bold))
                                .foregroundColor(.blue)
                        }
                        .frame(maxWidth: .infinity, alignment: .leading)
                        .padding(.leading, 10)
                    }
                    
                    Text("Activo")
                        .frame(maxWidth: .infinity, alignment: .leading)
                        .font(.system(size: 14, weight: .semibold))
                        .foregroundColor(.gray.opacity(0.4))
                        .padding(.leading, 10)
                        .padding(.top, -30)
                    
                    // Cards / content
                    ForEach(0..<1) { i in
                        Text("Contenido \(i + 1)")
                            .frame(maxWidth: .infinity)
                            .frame(height: 100)
                            .background(Color.gray.opacity(0.3))
                            .cornerRadius(12)
                    }
                    
                    // Action items
                    HStack(spacing: 26) {
                        ActionItem(icon: "creditcard.fill",
                                   label: "Payment",
                                   destination: AnyView(DashboardView()))
                        
                        ActionItem(icon: "arrow.right.arrow.left.circle.fill",
                                   label: "Transfer",
                                   destination: AnyView(DashboardView()))
                        
                        ActionItem(icon: "banknote.fill",
                                   label: "Payout",
                                   destination: AnyView(DashboardView()))
                        
                        ActionItem(icon: "plus.circle.fill",
                                   label: "Top Up",
                                   destination: AnyView(DashboardView()))
                    }
                    .padding(.top, 15)
                    
                    // Transactions title
                    HStack {
                        Text("Última transacción")
                            .font(.system(size: 20, weight: .bold))
                            .frame(maxWidth: .infinity, alignment: .leading)
                        
                        Text("Ver todas")
                            .font(.system(size: 12, weight: .semibold))
                            .foregroundColor(.purple)
                            .frame(maxWidth: .infinity, alignment: .trailing)
                    }
                    .padding(.top, 20)
                    
                    // Transaction list
                    VStack(spacing: 12) {
                        TransactionItem(image: "person.circle.fill",
                                        title: "Netflix",
                                        subtitle: "123456789",
                                        amount: "$23")
                        
                        TransactionItem(image: "person.circle.fill",
                                        title: "Amazon Prime",
                                        subtitle: "987654",
                                        amount: "$12")
                        
                        TransactionItem(image: "person.circle.fill",
                                        title: "Spotify",
                                        subtitle: "441122",
                                        amount: "$8")
                        
                        TransactionItem(image: "person.circle.fill",
                                        title: "Disney+",
                                        subtitle: "778899",
                                        amount: "$10")
                    }
                }
            }
        }
        .padding()
    }
}

#Preview {
    DashboardView()
}
