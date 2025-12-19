import SwiftUI

struct CardView<Content: View>: View {
    let content: Content
    let backgroundColor: Color
    let cornerRadius: CGFloat
    let shadow: Shadow
    let padding: CGFloat
    
    init(
        backgroundColor: Color = .white,
        cornerRadius: CGFloat = Borders.radiusMedium,
        shadow: Shadow = .medium,
        padding: CGFloat = Spacing.medium,
        @ViewBuilder content: () -> Content
    ) {
        self.backgroundColor = backgroundColor
        self.cornerRadius = cornerRadius
        self.shadow = shadow
        self.padding = padding
        self.content = content()
    }
    
    var body: some View {
        content
            .padding(padding)
            .background(backgroundColor)
            .cornerRadius(cornerRadius)
            .shadow(
                color: shadow.color,
                radius: shadow.radius,
                x: shadow.x,
                y: shadow.y
            )
    }
}


struct CardView_Previews: PreviewProvider {
    static var previews: some View {
        CardView {
            VStack(alignment: .leading, spacing: Spacing.small) {
                Text("Título de la tarjeta")
                    .font(.headline)
                Text("Contenido de la tarjeta con información relevante que puede ocupar varias líneas.")
                    .font(.body)
                    .foregroundColor(.gray)
                PrimaryButton(title: "Acción", action: {})
            }
        }
        .padding()
        .background(Color.zyraBackground)
    }
}
