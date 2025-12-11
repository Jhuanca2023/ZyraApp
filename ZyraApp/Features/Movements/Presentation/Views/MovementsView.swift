import SwiftUI

struct MovementsView: View {
    @StateObject private var viewModel = MovementsViewModel()
    @Environment(\.dismiss) private var dismiss
    @State private var showAddSheet = false
    
    var body: some View {
        ZStack {
            Color(.systemGray6).ignoresSafeArea()
            
            VStack(spacing: 0) {
                
                HStack {
                    BackButton(action: {
                        dismiss()
                    })
                    
                    Spacer()
                    
                    Text("Movimientos")
                        .font(.system(size: 24, weight: .bold))
                        .foregroundColor(.black)
                    
                    Spacer()
                    
                    Color.clear.frame(width: 36, height: 36)
                }
                .padding(.horizontal, 20)
                .padding(.top, 20)
                .padding(.bottom, 20)
                
               
                HStack(spacing: 12) {
                    TabButton(
                        title: "Todos",
                        isSelected: viewModel.selectedTab == 0,
                        action: { viewModel.selectedTab = 0 }
                    )
                    
                    TabButton(
                        title: "Gastos",
                        isSelected: viewModel.selectedTab == 1,
                        action: { viewModel.selectedTab = 1 }
                    )
                    
                    TabButton(
                        title: "Ingresos",
                        isSelected: viewModel.selectedTab == 2,
                        action: { viewModel.selectedTab = 2 }
                    )
                }
                .padding(.horizontal)
                .padding(.bottom, 20)
                
               
                if viewModel.filteredMovements.isEmpty {
                   
                    VStack(spacing: 16) {
                        Text("No hay movimientos registrados")
                            .font(.system(size: 16))
                            .foregroundColor(.gray)
                            .padding(.top, 60)
                        
                        Spacer()
                    }
                } else {
                   
                    List {
                        ForEach(viewModel.filteredMovements, id: \.id) { movement in
                            MovementItem(movement: movement)
                                .listRowSeparator(.hidden)
                                .listRowBackground(Color.clear)
                                .listRowInsets(EdgeInsets(top: 8, leading: 20, bottom: 8, trailing: 20))
                        }
                        .onDelete(perform: { indexSet in
                            let movementsToDelete = indexSet.map { viewModel.filteredMovements[$0] }
                            for movement in movementsToDelete {
                                viewModel.deleteMovement(movement)
                            }
                        })
                    }
                    .listStyle(.plain)
                    .scrollContentBackground(.hidden)
                    .padding(.bottom, 80)
                }
            }
            
           
            VStack {
                Spacer()
                HStack {
                    Spacer()
                    FloatingActionButton(action: {
                        showAddSheet = true
                    })
                    .padding(.trailing, 20)
                    .padding(.bottom, 110)
                }
            }
        }
        .navigationBarHidden(true)
        .sheet(isPresented: $showAddSheet) {
            AddMovementSheet(viewModel: viewModel)
                .presentationDetents([.large])
        }
    }
}

struct TabButton: View {
    let title: String
    let isSelected: Bool
    let action: () -> Void
    
    var body: some View {
        Button(action: action) {
            Text(title)
                .font(.system(size: 16, weight: .semibold))
                .foregroundColor(isSelected ? .white : .gray)
                .frame(maxWidth: .infinity)
                .padding(.vertical, 12)
                .background(
                    isSelected
                    ? Color(hex: "#5B259F")
                    : Color.gray.opacity(0.2)
                )
                .cornerRadius(20)
        }
    }
}

#Preview {
    NavigationStack {
        MovementsView()
    }
}
