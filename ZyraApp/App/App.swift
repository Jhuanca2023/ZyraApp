import SwiftUI
import FirebaseCore
import GoogleSignIn

@main
struct ZyraApp: App {
    @StateObject private var authCoordinator = AuthCoordinator()
    
    init() {
        // Configurar Firebase antes de inicializar cualquier cosa relacionada con Auth
        FirebaseApp.configure()
    }
    
    var body: some Scene {
        WindowGroup {
            ContentView()
                .environmentObject(authCoordinator)
                .onOpenURL { url in
                    GIDSignIn.sharedInstance.handle(url)
                }
        }
    }
}
