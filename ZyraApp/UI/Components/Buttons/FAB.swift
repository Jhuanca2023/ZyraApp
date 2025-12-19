
import SwiftUI

struct FAB: View {
    var action: () -> Void
       
    var body: some View {
        Button(action: action) {
            Image(systemName: "plus")
                .font(.system(size: 22, weight: .bold))
                .foregroundColor(.white)
                .frame(width: 60, height: 60)
                .background(Color.black)
                .clipShape(Circle())
                .shadow(color: .black.opacity(0.25), radius: 8, x: 2, y: 4)
        }
    }
}
