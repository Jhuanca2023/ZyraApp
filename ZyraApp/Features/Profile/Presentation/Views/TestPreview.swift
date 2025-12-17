import SwiftUI

struct TestPreview: View {
    var body: some View {
        Image("robot")
            .resizable()
            .frame(width: 150, height: 150)
    }
}

#Preview {
    TestPreview()
}
