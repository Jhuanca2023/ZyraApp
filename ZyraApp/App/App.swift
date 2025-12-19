import SwiftUI
import FirebaseCore
import GoogleSignIn

@main
struct ZyraApp: App {
    @StateObject private var authCoordinator = AuthCoordinator()
    @StateObject private var themeManager = ThemeManager()
    
    @UIApplicationDelegateAdaptor(AppDelegate.self) var delegate

    
    var body: some Scene {
        WindowGroup {
            ContentView()
                .environmentObject(authCoordinator)
                .environmentObject(themeManager)
                .preferredColorScheme(themeManager.colorScheme)
                .onOpenURL { url in
                    GIDSignIn.sharedInstance.handle(url)
                }
        }
    }
}
