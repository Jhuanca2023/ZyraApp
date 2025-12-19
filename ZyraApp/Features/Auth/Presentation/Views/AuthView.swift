import SwiftUI

struct AuthView: View {
    @StateObject private var coordinator = AuthCoordinator()
    let onAuthSuccess: () -> Void
    
    var body: some View {
        AuthCoordinatorView(onAuthSuccess: onAuthSuccess)
    }
}

#Preview {
    AuthView(onAuthSuccess: {})
}
