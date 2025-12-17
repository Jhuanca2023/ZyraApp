import SwiftUI

struct AdvancedFiltersView: View {
    @ObservedObject var viewModel: AdvancedFiltersViewModel
    @Binding var isPresented: Bool
    var onApply: () -> Void
    
    var body: some View {
        NavigationView {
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
            .navigationTitle("Filtros")
            .navigationBarItems(trailing: Button("Cerrar") { isPresented = false })
        }
    }
}
