import SwiftUI

struct CategoryIconView: View {
    let icon: String
    let colorHex: String
    var size: CGFloat = 45
    var fontSize: CGFloat = 24
    
    var body: some View {
        ZStack {
            if colorHex.hasPrefix("gradient:") {
                let hexs = colorHex.replacingOccurrences(of: "gradient:", with: "").split(separator: ",").map { String($0) }
                Circle()
                    .fill(
                        LinearGradient(
                            colors: hexs.map { Color(hex: $0) },
                            startPoint: .topLeading,
                            endPoint: .bottomTrailing
                        )
                    )
                    .frame(width: size, height: size)
            } else {
                Circle()
                    .fill(Color(hex: colorHex))
                    .frame(width: size, height: size)
            }
            
            Text(icon)
                .font(.system(size: fontSize))
        }
        .shadow(color: Color.black.opacity(0.1), radius: 4, x: 0, y: 2)
    }
}

#Preview {
    HStack(spacing: 20) {
        CategoryIconView(icon: "🍔", colorHex: "#FF9500")
        CategoryIconView(icon: "🚗", colorHex: "gradient:#FF512F,#DD2476")
        CategoryIconView(icon: "💰", colorHex: "#FFFFFF")
    }
    .padding()
}
