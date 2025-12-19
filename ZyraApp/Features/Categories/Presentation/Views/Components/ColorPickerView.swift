import SwiftUI

struct ColorPickerView: View {
    @Binding var selectedColor: String
    
    let primaryColors: [(name: String, hex: String)] = [
        ("Blanco", "#FFFFFF"),
        ("Rojo", "#FF3B30"),
        ("Amarillo", "#FFCC00"),
        ("Azul", "#007AFF"),
        ("Verde", "#34C759"),
        ("Rosa", "#FF2D55"),
        ("Turquesa", "#5AC8FA"),
        ("Naranja", "#FF9500"),
        ("Gris", "#8E8E93"),
        ("Marrón", "#8B4513"),
        ("Morado", "#5B259F")
    ]
    
    let gradients: [(name: String, hexs: [String])] = [
        ("Atardecer", ["#FF512F", "#DD2476"]),
        ("Océano", ["#2193b0", "#6dd5ed"]),
        ("Bosque", ["#11998e", "#38ef7d"]),
        ("Real", ["#5B259F", "#7B3FC9"]),
        ("Mango", ["#ffe259", "#ffa751"])
    ]
    
    var body: some View {
        VStack(alignment: .leading, spacing: 16) {
            Text("Colores Primarios")
                .font(.system(size: 14, weight: .semibold))
                .foregroundColor(.gray)
            
            LazyVGrid(columns: [GridItem(.adaptive(minimum: 50))], spacing: 12) {
                ForEach(primaryColors, id: \.hex) { color in
                    Button(action: {
                        selectedColor = color.hex
                    }) {
                        Circle()
                            .fill(Color(hex: color.hex))
                            .frame(width: 44, height: 44)
                            .overlay(
                                Circle()
                                    .stroke(selectedColor == color.hex ? Color.black : Color.gray.opacity(0.1), lineWidth: selectedColor == color.hex ? 3 : 1)
                            )
                            .shadow(color: .black.opacity(0.05), radius: 2, x: 0, y: 1)
                    }
                }
            }
            
            Text("Gradientes")
                .font(.system(size: 14, weight: .semibold))
                .foregroundColor(.gray)
                .padding(.top, 8)
            
            LazyVGrid(columns: [GridItem(.adaptive(minimum: 50))], spacing: 12) {
                ForEach(gradients, id: \.name) { gradient in
                    let hexString = "gradient:\(gradient.hexs.joined(separator: ","))"
                    Button(action: {
                        selectedColor = hexString
                    }) {
                        Circle()
                            .fill(LinearGradient(
                                colors: gradient.hexs.map { Color(hex: $0) },
                                startPoint: .topLeading,
                                endPoint: .bottomTrailing
                            ))
                            .frame(width: 44, height: 44)
                            .overlay(
                                Circle()
                                    .stroke(selectedColor == hexString ? Color.black : Color.clear, lineWidth: 3)
                            )
                            .shadow(color: .black.opacity(0.05), radius: 2, x: 0, y: 1)
                    }
                }
            }
        }
    }
}

extension View {
    @ViewBuilder
    func categoryBackground(colorHex: String) -> some View {
        if colorHex.hasPrefix("gradient:") {
            let hexs = colorHex.replacingOccurrences(of: "gradient:", with: "").split(separator: ",").map { String($0) }
            self.background(
                LinearGradient(
                    colors: hexs.map { Color(hex: $0) },
                    startPoint: .topLeading,
                    endPoint: .bottomTrailing
                )
            )
        } else {
            self.background(Color(hex: colorHex))
        }
    }
}

#Preview {
    ColorPickerView(selectedColor: .constant("#FF3B30"))
        .padding()
}
