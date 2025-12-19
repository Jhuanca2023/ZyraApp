import SwiftUI

struct AvatarView: View {
    let name: String?
    let email: String
    let photoURL: String?
    let size: CGFloat
    
   
    var initials: String {
        guard let name = name, !name.isEmpty else {
            return String(email.prefix(1)).uppercased()
        }
        
        let words = name.split(separator: " ")
        if words.count >= 2 {
            
            return "\(words[0].prefix(1))\(words[1].prefix(1))".uppercased()
        } else {
            
            return String(name.prefix(2)).uppercased()
        }
    }
    
    var body: some View {
       
        if let urlString = photoURL,
           let url = URL(string: urlString) {
            
            AsyncImage(url: url) { image in
                image.resizable()
                    .scaledToFill()
                    .frame(width: size, height: size)
                    .clipShape(Circle())
            } placeholder: {
               
                initialsView
            }
        }
        
        else {
            initialsView
        }
    }
    
    
    var initialsView: some View {
        ZStack {
            Circle()
                .fill(
                    LinearGradient(
                        colors: [
                            Color(hex: "#45197D"),
                            Color(hex: "#5B259F")
                        ],
                        startPoint: .topLeading,
                        endPoint: .bottomTrailing
                    )
                )
            
            Text(initials)
                .font(.system(size: size * 0.4, weight: .bold))
                .foregroundColor(.white)
        }
        .frame(width: size, height: size)
    }
}
