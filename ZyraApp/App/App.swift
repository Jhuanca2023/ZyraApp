import SwiftUI
import FirebaseCore

@main
struct ZyraApp: App {
    @StateObject private var authCoordinator = AuthCoordinator()
    
    @UIApplicationDelegateAdaptor(AppDelegate.self) var delegate

    
    var body: some Scene {
        WindowGroup {
            ContentView()
                .environmentObject(authCoordinator)
        }
    }
}
