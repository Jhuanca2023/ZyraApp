import SwiftUI

enum SocialProvider {
    case google
    case facebook
    
    var icon: Image {
            switch self {
            case .google:
                return Image("google")
            case .facebook:
                return Image("facebook")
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
                provider.icon
                    .resizable()
                      .scaledToFit()
                      .frame(width: 20, height: 20)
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



#Preview {
    HStack(spacing: 16) {
        SocialButton(provider: .google) {}
        SocialButton(provider: .facebook) {}
    }
    .padding(.horizontal, 24)
}
