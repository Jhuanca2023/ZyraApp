import SwiftUI

struct NotificationSettingsView: View {
    @AppStorage("notificationsEnabled") private var notificationsEnabled = true
    @AppStorage("emailAlertsEnabled") private var emailAlertsEnabled = false
    @AppStorage("promotionsEnabled") private var promotionsEnabled = true
    @Environment(\.dismiss) private var dismiss
    
    var body: some View {
        ZStack {
            Color(.systemGray6).ignoresSafeArea()
            
            VStack(spacing: 0) {
                // Header
                HStack {
                    Button(action: { dismiss() }) {
                        Image(systemName: "arrow.left")
                            .font(.system(size: 20, weight: .semibold))
                            .foregroundColor(.black)
                    }
                    Spacer()
                    Text("Notificaciones")
                        .font(.headline)
                        .foregroundColor(.black)
                    Spacer()
                    // Invisible placeholder for balance
                    Image(systemName: "arrow.left")
                        .font(.system(size: 20, weight: .semibold))
                        .foregroundColor(.clear)
                }
                .padding()
                .background(Color.white)
                
                List {
                    Section {
                        Toggle("Notificaciones Push", isOn: $notificationsEnabled)
                            .tint(Color(hex: "#45197D"))
                        Toggle("Alertas por Correo", isOn: $emailAlertsEnabled)
                            .tint(Color(hex: "#45197D"))
                        Toggle("Promociones y Ofertas", isOn: $promotionsEnabled)
                            .tint(Color(hex: "#45197D"))
                    } header: {
                        Text("Preferencias")
                    } footer: {
                        Text("Personaliza como quieres recibir alertas de la aplicación.")
                    }
                }
                .scrollContentBackground(.hidden)
            }
        }
        .navigationBarHidden(true)
    }
}
