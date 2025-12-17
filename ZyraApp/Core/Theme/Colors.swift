import SwiftUI
import Foundation

extension Color {
    static let zyraComplementary = Color("ComplementaryColor")
    static let zyraBackground = Color("BackgroundColor")
    static let zyraText = Color("TextColor")
    // static let zyraPrimary removed due to redeclaration/conflict. Use AppColors.purpleButton
    static let success = Color(red: 91/255, green: 37/255, blue: 159/255)
    static let error = Color.red
    static let warning = Color.yellow
    static let info = Color.blue
    
    init(hex: String) {
        var hexSanitized = hex.trimmingCharacters(in: .whitespacesAndNewlines)
        hexSanitized = hexSanitized.replacingOccurrences(of: "#", with: "")

        var rgb: UInt64 = 0

        var r: Double = 0.0
        var g: Double = 0.0
        var b: Double = 0.0
        var a: Double = 1.0

        let length = hexSanitized.count

        guard Scanner(string: hexSanitized).scanHexInt64(&rgb) else {
            self.init(.black)
            return
        }

        if length == 6 {
            r = Double((rgb & 0xFF0000) >> 16) / 255.0
            g = Double((rgb & 0x00FF00) >> 8) / 255.0
            b = Double(rgb & 0x0000FF) / 255.0

        } else if length == 8 {
            r = Double((rgb & 0xFF000000) >> 24) / 255.0
            g = Double((rgb & 0x00FF0000) >> 16) / 255.0
            b = Double((rgb & 0x0000FF00) >> 8) / 255.0
            a = Double(rgb & 0x000000FF) / 255.0

        } else {
            self.init(.black)
            return
        }

        self.init(red: r, green: g, blue: b, opacity: a)
    }
}
