import SwiftUI

struct AgregarAporteView: View {
    var metaPreseleccionada: Meta?
    @ObservedObject var viewModel: MetasViewModel
    
    @Environment(\.dismiss) private var dismiss
    
    @State private var selectedMetaId: String?
    @State private var selectedCardId: String?
    @State private var montoAporte = ""
    @State private var fechaAporte = Date()
    @State private var showDatePicker = false
    
    init(viewModel: MetasViewModel, metaPreseleccionada: Meta? = nil) {
        self.viewModel = viewModel
        self.metaPreseleccionada = metaPreseleccionada
        _selectedMetaId = State(initialValue: metaPreseleccionada?.id)
    }
    
    var body: some View {
        NavigationStack {
            ScrollView {
                VStack(spacing: 24) {
                  
                    HStack {
                        Button(action: { dismiss() }) {
                            Image(systemName: "chevron.left")
                                .font(.system(size: 20, weight: .semibold))
                                .foregroundColor(.black)
                        }
                        
                        Spacer()
                        
                        Text("Agregar Aporte")
                            .font(.system(size: 20, weight: .bold))
                            .foregroundColor(.black)
                        
                        Spacer()
                        
                        Image(systemName: "chevron.left")
                            .font(.system(size: 20))
                            .opacity(0)
                    }
                    .padding(.horizontal)
                    .padding(.top, 10)
                    
                    
                    VStack(spacing: 20) {
                        
                        VStack(alignment: .leading, spacing: 8) {
                            Text("Seleccionar Meta")
                                .font(.system(size: 14, weight: .medium))
                                .foregroundColor(.black)
                            
                            Menu {
                                ForEach(viewModel.metasEnProgreso) { meta in
                                    Button(action: {
                                        selectedMetaId = meta.id
                                    }) {
                                        Text(meta.nombre)
                                    }
                                }
                            } label: {
                                HStack {
                                    Text(selectedMeta?.nombre ?? (viewModel.metasEnProgreso.isEmpty ? "No hay metas" : "Seleccionar meta"))
                                        .font(.system(size: 16))
                                        .foregroundColor(selectedMetaId != nil ? .black : .gray)
                                    
                                    Spacer()
                                    
                                    Image(systemName: "chevron.down")
                                        .font(.system(size: 14))
                                        .foregroundColor(.gray)
                                }
                                .padding()
                                .background(Color(.systemGray6))
                                .cornerRadius(12)
                            }
                        }
                        
                        
                        VStack(alignment: .leading, spacing: 8) {
                            Text("Cobrar de Tarjeta / Cuenta")
                                .font(.system(size: 14, weight: .medium))
                                .foregroundColor(.black)
                            
                            Menu {
                                ForEach(viewModel.cards) { card in
                                    Button(action: {
                                        selectedCardId = card.id
                                    }) {
                                        HStack {
                                            Text(card.cardName)
                                            Spacer()
                                            Text("($\(formatNumber(card.balance)))")
                                        }
                                    }
                                }
                            } label: {
                                HStack {
                                    if let card = selectedCard {
                                        Text("\(card.cardName) ($\(formatNumber(card.balance)))")
                                            .font(.system(size: 16))
                                            .foregroundColor(.black)
                                    } else {
                                        Text(viewModel.cards.isEmpty ? "No hay tarjetas disponibles" : "Seleccionar tarjeta")
                                            .font(.system(size: 16))
                                            .foregroundColor(.gray)
                                    }
                                    
                                    Spacer()
                                    
                                    Image(systemName: "chevron.down")
                                        .font(.system(size: 14))
                                        .foregroundColor(.gray)
                                }
                                .padding()
                                .background(Color(.systemGray6))
                                .cornerRadius(12)
                            }
                        }
                        
                       
                        VStack(alignment: .leading, spacing: 8) {
                            HStack {
                                Text("Monto del Aporte")
                                    .font(.system(size: 14, weight: .medium))
                                    .foregroundColor(.black)
                                
                                Spacer()
                                
                                if let meta = selectedMeta {
                                    let falta = meta.montoObjetivo - meta.montoActual
                                    if falta > 0 {
                                        Text("Falta: $\(formatNumber(falta))")
                                            .font(.system(size: 12))
                                            .foregroundColor(Color(hex: "#5B259F"))
                                    }
                                }
                            }
                            
                            TextField("$0.00", text: $montoAporte)
                                .font(.system(size: 16))
                                .keyboardType(.decimalPad)
                                .padding()
                                .background(Color(.systemGray6))
                                .cornerRadius(12)
                        }
                        
                    
                        VStack(alignment: .leading, spacing: 8) {
                            Text("Fecha de Aporte")
                                .font(.system(size: 14, weight: .medium))
                                .foregroundColor(.black)
                            
                            Button(action: {
                                showDatePicker.toggle()
                            }) {
                                HStack {
                                    Text(formatDate(fechaAporte))
                                        .font(.system(size: 16))
                                        .foregroundColor(.black)
                                    
                                    Spacer()
                                    
                                    Image(systemName: "calendar")
                                        .foregroundColor(.gray)
                                }
                                .padding()
                                .background(Color(.systemGray6))
                                .cornerRadius(12)
                            }
                            
                            if showDatePicker {
                                DatePicker(
                                    "",
                                    selection: $fechaAporte,
                                    in: ...Date(),
                                    displayedComponents: .date
                                )
                                .datePickerStyle(.graphical)
                                .padding()
                                .background(Color.white)
                                .cornerRadius(12)
                            }
                        }
                    }
                    .padding(.horizontal)
                    .padding(.top, 20)
                    
                   
                    Button(action: agregarAporte) {
                        if viewModel.isLoading {
                            ProgressView()
                                .progressViewStyle(CircularProgressViewStyle(tint: .white))
                                .frame(maxWidth: .infinity)
                                .padding(.vertical, 16)
                        } else {
                            Text("Agregar Aporte")
                                .font(.system(size: 16, weight: .semibold))
                                .foregroundColor(.white)
                                .frame(maxWidth: .infinity)
                                .padding(.vertical, 16)
                        }
                    }
                    .background(
                        LinearGradient(
                            colors: [
                                Color(hex: "#5B259F"),
                                Color(hex: "#7B3FC9")
                            ],
                            startPoint: .leading,
                            endPoint: .trailing
                        )
                    )
                    .cornerRadius(25)
                    .disabled(viewModel.isLoading)
                    .padding(.horizontal)
                    .padding(.top, 20)
                }
                .padding(.bottom, 30)
            }
            .background(Color.white)
            .navigationBarHidden(true)
            .alert("Error", isPresented: $viewModel.showError) {
                Button("OK", role: .cancel) { }
            } message: {
                Text(viewModel.errorMessage)
            }
            .onAppear {
                viewModel.fetchCards()
                
               
                if selectedMetaId == nil, let firstMeta = viewModel.metasEnProgreso.first {
                    selectedMetaId = firstMeta.id
                }
            }
        }
    }
    
