import SwiftUI

struct SettingsRow<IconView: View>: View {
    let iconView: IconView
    let title: String
    let destination: AnyView
    
    var body: some View {
        NavigationLink(destination: destination) {
            HStack(spacing: 16) {
                ZStack {
                    Circle()
                        .fill(Color.white)
                        .frame(width: 68, height: 68)
                        .shadow(color: Color.black.opacity(0.1), radius: 12, x: 0, y: 4)
                    
                    iconView
                }
                
                Text(title)
                    .font(.system(size: 17, weight: .medium))
                    .foregroundColor(.black)
                
                Spacer()
                
                Image(systemName: "chevron.right")
                    .font(.system(size: 16, weight: .semibold))
                    .foregroundColor(.gray)
            }
            .padding(.vertical, 8)
        }
    }
}

#Preview {
    SettingsRow(
        iconView: ProfileSettingsIcon(),
        title: "Perfil",
        destination: AnyView(Text("Vista de Perfil"))
    )
    .padding()
}
