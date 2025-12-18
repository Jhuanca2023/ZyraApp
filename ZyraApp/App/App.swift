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
                    
                    // Handle Belvo widget callbacks
                    if url.scheme == "zyraapp" && url.host == "belvo" {
                        print("✅ [App] Belvo callback received: \(url)")
                        // ASWebAuthenticationSession will handle this automatically
                    }
                }
        }
    }
}
