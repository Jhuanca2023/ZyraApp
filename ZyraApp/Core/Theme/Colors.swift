import SwiftUI

extension Color {
    // Nota: zyraPrimary y zyraSecondary son generados automáticamente por Xcode desde los assets
    // Solo definimos los colores que no están en los assets
    static let zyraComplementary = Color("ComplementaryColor")
    static let zyraBackground = Color("BackgroundColor")
    static let zyraText = Color("TextColor")
    
    // Colores de estado
    static let success = Color.green
    static let error = Color.red
    static let warning = Color.yellow
    static let info = Color.blue
}
