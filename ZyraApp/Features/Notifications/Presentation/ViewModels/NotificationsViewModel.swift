import SwiftUI

class NotificationsViewModel: ObservableObject {
    
    @Published var notifications: [NotificationModel] = [
        NotificationModel(
            date: "29 June 2021, 7.14 P.M.",
            message: "¡Recibiste 1000 soles de Jhon Wilson Rodriguez!",
            app: "PayDebit",
            type: .ingreso
        ),
        NotificationModel(
            date: "28 June 2021, 5.00 P.M.",
            message: "Pagaste S/ 150.00 a Netflix",
            app: "PayDebit",
            type: .retiro
        )
    ]
}
