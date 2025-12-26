import SwiftUI
import FirebaseCore
import GoogleSignIn

@main
struct ZyraApp: App {
    @StateObject private var authCoordinator = AuthCoordinator()
    @StateObject private var themeManager = ThemeManager()
    @StateObject private var subscriptionViewModel = SubscriptionViewModel()
    
    @UIApplicationDelegateAdaptor(AppDelegate.self) var delegate

    
    var body: some Scene {
        WindowGroup {
            ContentView()
                .environmentObject(authCoordinator)
                .environmentObject(themeManager)
                .environmentObject(subscriptionViewModel)
                .preferredColorScheme(themeManager.colorScheme)
                .onOpenURL { url in
                    GIDSignIn.sharedInstance.handle(url)
                }
        }
    }
}
