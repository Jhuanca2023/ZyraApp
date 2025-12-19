import SwiftUI

struct DetalleMetaView: View {
    let meta: Meta
    @ObservedObject var viewModel: MetasViewModel
    @State private var showAgregarAporte = false
    @Environment(\.dismiss) private var dismiss
    
    var body: some View {
        ScrollView {
            VStack(spacing: 30) {
                // Header
                HStack {
                    Button(action: { dismiss() }) {
                        Image(systemName: "chevron.left")
                            .font(.system(size: 20, weight: .semibold))
                            .foregroundColor(.black)
                    }
                    
                    Spacer()
                    
                    Text("Detalle de Meta")
                        .font(.system(size: 20, weight: .bold))
                        .foregroundColor(.black)
                    
                    Spacer()
                    
                    Image(systemName: "chevron.left")
                        .font(.system(size: 20))
                        .opacity(0)
                }
                .padding(.horizontal)
                .padding(.top, 10)
                
                // Progress Circle
                ZStack {
                    Circle()
                        .stroke(Color.gray.opacity(0.2), lineWidth: 12)
                        .frame(width: 180, height: 180)
                    
                    Circle()
                        .trim(from: 0, to: CGFloat(meta.progreso / 100))
                        .stroke(
                            LinearGradient(
                                colors: [
                                    Color(hex: "#5B259F"),
                                    Color(hex: "#7B3FC9")
                                ],
                                startPoint: .topLeading,
                                endPoint: .bottomTrailing
                            ),
                            style: StrokeStyle(lineWidth: 12, lineCap: .round)
                        )
                        .frame(width: 180, height: 180)
                        .rotationEffect(.degrees(-90))
                        .animation(.easeInOut(duration: 1.0), value: meta.progreso)
                    
                    VStack(spacing: 4) {
                        Text("\(meta.progresoPercentage)%")
                            .font(.system(size: 42, weight: .bold))
                            .foregroundColor(.black)
                        
                        Text(mensajeProgreso)
                            .font(.system(size: 14))
                            .foregroundColor(.gray)
                    }
                }
                .padding(.vertical, 20)
                
                // Mensaje Motivacional
                Text(mensajeMotivacional)
                    .font(.system(size: 16, weight: .medium))
                    .foregroundColor(Color(hex: "#5B259F"))
                    .multilineTextAlignment(.center)
                    .padding(.horizontal, 30)
                    .padding(.vertical, 16)
                    .background(
                        RoundedRectangle(cornerRadius: 15)
                            .fill(Color(hex: "#5B259F").opacity(0.1))
                    )
                    .padding(.horizontal)
                
                // Información de la Meta
                VStack(spacing: 20) {
                    // Nombre
                    MetaInfoRow(
                        label: "Meta",
                        value: meta.nombre,
                        icon: "target"
                    )
                    
                    // Monto Actual
                    MetaInfoRow(
                        label: "Ahorrado",
                        value: "$\(formatNumber(meta.montoActual))",
                        icon: "dollarsign.circle.fill"
                    )
                    
                    // Monto Objetivo
                    MetaInfoRow(
                        label: "Objetivo",
                        value: "$\(formatNumber(meta.montoObjetivo))",
                        icon: "flag.fill"
                    )
                    
                    // Falta
                    MetaInfoRow(
                        label: "Falta",
                        value: "$\(formatNumber(meta.montoObjetivo - meta.montoActual))",
                        icon: "arrow.up.circle.fill"
                    )
                    
                    // Fecha Límite
                    if let fechaLimite = meta.fechaLimite {
                        MetaInfoRow(
                            label: "Fecha Límite",
                            value: formatDate(fechaLimite),
                            icon: "calendar"
                        )
                    }
                }
                .padding(.horizontal)
                
                // Botón Agregar Aporte
                Button(action: {
                    showAgregarAporte = true
                }) {
                    HStack {
                        Image(systemName: "plus.circle.fill")
                            .font(.system(size: 20))
                        
                        Text("Agregar Aporte")
                            .font(.system(size: 16, weight: .semibold))
                    }
                    .foregroundColor(.white)
                    .frame(maxWidth: .infinity)
                    .padding(.vertical, 16)
                    .background(
                        LinearGradient(
                            colors: [
                                Color(hex: "#5B259F"),
                                Color(hex: "#7B3FC9")
                            ],
                            startPoint: .leading,
                            endPoint: .trailing
                        )
                    )
                    .cornerRadius(25)
                }
                .padding(.horizontal)
                .padding(.top, 10)
            }
            .padding(.bottom, 30)
        }
        .background(Color.white)
        .navigationBarHidden(true)
        .sheet(isPresented: $showAgregarAporte) {
            AgregarAporteView(viewModel: viewModel, metaPreseleccionada: meta)
        }
    }
    
