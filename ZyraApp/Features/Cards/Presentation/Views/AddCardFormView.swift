import SwiftUI
import Combine
import FirebaseAuth

struct AddCardFormView: View {
    @Environment(\.dismiss) var dismiss
    @EnvironmentObject var tabBarManager: TabBarManager
    
    
    @State private var cardName = ""
    @State private var cardNumber = ""
    @State private var expiryDate = ""
    @State private var cvv = ""
    @State private var isLoading = false
    @State private var errorMessage: String?
    
    
    @FocusState private var focusedField: Field?
    
    enum Field {
        case name, number, expiry, cvv
    }
    
    private let repository = CardsRepository()
    
    
    func formatCardNumber(_ number: String) -> String {
        let clean = number.components(separatedBy: CharacterSet.decimalDigits.inverted).joined()
        let truncated = String(clean.prefix(16))
        
        var formatted = ""
        for (index, char) in truncated.enumerated() {
            if index > 0 && index % 4 == 0 {
                formatted += " "
            }
            formatted.append(char)
        }
        return formatted
    }
    
    func formatExpiryDate(_ date: String) -> String {
        let clean = date.components(separatedBy: CharacterSet.decimalDigits.inverted).joined()
        let truncated = String(clean.prefix(4))
        
        if truncated.count > 2 {
            let index = truncated.index(truncated.startIndex, offsetBy: 2)
            return "\(truncated[..<index])/\(truncated[index...])"
        }
        return truncated
    }
    
    var isFlipped: Bool {
        focusedField == .cvv || focusedField == .expiry
    }
    
    func saveCard() {
        guard let userId = Auth.auth().currentUser?.uid else { return }
        
        isLoading = true
        
       
        let newCard = CardModel(
            userId: userId,
            number: cardNumber.replacingOccurrences(of: " ", with: ""),
            holderName: cardName,
            expiryDate: expiryDate,
            cvv: cvv,
            balance: 0.0,
            theme: "Purple", 
            isDefault: false
        )
        
        Task {
            do {
                try await repository.addCard(newCard)
                await MainActor.run {
                    isLoading = false
                    dismiss()
                }
            } catch {
                await MainActor.run {
                    self.errorMessage = error.localizedDescription
                    self.isLoading = false
                }
            }
        }
    }
    
    var body: some View {
        VStack(spacing: 16) {
            
            HStack {
                BackButton(action: {
                    dismiss()
                })
                Spacer()
                Text("Agregar tarjeta")
                    .font(.system(size: 20, weight: .bold))
                    .foregroundColor(Color(hex: "#1F1F39"))
                Spacer()
                Color.clear.frame(width: 40, height: 40)
            }
            .padding(.horizontal)
            .padding(.top, 10)
            
            
            ZStack {
                
                CardFrontView(cardNumber: cardNumber, cardName: cardName, expiryDate: expiryDate)
                    .opacity(isFlipped ? 0 : 1)
                    
                
                CardBackView(cvv: cvv, expiryDate: expiryDate)
                    .scaleEffect(x: -1, y: 1)
                    .opacity(isFlipped ? 1 : 0)
            }
            .rotation3DEffect(
                .degrees(isFlipped ? 180 : 0),
                axis: (x: 0, y: 1, z: 0),
                perspective: 0.8
            )
            .animation(.easeInOut(duration: 0.6), value: isFlipped)
            .frame(height: 200)
            .padding(.horizontal)
            .padding(.top, 10)
            
            if let error = errorMessage {
                Text(error)
                    .foregroundColor(.red)
                    .font(.caption)
            }
            
           
            ScrollView {
                VStack(spacing: 20) {
                    
                    VStack(alignment: .leading, spacing: 5) {
                        Text("Nombre del titular")
                            .font(.caption)
                            .foregroundColor(.gray)
                        TextField("Ej. DAMII DEV", text: $cardName)
                            .focused($focusedField, equals: .name)
                            .padding()
                            .background(Color(.systemGray6))
                            .cornerRadius(12)
                    }
                    
                  
                    VStack(alignment: .leading, spacing: 5) {
                        Text("Número de tarjeta")
                            .font(.caption)
                            .foregroundColor(.gray)
                        TextField("0000 0000 0000 0000", text: $cardNumber)
                            .focused($focusedField, equals: .number)
                            .keyboardType(.numberPad)
                            .padding()
                            .background(Color(.systemGray6))
                            .cornerRadius(12)
                            .onChange(of: cardNumber) { newValue in
                                cardNumber = formatCardNumber(newValue)
                            }
                    }
                    
                    HStack(spacing: 15) {
                        VStack(alignment: .leading, spacing: 5) {
                            Text("Vencimiento")
                                .font(.caption)
                                .foregroundColor(.gray)
                            TextField("MM/YY", text: $expiryDate)
                                .focused($focusedField, equals: .expiry)
                                .keyboardType(.numberPad)
                                .padding()
                                .background(Color(.systemGray6))
                                .cornerRadius(12)
                                .onChange(of: expiryDate) { newValue in
                                    expiryDate = formatExpiryDate(newValue)
                                }
                        }
                        
                        VStack(alignment: .leading, spacing: 5) {
                            Text("CVV")
                                .font(.caption)
                                .foregroundColor(.gray)
                            TextField("123", text: $cvv)
                                .focused($focusedField, equals: .cvv)
                                .keyboardType(.numberPad)
                                .padding()
                                .background(Color(.systemGray6))
                                .cornerRadius(12)
                                .onChange(of: cvv) { newValue in
                                    if newValue.count > 3 {
                                        cvv = String(newValue.prefix(3))
                                    }
                                }
                        }
                    }
                }
                .padding(.horizontal)
                .padding(.top, 10)
            }
            .safeAreaInset(edge: .bottom) {
                Button(action: {
                    saveCard()
                }) {
                    HStack {
                        if isLoading {
                            ProgressView().tint(.white)
                        } else {
                            Text("Agregar Tarjeta")
                                .font(.system(size: 16, weight: .bold))
                                .foregroundColor(.white)
                        }
                    }
                    .frame(maxWidth: .infinity)
                    .padding()
                    .background(Color(hex: "#5B259F"))
                    .cornerRadius(16)
                }
                .padding(.horizontal)
                .padding(.bottom, 10)
                .padding(.top, 10)
                .background(Color.white.opacity(0.95))
                .disabled(isLoading)
                .opacity(isLoading ? 0.7 : 1.0)
            }
        }
        .toolbar(.hidden, for: .navigationBar)
        .onAppear {
            tabBarManager.hide()
        }
    }
}