    private var selectedMeta: Meta? {
        guard let id = selectedMetaId else { return nil }
        return viewModel.metas.first(where: { $0.id == id })
    }
    
    private var selectedCard: Card? {
        guard let id = selectedCardId else { return nil }
        return viewModel.cards.first(where: { $0.id == id })
    }
    
    private func agregarAporte() {
        guard let metaId = selectedMetaId else {
            viewModel.errorMessage = "Selecciona una meta"
            viewModel.showError = true
            return
        }
        
        guard let cardId = selectedCardId else {
            viewModel.errorMessage = "Debes seleccionar una tarjeta para el aporte"
            viewModel.showError = true
            return
        }
        
        guard let monto = Double(montoAporte.replacingOccurrences(of: ",", with: "").replacingOccurrences(of: "$", with: "")) else {
            viewModel.errorMessage = "Monto inválido"
            viewModel.showError = true
            return
        }

        guard monto > 0 else {
            viewModel.errorMessage = "El monto debe ser mayor a 0"
            viewModel.showError = true
            return
        }

        guard let meta = selectedMeta else {
            viewModel.errorMessage = "Meta no encontrada"
            viewModel.showError = true
            return
        }

        let montoRestante = meta.montoObjetivo - meta.montoActual
        guard montoRestante > 0 else {
            viewModel.errorMessage = "Esta meta ya está completa"
            viewModel.showError = true
            return
        }

        guard monto <= montoRestante else {
            viewModel.errorMessage = "El aporte no puede ser mayor al monto restante: \(formatNumber(montoRestante))"
            viewModel.showError = true
            return
        }
        
        Task {
            await viewModel.agregarAporte(metaId: metaId, monto: monto, cardId: cardId)
            
            if !viewModel.showError {
                dismiss()
            }
        }
    }
    
    private func formatDate(_ date: Date) -> String {
        let formatter = DateFormatter()
        formatter.dateFormat = "d 'de' MMMM, yyyy"
        formatter.locale = Locale(identifier: "es_ES")
        return formatter.string(from: date)
    }
    
    private func formatNumber(_ number: Double) -> String {
        let formatter = NumberFormatter()
        formatter.numberStyle = .decimal
        formatter.maximumFractionDigits = 0
        return formatter.string(from: NSNumber(value: number)) ?? "0"
    }
}

#Preview {
    AgregarAporteView(viewModel: MetasViewModel())
}
