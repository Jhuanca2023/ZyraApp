import SwiftUI

struct ConnectedAccountView: View {
    @ObservedObject var viewModel: ProfileViewModel
    @Environment(\.dismiss) private var dismiss
    
    var body: some View {
        ZStack {
            Color.white.ignoresSafeArea()
            
            VStack {
                HStack {
                    Button(action: {
                        dismiss()
                    }) {
                        Image(systemName: "arrow.left")
                            .font(.system(size: 20, weight: .semibold))
                            .foregroundColor(.black)
                    }
                    .padding()
                    
                    Spacer()
                }
                
                Spacer()
                
                Text("Vista vacía")
                    .foregroundColor(.gray)
                
                Spacer()
            }
        }
        .navigationBarHidden(true)
    }
}
