import SwiftUI

struct TransactionItem: View {
    let image: String
    let title: String
    let subtitle: String
    let amount: String

    var body: some View {
        HStack {
            // Verificar si es un SF Symbol (contiene punto)
            if image.contains(".") {
                Image(systemName: image)
                    .resizable()
                    .frame(width: 45, height: 45)
                    .foregroundColor(Color(hex: "#45197D").opacity(0.7))
                    .padding(.leading, 8)
            } else {
                Image(image)
                    .resizable()
                    .frame(width: 45, height: 45)
                    .clipShape(Circle())
                    .padding(.leading, 8)
            }

            VStack(alignment: .leading, spacing: 4) {
                Text(title)
                    .font(.system(size: 14, weight: .semibold))
                Text(subtitle)
                    .font(.system(size: 13))
                    .foregroundColor(.gray.opacity(0.8))
            }
            .padding(.leading, 4)

            Spacer()

            Text(amount)
                .font(.system(size: 14, weight: .semibold))
                .padding(.trailing, 10)
        }
        .padding(.vertical, 10)
        .background(Color(.systemGray6))
        .cornerRadius(14)
        .shadow(color: .black.opacity(0.15), radius: 5, x: 0, y: 3)
        .padding(.horizontal)
    }
}