struct CardFrontView: View {
    let cardNumber: String
    let cardName: String
    let expiryDate: String
    
    var body: some View {
        ZStack(alignment: .leading) {
            RoundedRectangle(cornerRadius: 20)
                .fill(
                    LinearGradient(
                        colors: [Color(hex: "#5B259F"), Color(hex: "#2F1155")],
                        startPoint: .topLeading,
                        endPoint: .bottomTrailing
                    )
                )
                .shadow(color: Color(hex: "#5B259F").opacity(0.4), radius: 10, x: 0, y: 5)
            
            VStack(alignment: .leading) {
                HStack {
                    Text("VISA")
                        .font(.system(size: 24, weight: .bold, design: .serif))
                        .italic()
                        .foregroundColor(.white)
                    
                    Spacer()
                    
                    Image(systemName: "wave.3.right")
                        .foregroundColor(.white.opacity(0.6))
                        .font(.system(size: 24))
                }
                
                Spacer()
                
                // Chip
                RoundedRectangle(cornerRadius: 6)
                    .fill(Color(hex: "#FFD700"))
                    .frame(width: 45, height: 35)
                    .overlay(
                        RoundedRectangle(cornerRadius: 6)
                            .stroke(Color.black.opacity(0.1), lineWidth: 1)
                    )
                    .padding(.bottom, 10)
                
                Text(cardNumber.isEmpty ? "•••• •••• •••• ••••" : cardNumber)
                    .font(.system(size: 22, weight: .bold, design: .monospaced))
                    .foregroundColor(.white)
                    .shadow(radius: 1)
                
                HStack {
                    VStack(alignment: .leading) {
                        Text("Titular")
                            .font(.caption2)
                            .foregroundColor(.white.opacity(0.7))
                        Text(cardName.isEmpty ? "NOMBRE TITULAR" : cardName.uppercased())
                            .font(.system(size: 14, weight: .bold))
                            .foregroundColor(.white)
                    }
                    
                    Spacer()
                    
                    VStack(alignment: .leading) {
                        Text("Valido Hasta")
                            .font(.caption2)
                            .foregroundColor(.white.opacity(0.7))
                        Text(expiryDate.isEmpty ? "MM/YY" : expiryDate)
                            .font(.system(size: 14, weight: .bold))
                            .foregroundColor(.white)
                    }
                }
                .padding(.top, 10)
            }
            .padding(25)
        }
    }
}

struct CardBackView: View {
    let cvv: String
    let expiryDate: String
    
    var body: some View {
        ZStack {
            RoundedRectangle(cornerRadius: 20)
                .fill(
                    LinearGradient(
                        colors: [Color(hex: "#2F1155"), Color(hex: "#5B259F")],
                        startPoint: .topLeading,
                        endPoint: .bottomTrailing
                    )
                )
                .shadow(color: Color(hex: "#5B259F").opacity(0.4), radius: 10, x: 0, y: 5)
            
            VStack(spacing: 0) {
                
                Rectangle()
                    .fill(Color.black)
                    .frame(height: 50)
                    .padding(.top, 30)
                
                Spacer()
                
                HStack {
                    Spacer()
                    
                    VStack(alignment: .trailing, spacing: 5) {
                        Text("CVV/CVC")
                            .font(.caption2)
                            .foregroundColor(.white.opacity(0.7))
                            .padding(.trailing, 5)
                        
                        ZStack(alignment: .trailing) {
                            RoundedRectangle(cornerRadius: 4)
                                .fill(Color.white)
                                .frame(width: 60, height: 30)
                            
                            Text(cvv.isEmpty ? "•••" : cvv)
                                .font(.system(size: 14, weight: .bold, design: .monospaced))
                                .foregroundColor(.black)
                                .padding(.trailing, 10)
                        }
                    }
                }
                .padding(.horizontal, 25)
                
                Spacer()
                
                Text("**Authorized Signature** - not valid unless signed")
                    .font(.caption2)
                    .foregroundColor(.white.opacity(0.6))
                    .padding(.bottom, 20)
            }
        }
    }
}

#Preview {
    AddCardFormView()
        .environmentObject(TabBarManager())
}
