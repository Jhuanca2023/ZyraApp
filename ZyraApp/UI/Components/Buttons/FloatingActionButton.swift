import SwiftUI

struct FloatingActionButton: View {
    let action: () -> Void
    
    var body: some View {
        Button(action: action) {
            Image(systemName: "plus")
                .font(.system(size: 24, weight: .bold))
                .foregroundColor(.white)
                .frame(width: 58, height: 58)
                .background(
                    Circle()
                        .fill(Color(hex: "#5B259F"))
                        .shadow(
                            color: Color.black.opacity(0.2),
                            radius: 8,
                            x: 0,
                            y: 4
                        )
                )
        }
    }
}

#Preview {
    ZStack {
        Color.gray.opacity(0.1).ignoresSafeArea()
        
        VStack {
            Spacer()
            HStack {
                Spacer()
                FloatingActionButton(action: {
                    print("FAB clicked")
                })
                .padding()
            }
        }
    }
}
