import SwiftUI

struct AdvancedFiltersView: View {
    @ObservedObject var viewModel: AdvancedFiltersViewModel
    @Binding var isPresented: Bool
    var onApply: () -> Void
    @StateObject private var subscriptionViewModel = SubscriptionViewModel()
    @State private var showPremiumView = false
    
    var body: some View {
        NavigationView {
            ZStack {
                Form {
                Section(header: Text("Fecha")) {
                    ScrollView(.horizontal, showsIndicators: false) {
                        HStack {
                            ForEach(DateRangeOption.allCases) { option in
                                Button(action: { viewModel.setDateRange(option) }) {
                                    Text(option.rawValue)
                                        .font(.caption)
                                        .padding(.horizontal, 12)
                                        .padding(.vertical, 6)
                                        .background(Color.blue.opacity(0.1))
                                        .cornerRadius(15)
                                }
                            }
                        }
                    }
                    .padding(.vertical, 5)
                    
                    DatePicker("Desde", selection: $viewModel.startDate, displayedComponents: .date)
                    DatePicker("Hasta", selection: $viewModel.endDate, displayedComponents: .date)
                }
                
                Section(header: Text("Categorías")) {
                    DisclosureGroup("Seleccionar Categorías (\(viewModel.selectedCategories.count))") {
                        ForEach(viewModel.allCategories, id: \.self) { category in
                            HStack {
                                Text(category)
                                Spacer()
                                if viewModel.selectedCategories.contains(category) {
                                    Image(systemName: "checkmark")
                                        .foregroundColor(.blue)
                                }
                            }
                            .contentShape(Rectangle())
                            .onTapGesture {
                                if viewModel.selectedCategories.contains(category) {
                                    viewModel.selectedCategories.remove(category)
                                } else {
                                    viewModel.selectedCategories.insert(category)
                                }
                            }
                        }
                    }
                }
                
                Section(header: Text("Rango de Monto")) {
                    HStack {
                        TextField("Mín", text: $viewModel.minAmount)
                            .keyboardType(.decimalPad)
                        Text("-")
                        TextField("Máx", text: $viewModel.maxAmount)
                            .keyboardType(.decimalPad)
                    }
                }
                
                Section {
                    Button(action: {
                        onApply()
                        isPresented = false
                    }) {
                        Text("Aplicar Filtros")
                            .frame(maxWidth: .infinity, alignment: .center)
                            .foregroundColor(.white)
                    }
                    .listRowBackground(Color(hex: "#5B259F"))
                    
                    Button(action: {
                        viewModel.reset()
                    }) {
                        Text("Restablecer")
                            .frame(maxWidth: .infinity, alignment: .center)
                            .foregroundColor(.red)
                    }
                }
                }
                .navigationTitle("Filtros Avanzados")
                .navigationBarItems(trailing: Button("Cerrar") { isPresented = false })
                .blur(radius: subscriptionViewModel.isPremium ? 0 : 3)
                .disabled(!subscriptionViewModel.isPremium)
                
                
                if !subscriptionViewModel.isPremium {
                    VStack(spacing: 20) {
                        Image(systemName: "crown.fill")
                            .font(.system(size: 60))
                            .foregroundColor(.yellow)
                        
                        Text("Filtros Avanzados")
                            .font(.title2)
                            .fontWeight(.bold)
                        
                        Text("Esta función es exclusiva para usuarios Premium")
                            .font(.body)
                            .foregroundColor(.secondary)
                            .multilineTextAlignment(.center)
                            .padding(.horizontal)
                        
                        Button(action: {
                            showPremiumView = true
                        }) {
                            HStack {
                                Image(systemName: "crown.fill")
                                Text("Obtener Premium")
                                    .fontWeight(.semibold)
                            }
                            .foregroundColor(.white)
                            .padding()
                            .background(
                                LinearGradient(
                                    colors: [Color(hex: "#5B259F"), Color(hex: "#7B3FC9")],
                                    startPoint: .leading,
                                    endPoint: .trailing
                                )
                            )
                            .cornerRadius(12)
                        }
                    }
                    .frame(maxWidth: .infinity, maxHeight: .infinity)
                    .background(Color(.systemBackground).opacity(0.95))
                }
            }
            .task {
                await subscriptionViewModel.fetchSubscription()
                await viewModel.loadCategories()
            }
            .sheet(isPresented: $showPremiumView) {
                PremiumView()
            }
        }
    }
}