    private var mensajeProgreso: String {
        if meta.estado == .completada {
            return "¡Completada!"
        }
        
        let porcentaje = meta.progresoPercentage
        switch porcentaje {
        case 0:
            return "Recién comenzando"
        case 1..<25:
            return "Empezando fuerte"
        case 25..<50:
            return "¡Buen progreso!"
        case 50:
            return "¡Vas por la mitad!"
        case 51..<75:
            return "Más de la mitad"
        case 75..<90:
            return "¡Casi lo logras!"
        case 90..<100:
            return "¡Falta muy poco!"
        default:
            return "En progreso"
        }
    }
    
    private var mensajeMotivacional: String {
        if meta.estado == .completada {
            return "🎉 ¡Felicidades! Has completado tu meta de ahorro"
        }
        
        let porcentaje = meta.progresoPercentage
        switch porcentaje {
        case 0:
            return "💪 ¡Excelente decisión! Cada gran meta comienza con el primer paso"
        case 1..<25:
            return "🌟 ¡Vas muy bien! Sigue así y alcanzarás tu meta"
        case 25..<50:
            return "🚀 ¡Increíble progreso! Ya llevas una cuarta parte del camino"
        case 50:
            return "🎯 ¡Ya estás a la mitad! Sigue con esa disciplina"
        case 51..<75:
            return "⭐ ¡Más de la mitad completada! Tu meta está cada vez más cerca"
        case 75..<90:
            return "🔥 ¡Genial! Ya falta poco para alcanzar tu objetivo"
        case 90..<100:
            return "💎 ¡Estás a punto de lograrlo! Un último esfuerzo"
        default:
            return "💰 Sigue ahorrando para alcanzar tu meta"
        }
    }
    
    private func formatDate(_ date: Date) -> String {
        let formatter = DateFormatter()
        formatter.dateFormat = "d 'de' MMMM, yyyy"
        formatter.locale = Locale(identifier: "es_ES")
        return formatter.string(from: date)
    }
    
    private func formatNumber(_ number: Double) -> String {
        let formatter = NumberFormatter()
        formatter.numberStyle = .decimal
        formatter.maximumFractionDigits = 0
        return formatter.string(from: NSNumber(value: number)) ?? "0"
    }
}

// MARK: - Meta Info Row Component
struct MetaInfoRow: View {
    let label: String
    let value: String
    let icon: String
    
    var body: some View {
        HStack {
            HStack(spacing: 12) {
                Image(systemName: icon)
                    .font(.system(size: 18))
                    .foregroundColor(Color(hex: "#5B259F"))
                    .frame(width: 30)
                
                Text(label)
                    .font(.system(size: 14, weight: .medium))
                    .foregroundColor(.gray)
            }
            
            Spacer()
            
            Text(value)
                .font(.system(size: 16, weight: .semibold))
                .foregroundColor(.black)
        }
        .padding(.vertical, 12)
        .padding(.horizontal, 16)
        .background(Color(.systemGray6))
        .cornerRadius(12)
    }
}

#Preview {
    NavigationStack {
        DetalleMetaView(
            meta: Meta(
                userId: "test",
                nombre: "Viaje a Japón",
                montoObjetivo: 10000,
                montoActual: 5000
            ),
            viewModel: MetasViewModel()
        )
    }
}
