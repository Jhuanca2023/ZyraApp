import SwiftUI

// MARK: - Tipografía
struct Typography {
    static let largeTitle = Font.system(size: 34, weight: .bold)
    static let title = Font.system(size: 28, weight: .bold)
    static let title2 = Font.system(size: 22, weight: .semibold)
    static let body = Font.system(size: 17, weight: .regular)
    static let caption = Font.system(size: 13, weight: .regular)
}

// MARK: - Espaciado
struct Spacing {
    static let xsmall: CGFloat = 4
    static let small: CGFloat = 8
    static let medium: CGFloat = 16
    static let large: CGFloat = 24
    static let xlarge: CGFloat = 32
}

// MARK: - Bordes
struct Borders {
    static let radiusSmall: CGFloat = 8
    static let radiusMedium: CGFloat = 12
    static let radiusLarge: CGFloat = 16
    static let radiusXLarge: CGFloat = 24
    static let width: CGFloat = 1
}

// MARK: - Sombras
struct Shadow {
    let color: Color
    let radius: CGFloat
    let x: CGFloat
    let y: CGFloat
    
    static let small = Shadow(color: Color.black.opacity(0.1), radius: 2, x: 0, y: 1)
    static let medium = Shadow(color: Color.black.opacity(0.2), radius: 8, x: 0, y: 4)
    static let large = Shadow(color: Color.black.opacity(0.3), radius: 16, x: 0, y: 8)
}
