import SwiftUI

// Botón de regreso personalizado con círculo morado
struct BackButton: View {
    let action: () -> Void
    
    var body: some View {
        Button(action: action) {
            ZStack {
                Circle()
                    .stroke(Color(hex: "#45197D"), lineWidth: 2)
                    .frame(width: 36, height: 36)
                
                Image(systemName: "chevron.left")
                    .font(.system(size: 16, weight: .semibold))
                    .foregroundColor(Color(hex: "#45197D"))
            }
        }
    }
}

// Row simple sin icono circular para ProfileView
struct SimpleSettingsRow: View {
    let title: String
    let destination: AnyView
    
    var body: some View {
        NavigationLink(destination: destination) {
            HStack {
                Text(title)
                    .font(.system(size: 17, weight: .regular))
                    .foregroundColor(.black)
                
                Spacer()
                
                Image(systemName: "chevron.right")
                    .font(.system(size: 16, weight: .semibold))
                    .foregroundColor(.gray)
            }
            .padding(.vertical, 16)
        }
    }
}

#Preview {
    VStack {
        BackButton(action: {})
        SimpleSettingsRow(
            title: "Cuenta conectada",
            destination: AnyView(Text("Cuenta"))
        )
    }
    .padding()
}
