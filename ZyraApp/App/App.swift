import SwiftUI
import FirebaseCore
import GoogleSignIn

@main
struct ZyraApp: App {
    @StateObject private var authCoordinator = AuthCoordinator()
    
    @UIApplicationDelegateAdaptor(AppDelegate.self) var delegate

    
    var body: some Scene {
        WindowGroup {
            ContentView()
                .environmentObject(authCoordinator)
                .onOpenURL { url in
                    // Handle Google Sign In
                    GIDSignIn.sharedInstance.handle(url)
                }
        }
    }
}
