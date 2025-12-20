import Foundation
import FirebaseFirestore

struct Card: Identifiable, Codable {
    @DocumentID var id: String?
    var cardName: String
    var cardNumber: String
    var cardHolderName: String
    var expiryDate: String
    var cvv: String
    var balance: Double
    var createdAt: Date
    var userId: String
    var isConnected: Bool = true
    
    var maskedCardNumber: String {
        let lastFour = String(cardNumber.suffix(4))
        return "•••• •••• •••• \(lastFour)"
    }
    
    var formattedCardNumber: String {
        let cleaned = cardNumber.replacingOccurrences(of: " ", with: "")
        var formatted = ""
        for (index, character) in cleaned.enumerated() {
            if index > 0 && index % 4 == 0 {
                formatted += " "
            }
            formatted.append(character)
        }
        return formatted
    }
    
    var formattedBalance: String {
        return String(format: "$%.2f", balance)
    }
    
    init(
        id: String? = nil,
        cardName: String,
        cardNumber: String,
        cardHolderName: String,
        expiryDate: String,
        cvv: String,
        balance: Double = 0.00,
        createdAt: Date = Date(),
        userId: String,
        isConnected: Bool = true
    ) {
        self.id = id
        self.cardName = cardName
        self.cardNumber = cardNumber
        self.cardHolderName = cardHolderName
        self.expiryDate = expiryDate
        self.cvv = cvv
        self.balance = balance
        self.createdAt = createdAt
        self.userId = userId
        self.isConnected = isConnected
    }
}
