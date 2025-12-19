import SwiftUI

struct BudgetsView: View {
    @StateObject private var viewModel = BudgetsViewModel()
    @EnvironmentObject var tabBarManager: TabBarManager
    @State private var showCreateBudget = false
    
    var body: some View {
        ZStack {
            Color(.systemGray6).ignoresSafeArea()
            
            VStack(spacing: 20) {
                // Header
                HStack {
                    Text("Presupuestos")
                        .font(.system(size: 28, weight: .bold))
                    Spacer()
                    

                }
                .padding(.horizontal)
                .padding(.top)
                
                if viewModel.isLoading {
                    ProgressView()
                        .padding(.top, 50)
                } else if viewModel.budgets.isEmpty {
                    VStack(spacing: 15) {
                        Image(systemName: "chart.pie")
                            .font(.system(size: 50))
                            .foregroundColor(.gray.opacity(0.5))
                        Text("No tienes presupuestos")
                            .font(.system(size: 18, weight: .semibold))
                            .foregroundColor(.gray)
                        Text("Crea uno para controlar tus gastos por categoría")
                            .font(.system(size: 14))
                            .foregroundColor(.gray.opacity(0.7))
                            .multilineTextAlignment(.center)
                            .padding(.horizontal)
                    }
                    .padding(.top, 50)
                } else {
                    ScrollView(showsIndicators: false) {
                        VStack(spacing: 16) {
                            ForEach(viewModel.budgets) { budget in
                                BudgetProgressCard(budget: budget)
                                    .contextMenu {
                                        Button(role: .destructive) {
                                            Task { await viewModel.deleteBudget(budget) }
                                        } label: {
                                            Label("Eliminar", systemImage: "trash")
                                        }
                                    }
                            }
                        }
                        .padding(.horizontal)
                        .padding(.bottom, 100)
                    }
                    .refreshable {
                        await viewModel.loadBudgets()
                    }
                }
                
                Spacer()
            }
            
            VStack {
                Spacer()
                HStack {
                    Spacer()
                    FloatingActionButton(action: {
                        showCreateBudget = true
                    })
                    .padding(.trailing, 20)
                    .padding(.bottom, 110)
                }
            }
        }
        .onAppear {
            tabBarManager.show()
            Task {
                await viewModel.loadBudgets()
            }
        }
        .sheet(isPresented: $showCreateBudget) {
            CreateBudgetView(viewModel: viewModel)
        }
    }
}
