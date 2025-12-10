import Foundation
import SwiftUI
import FirebaseFirestore

struct CardModel: Identifiable, Codable {
    var id: String
    let userId: String
    let number: String
    let holderName: String
    let expiryDate: String
    let cvv: String
    let balance: Double
    let theme: String // "Purple", "Gold", "Black", etc.
    let isDefault: Bool
    let createdAt: Date
    
    init(id: String = UUID().uuidString,
         userId: String,
         number: String,
         holderName: String,
         expiryDate: String,
         cvv: String,
         balance: Double = 0.0,
         theme: String = "Purple",
         isDefault: Bool = false,
         createdAt: Date = Date()) {
        self.id = id
        self.userId = userId
        self.number = number
        self.holderName = holderName
        self.expiryDate = expiryDate
        self.cvv = cvv
        self.balance = balance
        self.theme = theme
        self.isDefault = isDefault
        self.createdAt = createdAt
    }
    
    // Helper para mostrar solo los últimos 4 dígitos
    var lastFourDigits: String {
        String(number.suffix(4))
    }
    
    // Helper para obtener el Color basado en el tema
    var colorValue: Color {
        switch theme {
        case "Gold": return Color(hex: "#FFD700")
        case "Black": return Color(hex: "#1A1A1A")
        case "Blue": return Color(hex: "#4368C7")
        default: return Color(hex: "#5B259F") // Purple default
        }
    }
    
    func toDictionary() -> [String: Any] {
        return [
            "id": id,
            "userId": userId,
            "number": number, // En producción esto debería estar encriptado
            "holderName": holderName,
            "expiryDate": expiryDate,
            "cvv": cvv,
            "balance": balance,
            "theme": theme,
            "isDefault": isDefault,
            "createdAt": createdAt
        ]
    }
    
    static func fromDictionary(_ dict: [String: Any], id: String) -> CardModel? {
        guard let userId = dict["userId"] as? String,
              let number = dict["number"] as? String,
              let holderName = dict["holderName"] as? String,
              let expiryDate = dict["expiryDate"] as? String,
              let cvv = dict["cvv"] as? String else {
            return nil
        }
        
        let balance = dict["balance"] as? Double ?? 0.0
        let theme = dict["theme"] as? String ?? "Purple"
        let isDefault = dict["isDefault"] as? Bool ?? false
        
        // Manejo seguro de fechas (Timestamp vs Date)
        let createdAt: Date
        if let timestamp = dict["createdAt"] as? Timestamp {
            createdAt = timestamp.dateValue()
        } else if let date = dict["createdAt"] as? Date {
            createdAt = date
        } else {
            createdAt = Date()
        }
        
        return CardModel(
            id: id,
            userId: userId,
            number: number,
            holderName: holderName,
            expiryDate: expiryDate,
            cvv: cvv,
            balance: balance,
            theme: theme,
            isDefault: isDefault,
            createdAt: createdAt
        )
    }
}
