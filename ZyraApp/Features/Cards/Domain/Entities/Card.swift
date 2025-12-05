import Foundation

struct Card: Identifiable, Codable {
    let id: String
    let userId: String
    let name: String
    let bank: String
    let accountNumber: String
    let status: String
    let validFrom: String
    let validUntil: String
    let type: String
    
    init(
        id: String = UUID().uuidString,
        userId: String,
        name: String,
        bank: String,
        accountNumber: String,
        status: String = "Active",
        validFrom: String,
        validUntil: String,
        type: String = "VISA"
    ) {
        self.id = id
        self.userId = userId
        self.name = name
        self.bank = bank
        self.accountNumber = accountNumber
        self.status = status
        self.validFrom = validFrom
        self.validUntil = validUntil
        self.type = type
    }
    
    var maskedAccountNumber: String {
        let suffix = accountNumber.suffix(4)
        return ".... .... .... \(suffix)"
    }
}
