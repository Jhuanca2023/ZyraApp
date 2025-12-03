import SwiftUI

struct AvatarView: View {
    
    let name: String?
    let email: String
    let photoURL: String?
    let size: CGFloat
    
    var initial: String {
        if let name = name, !name.isEmpty {
            return String(name.prefix(1)).uppercased()
        }
        return String(email.prefix(1)).uppercased()
    }
    
    var body: some View {
        
        // 1️⃣ Si existe photoURL: cargar foto real
        if let urlString = photoURL,
           let url = URL(string: urlString) {
            
            AsyncImage(url: url) { image in
                image.resizable()
                    .scaledToFill()
                    .frame(width: size, height: size)
                    .clipShape(Circle())
            } placeholder: {
                Image("robot")
                    .resizable()
                    .scaledToFill()
                    .frame(width: size, height: size)
                    .clipShape(Circle())
            }
            
        }
        // 2️⃣ Si NO hay photoURL y NO hay name → mostrar imagen “p”
        else if name == nil || name?.isEmpty == true {
            
            Image("robot")
                .resizable()
                .scaledToFill()
                .frame(width: size, height: size)
                .clipShape(Circle())
        }
        // 3️⃣ Si NO hay foto pero SÍ hay nombre → mostrar letra
        else {
            ZStack {
                Circle()
                    .fill(Color.purple.opacity(0.2))
                
                Text(initial)
                    .font(.system(size: size * 0.45, weight: .bold))
                    .foregroundColor(.purple)
            }
            .frame(width: size, height: size)
        }
    }
}
