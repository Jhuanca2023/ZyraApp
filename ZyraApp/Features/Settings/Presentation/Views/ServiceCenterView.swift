import SwiftUI

struct ServiceCenterView: View {
    @Environment(\.dismiss) private var dismiss
    @State private var expandedFaqId: Int? = nil
    
    let faqs = [
        FAQ(id: 1, question: "¿Cómo funciona Zyra?", answer: "Zyra es una plataforma de gestión financiera que te permite conectar tus cuentas bancarias, crear tarjetas virtuales y analizar tus gastos de forma inteligente."),
        FAQ(id: 2, question: "¿Es seguro conectar mis bancos?", answer: "Sí, utilizamos integraciones seguras como Fintoc para garantizar que tus credenciales nunca sean almacenadas por nosotros. Tus datos están cifrados."),
        FAQ(id: 3, question: "¿Cómo creo una tarjeta virtual?", answer: "Ve a la sección de 'Tarjetas' en el menú principal y pulsa el botón '+'. Podrás configurar el límite y el nombre de tu nueva tarjeta."),
        FAQ(id: 4, question: "¿Qué beneficios tiene Zyra Premium?", answer: "Con Premium obtienes tarjetas ilimitadas, exportación de reportes en PDF, análisis avanzados y soporte prioritario.")
    ]
    
    var body: some View {
        ZStack {
            Color(.systemGray6)
                .ignoresSafeArea()
            
            VStack(spacing: 0) {
               
                HStack {
                    BackButton(action: {
                        dismiss()
                    })
                    
                    Spacer()
                    
                    Text("Soporte")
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
                        
                        VStack(spacing: 12) {
                            Image(systemName: "lifepreserver")
                                .font(.system(size: 60))
                                .foregroundColor(Color(hex: "#5B259F"))
                                .padding(.bottom, 8)
                            
                            Text("¿Cómo podemos ayudarte?")
                                .font(.system(size: 22, weight: .bold))
                                .multilineTextAlignment(.center)
                            
                            Text("Encuentra respuestas rápidas o contacta con nuestro equipo.")
                                .font(.system(size: 14))
                                .foregroundColor(.gray)
                                .multilineTextAlignment(.center)
                                .padding(.horizontal, 40)
                        }
                        .padding(.top, 20)
                        
                        
                        VStack(alignment: .leading, spacing: 16) {
                            Text("Preguntas Frecuentes")
                                .font(.system(size: 18, weight: .bold))
                                .padding(.horizontal, 20)
                            
                            VStack(spacing: 12) {
                                ForEach(faqs) { faq in
                                    FAQRow(faq: faq, isExpanded: expandedFaqId == faq.id) {
                                        withAnimation(.spring()) {
                                            if expandedFaqId == faq.id {
                                                expandedFaqId = nil
                                            } else {
                                                expandedFaqId = faq.id
                                            }
                                        }
                                    }
                                }
                            }
                            .padding(.horizontal, 20)
                        }
                        
                        
                        VStack(alignment: .leading, spacing: 16) {
                            Text("Canales de Contacto")
                                .font(.system(size: 18, weight: .bold))
                                .padding(.horizontal, 20)
                            
                            HStack(spacing: 16) {
                                ContactCard(icon: "message.fill", title: "Chat", color: .green) {
                                    // Action for WhatsApp/Chat
                                }
                                
                                ContactCard(icon: "envelope.fill", title: "Email", color: .blue) {
                                    // Action for Email
                                }
                                
                                ContactCard(icon: "phone.fill", title: "Llamar", color: .purple) {
                                    // Action for Call
                                }
                            }
                            .padding(.horizontal, 20)
                        }
                        
                       
                        VStack(spacing: 0) {
                            Divider()
                                .padding(.vertical, 20)
                            
                            HStack(spacing: 20) {
                                Button("Términos") { }
                                Text("•")
                                Button("Privacidad") { }
                                Text("•")
                                Button("Ayuda") { }
                            }
                            .font(.system(size: 13))
                            .foregroundColor(.gray)
                        }
                        .padding(.bottom, 40)
                    }
                }
            }
        }
        .navigationBarHidden(true)
    }
}

struct FAQ: Identifiable {
    let id: Int
    let question: String
    let answer: String
}

struct FAQRow: View {
    let faq: FAQ
    let isExpanded: Bool
    let action: () -> Void
    
    var body: some View {
        VStack(alignment: .leading, spacing: 12) {
            Button(action: action) {
                HStack {
                    Text(faq.question)
                        .font(.system(size: 15, weight: .semibold))
                        .foregroundColor(.black)
                        .multilineTextAlignment(.leading)
                    
                    Spacer()
                    
                    Image(systemName: "chevron.down")
                        .font(.system(size: 14, weight: .bold))
                        .foregroundColor(.gray)
                        .rotationEffect(.degrees(isExpanded ? 180 : 0))
                }
            }
            
            if isExpanded {
                Text(faq.answer)
                    .font(.system(size: 14))
                    .foregroundColor(.gray)
                    .lineSpacing(4)
            }
        }
        .padding()
        .background(Color.white)
        .cornerRadius(12)
        .shadow(color: Color.black.opacity(0.03), radius: 5, x: 0, y: 2)
    }
}

struct ContactCard: View {
    let icon: String
    let title: String
    let color: Color
    let action: () -> Void
    
    var body: some View {
        Button(action: action) {
            VStack(spacing: 12) {
                Image(systemName: icon)
                    .font(.system(size: 24))
                    .foregroundColor(color)
                    .frame(width: 50, height: 50)
                    .background(color.opacity(0.1))
                    .clipShape(Circle())
                
                Text(title)
                    .font(.system(size: 14, weight: .medium))
                    .foregroundColor(.black)
            }
            .frame(maxWidth: .infinity)
            .padding(.vertical, 16)
            .background(Color.white)
            .cornerRadius(12)
            .shadow(color: Color.black.opacity(0.03), radius: 5, x: 0, y: 2)
        }
    }
}

#Preview {
    ServiceCenterView()
}
