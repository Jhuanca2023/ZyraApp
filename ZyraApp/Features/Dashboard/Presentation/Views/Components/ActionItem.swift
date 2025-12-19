import SwiftUI

struct ActionItem: View {
    let icon: String
    let label: String
    let destination: AnyView

    var body: some View {
        VStack(spacing: 6) {
            NavigationLink(destination: destination) {
                Image(systemName: icon)
                    .font(.system(size: 26, weight: .semibold))
                    .foregroundColor(.white)
                    .frame(width: 65, height: 65)
                    .background(Color("ComplementaryColor"))
                    .clipShape(RoundedRectangle(cornerRadius: 18))
                    .shadow(color: .black.opacity(0.25), radius: 6, x: 0, y: 3)
            }

            Text(label)
                .font(.system(size: 15, weight: .medium))
                .foregroundColor(.black)
                .padding(.top, 10)
        }
    }
}
