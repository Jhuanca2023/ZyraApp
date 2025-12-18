import Foundation

struct StripeConfig {
    static let shared = StripeConfig()
    
    private init() {}
    
    // Test credentials
    let publishableKey = "pk_test_51Sf91pIoLUfTHis8hNykfkAVN8272ybuwFYtBU4LJcacJckakhMMH0VkUgCCwrPvlw9rA2u6RZ2ypekG7CFNkC8O00ppTC27Du"
    let secretKey = "sk_test_51Sf91pIoLUfTHis8StlANZJFdGi95YgVcIHbjPJKSBHG0EXkwCFnRegvemY4Hk6qE5bo40yPOudIDwAAkizux89Q00xcz9njl6"
    
    // API endpoints
    let apiBaseURL = "https://api.stripe.com/v1"
    
    var isTest: Bool {
        return publishableKey.contains("test")
    }
    
    // Premium features
    struct PremiumLimits {
        static let freeCardLimit = 3
        static let premiumCardLimit = Int.max // Unlimited
    }
}
