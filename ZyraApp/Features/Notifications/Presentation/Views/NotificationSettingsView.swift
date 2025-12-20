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
            
                HStack {
                    BackButton(action: {
                        dismiss()
                    })
                    
                    Spacer()
                    
                    Text("Notificaciones")
                        .font(.system(size: 20, weight: .bold))
                        .foregroundColor(.black)
                    
                    Spacer()
                    
                    Color.clear.frame(width: 36, height: 36)
                }
                .padding(.horizontal, 20)
                .padding(.top, 20)
                .padding(.bottom, 20)
                
                ScrollView(showsIndicators: false) {
                    VStack(spacing: 24) {
                        
                        Text("Personaliza como quieres recibir alertas de la aplicación.")
                            .font(.system(size: 14))
                            .foregroundColor(.gray)
                            .multilineTextAlignment(.center)
                            .padding(.horizontal, 40)
                            .padding(.top, 10)
                        
                      
                        VStack(spacing: 0) {
                          
                            Toggle(isOn: $notificationsEnabled) {
                                HStack(spacing: 12) {
                                    Image(systemName: "bell.fill")
                                        .font(.system(size: 18))
                                        .foregroundColor(Color(hex: "#45197D"))
                                        .frame(width: 24)
                                    
                                    VStack(alignment: .leading, spacing: 4) {
                                        Text("Notificaciones Push")
                                            .font(.system(size: 16, weight: .medium))
                                            .foregroundColor(.black)
                                        Text("Recibe alertas en tiempo real")
                                            .font(.system(size: 13))
                                            .foregroundColor(.gray)
                                    }
                                }
                            }
                            .tint(Color(hex: "#45197D"))
                            .padding()
                            .background(Color.white)
                            
                            Divider()
                                .padding(.leading, 56)
                            
                            
                            Toggle(isOn: $emailAlertsEnabled) {
                                HStack(spacing: 12) {
                                    Image(systemName: "envelope.fill")
                                        .font(.system(size: 18))
                                        .foregroundColor(Color(hex: "#45197D"))
                                        .frame(width: 24)
                                    
                                    VStack(alignment: .leading, spacing: 4) {
                                        Text("Alertas por Correo")
                                            .font(.system(size: 16, weight: .medium))
                                            .foregroundColor(.black)
                                        Text("Recibe resúmenes por email")
                                            .font(.system(size: 13))
                                            .foregroundColor(.gray)
                                    }
                                }
                            }
                            .tint(Color(hex: "#45197D"))
                            .padding()
                            .background(Color.white)
                            
                            Divider()
                                .padding(.leading, 56)
                            
                           
                            Toggle(isOn: $promotionsEnabled) {
                                HStack(spacing: 12) {
                                    Image(systemName: "gift.fill")
                                        .font(.system(size: 18))
                                        .foregroundColor(Color(hex: "#45197D"))
                                        .frame(width: 24)
                                    
                                    VStack(alignment: .leading, spacing: 4) {
                                        Text("Promociones y Ofertas")
                                            .font(.system(size: 16, weight: .medium))
                                            .foregroundColor(.black)
                                        Text("Entérate de novedades y descuentos")
                                            .font(.system(size: 13))
                                            .foregroundColor(.gray)
                                    }
                                }
                            }
                            .tint(Color(hex: "#45197D"))
                            .padding()
                            .background(Color.white)
                        }
                        .cornerRadius(12)
                        .shadow(color: Color.black.opacity(0.03), radius: 5, x: 0, y: 2)
                        .padding(.horizontal, 20)
                    }
                    .padding(.bottom, 40)
                }
            }
        }
        .navigationBarHidden(true)
    }
}

#Preview {
    NotificationSettingsView()
}
