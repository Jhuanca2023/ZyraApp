import SwiftUI

struct MetaItemView: View {
    let meta: Meta
    
    var body: some View {
        VStack(alignment: .leading, spacing: 8) {
            HStack {
                Text(meta.estado == .completada ? "Completed" : "In progress...")
                    .font(.system(size: 12))
                    .foregroundColor(meta.estado == .completada ? .green : .gray.opacity(0.6))
                
                Spacer()
                
                Text("\(meta.progresoPercentage)%")
                    .font(.system(size: 14, weight: .semibold))
                    .foregroundColor(.black)
            }
            
            Text(meta.nombre)
                .font(.system(size: 16, weight: .semibold))
                .foregroundColor(.black)
            
            // Progress Bar
            ZStack(alignment: .leading) {
                RoundedRectangle(cornerRadius: 10)
                    .fill(Color.gray.opacity(0.2))
                    .frame(height: 8)
                
                RoundedRectangle(cornerRadius: 10)
                    .fill(
                        LinearGradient(
                            colors: [
                                Color(hex: "#5B259F"),
                                Color(hex: "#7B3FC9")
                            ],
                            startPoint: .leading,
                            endPoint: .trailing
                        )
                    )
                    .frame(width: progressWidth, height: 8)
            }
            
            HStack {
                Text("$\(formatNumber(meta.montoActual))")
                    .font(.system(size: 14, weight: .medium))
                    .foregroundColor(.black)
                
                Text("/ \(formatNumber(meta.montoObjetivo))")
                    .font(.system(size: 14))
                    .foregroundColor(.gray.opacity(0.6))
            }
        }
        .padding(16)
        .background(Color.white)
        .cornerRadius(15)
        .shadow(
            color: Color.black.opacity(0.05),
            radius: 8,
            x: 0,
            y: 2
        )
    }
    
    private var progressWidth: CGFloat {
        let screenWidth = UIScreen.main.bounds.width - 64 // padding
        return screenWidth * CGFloat(meta.progreso / 100)
    }
    
    private func formatNumber(_ number: Double) -> String {
        let formatter = NumberFormatter()
        formatter.numberStyle = .decimal
        formatter.maximumFractionDigits = 0
        return formatter.string(from: NSNumber(value: number)) ?? "0"
    }
}

#Preview {
    VStack(spacing: 16) {
        MetaItemView(meta: Meta(
            userId: "test",
            nombre: "Viaje a Japon",
            montoObjetivo: 10000,
            montoActual: 4500
        ))
        
        MetaItemView(meta: Meta(
            userId: "test",
            nombre: "Auto Nuevo",
            montoObjetivo: 20000,
            montoActual: 20000,
            estado: .completada
        ))
    }
    .padding()
    .background(Color(.systemGray6))
}
