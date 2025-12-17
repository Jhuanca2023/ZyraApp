import SwiftUI

struct CrearMetaView: View {
    @ObservedObject var viewModel: MetasViewModel
    @Environment(\.dismiss) private var dismiss
    
    @State private var nombre = ""
    @State private var montoObjetivo = ""
    @State private var fechaLimite = Date()
    @State private var usarFechaLimite = false
    @State private var showDatePicker = false
    
    var body: some View {
        NavigationStack {
            ScrollView {
                VStack(spacing: 24) {
                    // Header
                    HStack {
                        Button(action: { dismiss() }) {
                            Image(systemName: "chevron.left")
                                .font(.system(size: 20, weight: .semibold))
                                .foregroundColor(.black)
                        }
                        
                        Spacer()
                        
                        Text("Crear Metas de Ahorro")
                            .font(.system(size: 20, weight: .bold))
                            .foregroundColor(.black)
                        
                        Spacer()
                        
                        Image(systemName: "chevron.left")
                            .font(.system(size: 20))
                            .opacity(0)
                    }
                    .padding(.horizontal)
                    .padding(.top, 10)
                    
                    // Progress Circle
                    ZStack {
                        Circle()
                            .stroke(Color.gray.opacity(0.2), lineWidth: 8)
                            .frame(width: 120, height: 120)
                        
                        Circle()
                            .trim(from: 0, to: 0)
                            .stroke(
                                LinearGradient(
                                    colors: [
                                        Color(hex: "#5B259F"),
                                        Color(hex: "#7B3FC9")
                                    ],
                                    startPoint: .topLeading,
                                    endPoint: .bottomTrailing
                                ),
                                style: StrokeStyle(lineWidth: 8, lineCap: .round)
                            )
                            .frame(width: 120, height: 120)
                            .rotationEffect(.degrees(-90))
                        
                        Text("0%")
                            .font(.system(size: 28, weight: .bold))
                            .foregroundColor(.black)
                    }
                    .padding(.vertical, 20)
                    
                    // Form Fields
                    VStack(spacing: 20) {
                        // Nombre de la Meta
                        VStack(alignment: .leading, spacing: 8) {
                            Text("Nombre de la Meta")
                                .font(.system(size: 14, weight: .medium))
                                .foregroundColor(.black)
                            
                            TextField("viaje a la playa", text: $nombre)
                                .font(.system(size: 16))
                                .padding()
                                .background(Color(.systemGray6))
                                .cornerRadius(12)
                        }
                        
                        // Monto Objetivo
                        VStack(alignment: .leading, spacing: 8) {
                            Text("Monto Objetivo")
                                .font(.system(size: 14, weight: .medium))
                                .foregroundColor(.black)
                            
                            TextField("$10,000", text: $montoObjetivo)
                                .font(.system(size: 16))
                                .keyboardType(.decimalPad)
                                .padding()
                                .background(Color(.systemGray6))
                                .cornerRadius(12)
                        }
                        
                        // Fecha Límite
                        VStack(alignment: .leading, spacing: 8) {
                            Text("Fecha Límite")
                                .font(.system(size: 14, weight: .medium))
                                .foregroundColor(.black)
                            
                            Button(action: {
                                showDatePicker.toggle()
                                usarFechaLimite = true
                            }) {
                                HStack {
                                    Text(usarFechaLimite ? formatDate(fechaLimite) : "Seleccionar Fecha")
                                        .font(.system(size: 16))
                                        .foregroundColor(usarFechaLimite ? .black : .gray)
                                    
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
                                    selection: $fechaLimite,
                                    in: Date()...,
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
                    
                    // Buttons
                    VStack(spacing: 12) {
                        Button(action: {
                            // Esta funcionalidad se implementaría en una feature futura
                        }) {
                            Text("Agregar Ahorro Manual")
                                .font(.system(size: 16, weight: .semibold))
                                .foregroundColor(Color(hex: "#5B259F"))
                                .frame(maxWidth: .infinity)
                                .padding(.vertical, 16)
                                .overlay(
                                    RoundedRectangle(cornerRadius: 25)
                                        .stroke(Color(hex: "#5B259F"), lineWidth: 2)
                                )
                        }
                        
                        Button(action: guardarMeta) {
                            if viewModel.isLoading {
                                ProgressView()
                                    .progressViewStyle(CircularProgressViewStyle(tint: .white))
                                    .frame(maxWidth: .infinity)
                                    .padding(.vertical, 16)
                            } else {
                                Text("Guardar Meta")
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
                    }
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
        }
    }
    
    private func guardarMeta() {
        guard let monto = Double(montoObjetivo.replacingOccurrences(of: ",", with: "").replacingOccurrences(of: "$", with: "")) else {
            viewModel.errorMessage = "Monto inválido"
            viewModel.showError = true
            return
        }
        
        Task {
            await viewModel.createMeta(
                nombre: nombre,
                montoObjetivo: monto,
                fechaLimite: usarFechaLimite ? fechaLimite : nil
            )
            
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
}

#Preview {
    CrearMetaView(viewModel: MetasViewModel())
}
