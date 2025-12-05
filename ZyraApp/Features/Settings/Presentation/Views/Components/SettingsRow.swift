import SwiftUI

struct SettingsRow: View {
    
    let icon: String
    let title: String
    let destination: AnyView
    
    var body: some View {
        NavigationLink(destination: destination) {
            HStack(spacing: 16) {
                
                ZStack {
                    Circle()
                        .fill(Color.black.opacity(0.08))
                        .frame(width: 40, height: 40)
                    
                    Image(systemName: icon)
                        .font(.system(size: 20))
                        .foregroundColor(.purple)
                }
                
                Text(title)
                    .font(.system(size: 17, weight: .medium))
                    .foregroundColor(.black)
                
                Spacer()
                
                Image(systemName: "chevron.right")
                    .font(.system(size: 16, weight: .semibold))
                    .foregroundColor(.gray)
            }
            .padding()
            .background(Color.white)
            .cornerRadius(18)
            .shadow(color: .black.opacity(0.05), radius: 10, x: 0, y: 4)
        }
    }
}

#Preview {
    SettingsRow(
        icon: "person",
        title: "Perfil",
        destination: AnyView(Text("Vista de Perfil"))
    )
}
