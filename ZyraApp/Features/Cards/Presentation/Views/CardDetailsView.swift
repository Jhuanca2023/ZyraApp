import SwiftUI

struct CardDetailsView: View {
    @Environment(\.dismiss) var dismiss
    @StateObject private var viewModel = CardsViewModel()
    @StateObject private var movementsViewModel = MovementsViewModel()
    let card: Card
    @State private var showDeleteAlert = false
    @State private var showAddMovement = false
    
    var body: some View {
        ZStack {
            Color(.systemGray6).ignoresSafeArea()
            
            VStack(spacing: 0) {
                
                HStack {
                    BackButton(action: {
                        dismiss()
                    })
                    
                    Spacer()
                    
                    Text("Detalle de Tarjeta")
                        .font(.system(size: 20, weight: .bold))
                        .foregroundColor(.black)
                    
                    Spacer()
                    
                    
                    Color.clear.frame(width: 40, height: 40)
                }
                .padding(.horizontal)
                .padding(.top, 10)
                .padding(.bottom, 20)
                
                List {
                   
                    Section {
                        VStack(spacing: 24) {
                            CreditCardView(
                                cardNumber: card.cardNumber,
                                cardHolderName: card.cardHolderName,
                                expiryDate: card.expiryDate,
                                cvv: card.cvv,
                                showBack: false
                            )
                            .padding(.horizontal, 20)
                            
                            HStack(spacing: 20) {
                                Button(action: {
                                    showAddMovement = true
                                }) {
                                    VStack(spacing: 8) {
                                        ZStack {
                                            Circle()
                                                .fill(Color(hex: "#5B259F").opacity(0.1))
                                                .frame(width: 60, height: 60)
                                            
                                            Image(systemName: "plus")
                                                .font(.system(size: 24, weight: .bold))
                                                .foregroundColor(Color(hex: "#5B259F"))
                                        }
                                        
                                        Text("Agregar")
                                            .font(.system(size: 14, weight: .medium))
                                            .foregroundColor(.black)
                                    }
                                }
                                .buttonStyle(PlainButtonStyle())
                                
                                Button(action: {
                                    showDeleteAlert = true
                                }) {
                                    VStack(spacing: 8) {
                                        ZStack {
                                            Circle()
                                                .fill(Color.red.opacity(0.1))
                                                .frame(width: 60, height: 60)
                                            
                                            Image(systemName: "trash")
                                                .font(.system(size: 24, weight: .bold))
                                                .foregroundColor(.red)
                                        }
                                        
                                        Text("Eliminar")
                                            .font(.system(size: 14, weight: .medium))
                                            .foregroundColor(.black)
                                    }
                                }
                                .buttonStyle(PlainButtonStyle())
                            }
                        }
                        .padding(.vertical, 20)
                        .listRowSeparator(.hidden)
                        .listRowBackground(Color.clear)
                        .listRowInsets(EdgeInsets())
                    }
                    
                    
                    Section(header: 
                        Text("Movimientos Recientes")
                            .font(.system(size: 18, weight: .bold))
                            .foregroundColor(.black)
                            .padding(.leading, 20)
                            .padding(.bottom, 10)
                            .textCase(nil)
                            .listRowInsets(EdgeInsets())
                            .background(Color.clear)
                    ) {
                        if movementsViewModel.isLoading {
                            ProgressView()
                                .frame(maxWidth: .infinity, alignment: .center)
                                .listRowSeparator(.hidden)
                                .listRowBackground(Color.clear)
                        } else if movementsViewModel.movements.isEmpty {
                            Text("No hay movimientos en esta tarjeta")
                                .foregroundColor(.gray)
                                .frame(maxWidth: .infinity, alignment: .center)
                                .padding()
                                .listRowSeparator(.hidden)
                                .listRowBackground(Color.clear)
                        } else {
                            ForEach(movementsViewModel.movements) { movement in
                                MovementItem(movement: movement)
                                    .listRowSeparator(.hidden)
                                    .listRowBackground(Color.clear)
                                    .listRowInsets(EdgeInsets(top: 8, leading: 20, bottom: 8, trailing: 20))
                            }
                            .onDelete { indexSet in
                                let movementsToDelete = indexSet.map { movementsViewModel.movements[$0] }
                                for movement in movementsToDelete {
                                    movementsViewModel.deleteMovement(movement)
                                }
                            }
                        }
                    }
                }
                .listStyle(.plain)
                .scrollContentBackground(.hidden)
                .padding(.bottom, 40)
            }
        }
        .navigationBarHidden(true)
        .toolbar(.hidden, for: .tabBar)
        .onAppear {
            if let cardId = card.id {
                movementsViewModel.loadMovements(for: cardId)
            }
        }
        .sheet(isPresented: $showAddMovement) {
            AddMovementSheet(
                viewModel: movementsViewModel,
                preSelectedCardId: card.id
            )
            .presentationDetents([.large])
        }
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
