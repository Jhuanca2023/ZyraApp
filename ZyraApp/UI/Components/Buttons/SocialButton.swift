import SwiftUI

enum SocialProvider {
    case google
    case facebook
    
    var icon: String {
        switch self {
        case .google: return "g.circle.fill"
        case .facebook: return "f.circle.fill"
        }
    }
    
    var text: String {
        switch self {
        case .google: return "Google"
        case .facebook: return "Facebook"
        }
    }
    
    var backgroundColor: Color {
        switch self {
        case .google: return Color(hex: "#FFFFFF")
        case .facebook: return Color(hex: "#4368C7")
        }
    }
    
    var textColor: Color {
        switch self {
        case .google: return .black
        case .facebook: return .white
        }
    }
}

struct SocialButton: View {
    let provider: SocialProvider
    let action: () -> Void
    
    var body: some View {
        Button(action: action) {
            HStack(spacing: 8) {
                Image(systemName: provider.icon)
                    .font(.title2)
                Text(provider.text)
                    .font(.system(size: 14, weight: .medium))
            }
            .frame(maxWidth: .infinity)
            .padding(.vertical, 14)
            .background(provider.backgroundColor)
            .foregroundColor(provider.textColor)
            .cornerRadius(16)
            .overlay(
                RoundedRectangle(cornerRadius: 16)
                    .stroke(Color.gray.opacity(0.2), lineWidth: 1)
            )
        }
    }
}

extension Color {
    init(hex: String) {
        let hex = hex.trimmingCharacters(in: CharacterSet.alphanumerics.inverted)
        var int: UInt64 = 0
        Scanner(string: hex).scanHexInt64(&int)
        let a, r, g, b: UInt64
        switch hex.count {
        case 3:
            (a, r, g, b) = (255, (int >> 8) * 17, (int >> 4 & 0xF) * 17, (int & 0xF) * 17)
        case 6:
            (a, r, g, b) = (255, int >> 16, int >> 8 & 0xFF, int & 0xFF)
        case 8:
            (a, r, g, b) = (int >> 24, int >> 16 & 0xFF, int >> 8 & 0xFF, int & 0xFF)
        default:
            (a, r, g, b) = (1, 1, 1, 0)
        }
        self.init(
            .sRGB,
            red: Double(r) / 255,
            green: Double(g) / 255,
            blue:  Double(b) / 255,
            opacity: Double(a) / 255
        )
    }
}

#Preview {
    HStack(spacing: 16) {
        SocialButton(provider: .google) {}
        SocialButton(provider: .facebook) {}
    }
    .padding(.horizontal, 24)
}
