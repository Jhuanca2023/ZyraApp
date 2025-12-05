import SwiftUI

struct AvatarView: View {
    let name: String?
    let email: String
    let photoURL: String?
    let size: CGFloat
    
    var body: some View {
        
        if let urlString = photoURL,
           let url = URL(string: urlString) {
            
            AsyncImage(url: url) { image in
                image.resizable()
                    .scaledToFill()
                    .frame(width: size, height: size)
                    .clipShape(Circle())
            } placeholder: {
                Image(systemName: "person.circle.fill")
                    .resizable()
                    .scaledToFit()
                    .frame(width: size, height: size)
                    .foregroundColor(.gray)
            }
        }
        
        else {
            Image(systemName: "person.circle.fill")
                .resizable()
                .scaledToFit()
                .frame(width: size, height: size)
                .foregroundColor(Color(hex: "#45197D").opacity(0.7))
        }
    }
}
