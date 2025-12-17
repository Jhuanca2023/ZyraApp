import SwiftUI

enum ButtonSize {
    case small, medium, large
    
    var height: CGFloat {
        switch self {
        case .small: return 40
        case .medium: return 48
        case .large: return 56
        }
    }
    
    var fontSize: Font {
        switch self {
        case .small: return .caption
        case .medium: return .body
        case .large: return .body
        }
    }
}

struct PrimaryButton: View {
    let title: String
    var icon: String? = nil
    var size: ButtonSize = .medium
    var isFullWidth: Bool = true
    var isEnabled: Bool = true
    var isLoading: Bool = false
    var useGradient: Bool = false
    var action: () -> Void
    
    @ViewBuilder
    private var buttonContent: some View {
        HStack(spacing: Spacing.small) {
            if isLoading {
                ProgressView()
                    .progressViewStyle(CircularProgressViewStyle(tint: .white))
            } else {
                if let icon = icon {
                    Image(systemName: icon)
                }
                Text(title)
                    .font(size.fontSize.weight(.semibold))
            }
        }
        .foregroundColor(.white)
        .frame(width: 193, height: 63)
        .background(
            Group {
                if useGradient {
                    LinearGradient(
                        colors: [AppColors.purpleGradientStart, AppColors.purpleGradientEnd],
                        startPoint: .leading,
                        endPoint: .trailing
                    )
                } else {
                    isEnabled ? AppColors.purpleButton : Color.gray.opacity(0.5)
                }
            }
        )
        .cornerRadius(Borders.radiusMedium)
        .opacity(isLoading ? 0.8 : 1.0)
    }
    
    var body: some View {
        Button(action: {
            if !isLoading && isEnabled {
                action()
            }
        }) {
            buttonContent
        }
        .disabled(!isEnabled || isLoading)
        .frame(maxWidth: .infinity)
    }
}

struct PrimaryButton_Previews: PreviewProvider {
    static var previews: some View {
        VStack(spacing: Spacing.medium) {
            PrimaryButton(title: "Continuar", action: {})
            
            PrimaryButton(
                title: "Iniciar Sesión",
                icon: "arrow.right",
                size: .large,
                isFullWidth: true,
                action: {}
            )
            
            PrimaryButton(
                title: "Cargando...",
                size: .medium,
                isEnabled: true,
                isLoading: true,
                action: {}
            )
        }
        .padding()
        .background(Color.zyraBackground)
    }
}
