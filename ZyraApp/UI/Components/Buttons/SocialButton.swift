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
        case .google: return "Continuar con Google"
        case .facebook: return "Continuar con Facebook"
        }
    }
}

struct SocialButton: View {
    let provider: SocialProvider
    let action: () -> Void
    
    var body: some View {
        Button(action: action) {
            HStack {
                Image(systemName: provider.icon)
                    .font(.title2)
                Text(provider.text)
                    .font(.system(size: 16, weight: .medium))
            }
            .frame(maxWidth: .infinity)
            .padding()
            .background(Color(.systemGray6))
            .cornerRadius(12)
        }
    }
}

#Preview {
    VStack(spacing: 20) {
        SocialButton(provider: .google) {}
        SocialButton(provider: .facebook) {}
    }
    .padding()
}
