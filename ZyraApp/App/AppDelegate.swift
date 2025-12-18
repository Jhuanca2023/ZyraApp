import SwiftUI
import FirebaseCore
import Stripe

class AppDelegate: NSObject, UIApplicationDelegate {
    func application(_ application: UIApplication,
                     didFinishLaunchingWithOptions launchOptions: [UIApplication.LaunchOptionsKey : Any]? = nil) -> Bool {
        FirebaseApp.configure()
        
        StripeAPI.defaultPublishableKey = "pk_test_51Sf91pIoLUfTHis8hNykfkAVN8272ybuwFYtBU4LJcacJckakhMMH0VkUgCCwrPvlw9rA2u6RZ2ypekG7CFNkC8O00ppTC27Du"
        
        return true
    }
}
