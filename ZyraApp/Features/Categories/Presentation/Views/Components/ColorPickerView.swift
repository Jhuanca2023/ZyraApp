import SwiftUI

struct ColorPickerView: View {
    @Binding var selectedColor: String
    
    let colors: [(name: String, hex: String)] = [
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
    
    var body: some View {
        LazyVGrid(columns: [GridItem(.adaptive(minimum: 50))], spacing: 16) {
            ForEach(colors, id: \.hex) { color in
                Button(action: {
                    selectedColor = color.hex
                }) {
                    Circle()
                        .fill(Color(hex: color.hex))
                        .frame(width: 50, height: 50)
                        .overlay(
                            Circle()
                                .stroke(selectedColor == color.hex ? Color.black : Color.clear, lineWidth: 3)
                        )
                        .shadow(color: .black.opacity(0.1), radius: 4, x: 0, y: 2)
                }
            }
        }
    }
}

#Preview {
    ColorPickerView(selectedColor: .constant("#FF3B30"))
        .padding()
}
