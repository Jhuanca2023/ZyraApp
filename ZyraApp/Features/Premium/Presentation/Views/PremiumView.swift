
import SwiftUI

struct PremiumView: View {
    @Environment(\.dismiss) var dismiss
    
    var body: some View {
        ZStack {
            // Background
            Color.white.ignoresSafeArea()
            
            VStack(spacing: 0) {
                // Custom Header
                HStack {
                    Button(action: {
                        dismiss()
                    }) {
                        Image(systemName: "xmark")
                            .font(.system(size: 20, weight: .semibold))
                            .foregroundColor(.black)
                            .padding(10)
                            .background(Color.gray.opacity(0.1))
                            .clipShape(Circle())
                    }
                    
                    Spacer()
                }
                .padding(.horizontal)
                .padding(.top, 10)
                
                ScrollView(showsIndicators: false) {
                    VStack(spacing: 30) {
                        // Hero Section
                        VStack(spacing: 20) {
                            ZStack {
                                Circle()
                                    .fill(
                                        LinearGradient(
                                            colors: [Color(hex: "#FFD700").opacity(0.2), Color(hex: "#FFA500").opacity(0.2)],
                                            startPoint: .topLeading,
                                            endPoint: .bottomTrailing
                                        )
                                    )
                                    .frame(width: 120, height: 120)
                                    .blur(radius: 20)
                                
                                Image(systemName: "crown.fill")
                                    .font(.system(size: 60))
                                    .foregroundStyle(
                                        LinearGradient(
                                            colors: [Color(hex: "#FFD700"), Color(hex: "#FFA500")],
                                            startPoint: .topLeading,
                                            endPoint: .bottomTrailing
                                        )
                                    )
                                    .shadow(color: Color.orange.opacity(0.5), radius: 10, x: 0, y: 5)
                            }
                            
                            VStack(spacing: 8) {
                                Text("Zyra Premium")
                                    .font(.system(size: 32, weight: .bold))
                                    .foregroundColor(.black)
                                
                                Text("Desbloquea todo tu potencial financiero")
                                    .font(.system(size: 16))
                                    .foregroundColor(.gray)
                                    .multilineTextAlignment(.center)
                            }
                        }
                        .padding(.top, 20)
                        
                        // Features List
                        VStack(spacing: 24) {
                            FeatureRow(icon: "chart.xyaxis.line", title: "Análisis Avanzados", description: "Gráficos detallados y reportes mensuales de tus gastos.")
                            FeatureRow(icon: "arrow.triangle.2.circlepath", title: "Sincronización Ilimitada", description: "Conecta todos tus bancos sin límites.")
                            FeatureRow(icon: "square.and.arrow.down", title: "Exportación de Datos", description: "Descarga tus movimientos en PDF y Excel.")
                            FeatureRow(icon: "shield.check.fill", title: "Respaldo en la Nube", description: "Tus datos siempre seguros y sincronizados.")
                        }
                        .padding(.horizontal)
                        
                        // Pricing Plan
                        VStack(spacing: 16) {
                            Text("Plan Anual")
                                .font(.caption)
                                .fontWeight(.bold)
                                .foregroundColor(.white)
                                .padding(.horizontal, 12)
                                .padding(.vertical, 6)
                                .background(Color(hex: "#5B259F"))
                                .cornerRadius(20)
                                .padding(.bottom, -10)
                                .zIndex(1)
                            
                            VStack(spacing: 10) {
                                Text("$19.99 / año")
                                    .font(.system(size: 24, weight: .bold))
                                    .foregroundColor(.black)
                                
                                Text("Ahorra 50% vs plan mensual")
                                    .font(.system(size: 14))
                                    .foregroundColor(.green)
                            }
                            .frame(maxWidth: .infinity)
                            .padding(.vertical, 30)
                            .background(
                                RoundedRectangle(cornerRadius: 24)
                                    .fill(Color.white)
                                    .shadow(color: Color.black.opacity(0.08), radius: 15, x: 0, y: 5)
                                    .overlay(
                                        RoundedRectangle(cornerRadius: 24)
                                            .stroke(Color(hex: "#5B259F"), lineWidth: 2)
                                    )
                            )
                            .padding(.horizontal)
                        }
                        .padding(.top, 20)
                        
                        Spacer(minLength: 40)
                    }
                }
                
                // Action Button
                VStack {
                    Button(action: {
                        // Placeholder for Stripe logic
                    }) {
                        Text("Obtener Premium")
                            .font(.system(size: 18, weight: .bold))
                            .foregroundColor(.white)
                            .frame(maxWidth: .infinity)
                            .padding()
                            .background(
                                LinearGradient(
                                    colors: [Color(hex: "#5B259F"), Color(hex: "#7B3FC9")],
                                    startPoint: .leading,
                                    endPoint: .trailing
                                )
                            )
                            .cornerRadius(16)
                            .shadow(color: Color(hex: "#5B259F").opacity(0.4), radius: 10, x: 0, y: 5)
                            .overlay(
                                RoundedRectangle(cornerRadius: 16)
                                    .stroke(Color.white.opacity(0.2), lineWidth: 1)
                            )
                    }
                    .padding(.horizontal, 24)
                    .padding(.bottom, 30)
                }
                .background(
                    LinearGradient(
                        colors: [Color.white.opacity(0), Color.white],
                        startPoint: .top,
                        endPoint: .bottom
                    )
                )
            }
        }
        .navigationBarHidden(true)
    }
}

struct FeatureRow: View {
    let icon: String
    let title: String
    let description: String
    
    var body: some View {
        HStack(alignment: .top, spacing: 16) {
            Image(systemName: icon)
                .font(.system(size: 24))
                .foregroundColor(Color(hex: "#5B259F"))
                .frame(width: 50, height: 50)
                .background(Color(hex: "#5B259F").opacity(0.1))
                .clipShape(Circle())
            
            VStack(alignment: .leading, spacing: 4) {
                Text(title)
                    .font(.system(size: 16, weight: .bold))
                    .foregroundColor(.black)
                
                Text(description)
                    .font(.system(size: 14))
                    .foregroundColor(.gray)
                    .lineLimit(2)
            }
        }
        .frame(maxWidth: .infinity, alignment: .leading)
    }
}

#Preview {
    PremiumView()
}
