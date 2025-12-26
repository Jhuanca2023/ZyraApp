import SwiftUI

struct AddCardFormView: View {
    @Environment(\.dismiss) var dismiss
    @EnvironmentObject var tabBarManager: TabBarManager
    @StateObject private var viewModel = CardsViewModel()
    
    @State private var cardName = ""
    @State private var cardNumber = ""
    @State private var cardHolderName = ""
    @State private var expiryDate = ""
    @State private var cvv = ""
    @State private var isCVVFocused = false
    @State private var showSuccessAlert = false
    @State private var showPremiumView = false
    @FocusState private var focusedField: Field?
    
    enum Field {
        case cardName, cardNumber, cardHolder, expiry, cvv
    }
    
    var body: some View {
        ScrollView {
            VStack(spacing: 30) {
                HStack {
                    BackButton(action: {
                        dismiss()
                    })
                    
                    Spacer()
                }
                .padding(.horizontal)
                .padding(.top, 10)
                
                CreditCardView(
                    cardNumber: cardNumber,
                    cardHolderName: cardHolderName,
                    expiryDate: expiryDate,
                    cvv: cvv,
                    showBack: isCVVFocused
                )
                .padding(.horizontal, 40)
                .padding(.vertical, 20)
                
                VStack(spacing: 16) {
                    CustomTextField(
                        placeholder: "Nombre de la tarjeta",
                        text: $cardName
                    )
                    .focused($focusedField, equals: .cardName)
                    .submitLabel(.next)
                    .onSubmit {
                        focusedField = .cardNumber
                    }
                    
                    CustomTextField(
                        placeholder: "Numero de tarjeta",
                        text: $cardNumber
                    )
                    .keyboardType(.numberPad)
                    .focused($focusedField, equals: .cardNumber)
                    .onChange(of: cardNumber) { _, newValue in
                        let filtered = newValue.filter { $0.isNumber }
                        if filtered.count > 16 {
                            cardNumber = String(filtered.prefix(16))
                        } else {
                            cardNumber = filtered
                        }
                    }
                    
                    CustomTextField(
                        placeholder: "Titular",
                        text: $cardHolderName
                    )
                    .focused($focusedField, equals: .cardHolder)
                    .submitLabel(.next)
                    .textInputAutocapitalization(.words)
                    .onSubmit {
                        focusedField = .expiry
                    }
                    
                    HStack(spacing: 16) {
                        CustomTextField(
                            placeholder: "MM/YY",
                            text: $expiryDate
                        )
                        .keyboardType(.numberPad)
                        .focused($focusedField, equals: .expiry)
                        .onChange(of: expiryDate) { _, newValue in
                            let filtered = newValue.filter { $0.isNumber }
                            if filtered.count > 4 {
                                expiryDate = formatExpiryDate(String(filtered.prefix(4)))
                            } else {
                                expiryDate = formatExpiryDate(filtered)
                            }
                        }
                        
                        CustomTextField(
                            placeholder: "CVV",
                            text: $cvv
                        )
                        .keyboardType(.numberPad)
                        .focused($focusedField, equals: .cvv)
                        .onChange(of: cvv) { _, newValue in
                            let filtered = newValue.filter { $0.isNumber }
                            if filtered.count > 3 {
                                cvv = String(filtered.prefix(3))
                            } else {
                                cvv = filtered
                            }
                        }
                        .onChange(of: focusedField) { _, focused in
                            withAnimation {
                                isCVVFocused = (focused == .cvv)
                            }
                        }
                    }
                }
                .padding(.horizontal, 40)
                
                Button(action: {
                    Task {
                        let success = await viewModel.addCard(
                            cardName: cardName,
                            cardNumber: cardNumber,
                            cardHolderName: cardHolderName,
                            expiryDate: expiryDate,
                            cvv: cvv
                        )
                        
                        if success {
                            showSuccessAlert = true
                            DispatchQueue.main.asyncAfter(deadline: .now() + 1.5) {
                                dismiss()
                            }
                        }
                    }
                }) {
                    if viewModel.isLoading {
                        ProgressView()
                            .tint(.white)
                    } else {
                        Text("Agregar Tarjeta")
                            .font(.system(size: 18, weight: .semibold))
                            .foregroundColor(.white)
                    }
                }
                .frame(maxWidth: .infinity)
                .frame(height: 56)
                .background(
                    isFormValid ?
                    LinearGradient(
                        colors: [
                            Color(hex: "#5B259F"),
                            Color(hex: "#7B3FBF")
                        ],
                        startPoint: .leading,
                        endPoint: .trailing
                    ) :
                    LinearGradient(
                        colors: [Color.gray.opacity(0.5)],
                        startPoint: .leading,
                        endPoint: .trailing
                    )
                )
                .cornerRadius(28)
                .padding(.horizontal, 40)
                .padding(.top, 20)
                .disabled(!isFormValid || viewModel.isLoading || !viewModel.canAddMoreCards)
                
                Spacer()
            }
            .padding(.bottom, 40)
        }
        .background(Color(.systemGray6))
        .navigationBarHidden(true)
        .toolbar(.hidden, for: .tabBar)
        .onAppear {
            tabBarManager.hide()
            Task {
                await viewModel.fetchCards()
            }
        }
        .alert("Tarjeta agregada exitosamente", isPresented: $showSuccessAlert) {
            Button("OK", role: .cancel) { }
        }
        .alert("Error", isPresented: $viewModel.showError) {
            Button("OK", role: .cancel) { }
        } message: {
            Text(viewModel.errorMessage ?? "Error desconocido")
        }
        .sheet(isPresented: $viewModel.showPremiumRequired) {
            PremiumView()
        }
        .alert("Límite de tarjetas alcanzado", isPresented: $viewModel.cardLimitReached) {
            Button("Ver Premium", role: .none) {
                showPremiumView = true
            }
            Button("Cancelar", role: .cancel) { }
        } message: {
            Text("Has alcanzado el límite de 3 tarjetas del plan gratuito. Actualiza a Premium para crear tarjetas ilimitadas.")
        }
    }
    
    private var isFormValid: Bool {
        !cardName.isEmpty &&
        cardNumber.count == 16 &&
        !cardHolderName.isEmpty &&
        expiryDate.count == 5 &&
        cvv.count == 3
    }
    
    private func formatExpiryDate(_ input: String) -> String {
        if input.count <= 2 {
            return input
        } else {
            let month = String(input.prefix(2))
            let year = String(input.dropFirst(2))
            return "\(month)/\(year)"
        }
    }
}

struct CustomTextField: View {
    let placeholder: String
    @Binding var text: String
    
    var body: some View {
        TextField(placeholder, text: $text)
            .font(.system(size: 16))
            .padding()
            .background(Color.white)
            .cornerRadius(12)
            .overlay(
                RoundedRectangle(cornerRadius: 12)
                    .stroke(Color.gray.opacity(0.2), lineWidth: 1)
            )
    }
}

#Preview {
    AddCardFormView()
}
