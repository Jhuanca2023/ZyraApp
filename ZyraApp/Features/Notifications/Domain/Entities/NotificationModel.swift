import Foundation


enum NotificationType {
    case ingreso
    case retiro
}

struct NotificationModel: Identifiable {
    let id = UUID()
    let date: String
    let message: String
    let app: String
    let type: NotificationType
}
