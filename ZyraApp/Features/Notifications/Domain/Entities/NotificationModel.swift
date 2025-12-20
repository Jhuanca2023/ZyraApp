import Foundation
import FirebaseFirestore

enum NotificationType: String, Codable {
    case ingreso
    case retiro
    case suscripcion
    case exportacion
    case meta
}

struct NotificationModel: Identifiable, Codable {
    @DocumentID var id: String?
    let date: Date
    let message: String
    let app: String
    let type: NotificationType
    let amount: Double?
    let category: String?
    
    var formattedDate: String {
        let formatter = DateFormatter()
        formatter.dateFormat = "dd MMMM yyyy, h:mm a"
        formatter.locale = Locale(identifier: "es_ES")
        return formatter.string(from: date)
    }
}
