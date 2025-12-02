import SwiftUI

struct OnboardingSlide: Identifiable, Equatable {
    let id = UUID()
    let title: String
    let description: String
    let imageName: String
    let gradientTop: Color
    let gradientBottom: Color
    let robotRotationDegrees: Double
    let robotAlignLeft: Bool
    let robotOffsetX: CGFloat
    let robotOffsetY: CGFloat
}

extension OnboardingSlide {
    static let slides: [OnboardingSlide] = [
        OnboardingSlide(
            title: "Su solución\nintegral para una\nbanca segura y\nconveniente",
            description: "Accede de forma segura a tus cuentas\ny gestiona tus finanzas con total confianza\ny facilidad en un solo lugar.",
            imageName: "robot",
            gradientTop: Color(red: 90/255, green: 31/255, blue: 128/255),
            gradientBottom: Color(red: 177/255, green: 105/255, blue: 201/255),
            robotRotationDegrees: 0,
            robotAlignLeft: true,
            robotOffsetX: 20,
            robotOffsetY: -30
        ),
        OnboardingSlide(
            title: "Control\ntotal de\ntus finanzas",
            description: "Mantén el control de tus gastos e\ningresos con herramientas\nintuitivas y fáciles de usar.",
            imageName: "robot",
            gradientTop: Color(red: 27/255, green: 39/255, blue: 95/255),
            gradientBottom: Color(red: 56/255, green: 132/255, blue: 255/255),
            robotRotationDegrees: 0,
            robotAlignLeft: false,
            robotOffsetX: -20,
            robotOffsetY: -20
        ),
        OnboardingSlide(
            title: "Seguridad\nen cada\noperación",
            description: "Realiza transacciones con la\nmáxima seguridad y sin\npreocupaciones.",
            imageName: "robot",
            gradientTop: Color(red: 27/255, green: 95/255, blue: 88/255),
            gradientBottom: Color(red: 56/255, green: 255/255, blue: 205/255),
            robotRotationDegrees: 0,
            robotAlignLeft: true,
            robotOffsetX: 20,
            robotOffsetY: -10
        )
    ]
}
